/** @noSelfInFile */

import type { PrefixController } from './modal'

export const moduleName = 'prefix-ctrl-s.codex'
export const log = hs.logger.new(moduleName, 'info')

const CODEX_BUNDLE_ID = 'com.openai.codex'
const RECENT_THREAD_LIMIT = 5
const SQLITE_BUSY_TIMEOUT_MS = 200
const UNREAD_QUERY_CHUNK_SIZE = 100

interface CodexGlobalState {
  unreadThreadIds: string[]
  legacyToProjectId: Record<string, string | undefined>
  assignedProjectIdByThread: Record<string, string | undefined>
}

interface CodexThreadRow {
  id: string
  title: string
  projectId: string | undefined
  cwd: string
  updatedAt: number
  updatedAtMs: number
}

interface CodexChoice extends hs.chooser.Choice {
  actionType: 'open-app' | 'open-thread'
  threadId?: string
}

function getCodexPaths(): { stateDbPath: string, globalStateDbPath: string } | undefined {
  const home = os.getenv('HOME')
  if (!home || home === '') {
    return undefined
  }

  return {
    stateDbPath: `${home}/.codex/state_5.sqlite`,
    globalStateDbPath: `${home}/.codex/.codex-global-state.sqlite`,
  }
}

function safeJsonDecode(raw: string): any {
  try {
    return hs.json.decode(raw)
  }
  catch {
    return undefined
  }
}

function normalizeText(raw: string | undefined): string {
  if (!raw) {
    return ''
  }

  const [collapsed] = string.gsub(raw, '%s+', ' ')
  return collapsed.trim()
}

function extractBasename(path: string): string {
  const [trimmed] = string.gsub(path, '/+$', '')
  const [base] = string.match(trimmed, '([^/]+)$')
  return base || trimmed || 'Codex'
}

function formatUpdatedAt(timestampSec: number): string {
  const now = os.time()
  const targetDay = os.date('%Y-%m-%d', timestampSec) as string
  const today = os.date('%Y-%m-%d', now) as string
  if (targetDay === today) {
    return os.date('%H:%M', timestampSec) as string
  }

  const yesterday = os.date('%Y-%m-%d', now - 86400) as string
  if (targetDay === yesterday) {
    return `Yesterday ${os.date('%H:%M', timestampSec) as string}`
  }

  return os.date('%m-%d %H:%M', timestampSec) as string
}

function withReadOnlyDb<T>(dbPath: string, fn: (db: hs.sqlite3.Database) => T): T | undefined {
  const [db, errCode, errMsg] = hs.sqlite3.open(dbPath, hs.sqlite3.OPEN_READONLY)
  if (!db) {
    log.w(`Failed to open SQLite DB ${dbPath}: ${String(errCode)} ${String(errMsg)}`)
    return undefined
  }

  try {
    db.busy_timeout(SQLITE_BUSY_TIMEOUT_MS)
    return fn(db)
  }
  catch (err) {
    log.w(`Error querying SQLite DB ${dbPath}: ${String(err)}`)
    return undefined
  }
  finally {
    db.close()
  }
}

function loadGlobalState(globalStateDbPath: string): CodexGlobalState {
  const result: CodexGlobalState = {
    unreadThreadIds: [],
    legacyToProjectId: {},
    assignedProjectIdByThread: {},
  }

  withReadOnlyDb(globalStateDbPath, (db) => {
    const stmt = db.prepare(`
      SELECT key, value
      FROM settings
      WHERE scope = 'global'
        AND key IN (
          'electron-thread-read-state-v1',
          'app-server-project-id-by-legacy-project-id-by-host',
          'thread-project-assignments'
        )
    `)
    if (!stmt) {
      log.w(`Failed to prepare global state query: ${db.errmsg()}`)
      return
    }

    try {
      const seenUnread: Record<string, boolean> = {}

      while (stmt.step() === hs.sqlite3.ROW) {
        const row = stmt.get_named_values()
        const key = row.key as string | undefined
        const rawValue = row.value as string | undefined
        if (!key || !rawValue) {
          continue
        }

        const parsed = safeJsonDecode(rawValue)
        if (!parsed || typeof parsed !== 'object') {
          continue
        }

        if (key === 'electron-thread-read-state-v1') {
          const unreadByIdentity = parsed.unreadByIdentity
          if (unreadByIdentity && typeof unreadByIdentity === 'object') {
            for (const [, buckets] of pairs(unreadByIdentity as Record<string, Record<string, string[]>>)) {
              if (!buckets || typeof buckets !== 'object') {
                continue
              }
              for (const [, threadIds] of pairs(buckets)) {
                if (!threadIds || typeof threadIds !== 'object') {
                  continue
                }
                for (const threadId of threadIds) {
                  if (typeof threadId === 'string' && !seenUnread[threadId]) {
                    seenUnread[threadId] = true
                    result.unreadThreadIds.push(threadId)
                  }
                }
              }
            }
          }
        }
        else if (key === 'app-server-project-id-by-legacy-project-id-by-host') {
          for (const [, hostMapping] of pairs(parsed as Record<string, Record<string, string>>)) {
            if (!hostMapping || typeof hostMapping !== 'object') {
              continue
            }
            for (const [legacyId, projectId] of pairs(hostMapping)) {
              if (typeof projectId === 'string') {
                result.legacyToProjectId[legacyId] = projectId
              }
            }
          }
        }
        else if (key === 'thread-project-assignments') {
          for (const [threadId, entry] of pairs(parsed as Record<string, any>)) {
            if (typeof entry === 'string') {
              result.assignedProjectIdByThread[threadId] = entry
            }
            else if (entry && typeof entry === 'object' && typeof entry.projectId === 'string') {
              result.assignedProjectIdByThread[threadId] = entry.projectId
            }
          }
        }
      }
    }
    finally {
      stmt.finalize()
    }
  })

  return result
}

function toThreadRow(row: Record<string, any>): CodexThreadRow | undefined {
  const id = row.id as string | undefined
  if (!id) {
    return undefined
  }

  const label = normalizeText(row.label as string | undefined)
  const updatedAt = (row.updated_at as number | undefined) ?? 0
  const updatedAtMs = (row.updated_at_ms as number | undefined) ?? (updatedAt * 1000)

  return {
    id,
    title: label !== '' ? label : id,
    projectId: row.project_id as string | undefined,
    cwd: (row.cwd as string | undefined) ?? '',
    updatedAt,
    updatedAtMs,
  }
}

function loadThreads(
  stateDbPath: string,
  globalState: CodexGlobalState,
): {
  unreadThreads: CodexThreadRow[]
  recentThreads: CodexThreadRow[]
  projectNameById: Record<string, string | undefined>
} {
  const unreadThreads: CodexThreadRow[] = []
  const recentThreads: CodexThreadRow[] = []
  const projectNameById: Record<string, string | undefined> = {}

  withReadOnlyDb(stateDbPath, (db) => {
    const projectStmt = db.prepare('SELECT id, name FROM projects')
    if (projectStmt) {
      try {
        while (projectStmt.step() === hs.sqlite3.ROW) {
          const row = projectStmt.get_named_values()
          if (typeof row.id === 'string' && typeof row.name === 'string') {
            projectNameById[row.id] = row.name
          }
        }
      }
      finally {
        projectStmt.finalize()
      }
    }

    const matchedUnreadSet: Record<string, boolean> = {}
    const totalUnreadCandidates = globalState.unreadThreadIds.length

    for (let offset = 0; offset < totalUnreadCandidates; offset += UNREAD_QUERY_CHUNK_SIZE) {
      const chunk = globalState.unreadThreadIds.slice(offset, offset + UNREAD_QUERY_CHUNK_SIZE)
      if (chunk.length === 0) {
        continue
      }

      const placeholders = chunk.map(() => '?').join(', ')
      const unreadStmt = db.prepare(`
        SELECT
          id,
          COALESCE(NULLIF(trim(name), ''), NULLIF(trim(title), ''), trim(preview)) AS label,
          project_id,
          cwd,
          updated_at,
          updated_at_ms
        FROM threads
        WHERE archived = 0
          AND source NOT LIKE '{"subagent"%'
          AND attached_thread_parent_id IS NULL
          AND id IN (${placeholders})
      `)

      if (!unreadStmt) {
        log.w(`Failed to prepare unread threads query: ${db.errmsg()}`)
        continue
      }

      try {
        unreadStmt.bind_values(...chunk)
        while (unreadStmt.step() === hs.sqlite3.ROW) {
          const thread = toThreadRow(unreadStmt.get_named_values())
          if (thread && !matchedUnreadSet[thread.id]) {
            matchedUnreadSet[thread.id] = true
            unreadThreads.push(thread)
          }
        }
      }
      finally {
        unreadStmt.finalize()
      }
    }

    unreadThreads.sort((a, b) => b.updatedAtMs - a.updatedAtMs)

    const fetchLimit = RECENT_THREAD_LIMIT + unreadThreads.length
    const recentStmt = db.prepare(`
      SELECT
        id,
        COALESCE(NULLIF(trim(name), ''), NULLIF(trim(title), ''), trim(preview)) AS label,
        project_id,
        cwd,
        updated_at,
        updated_at_ms
      FROM threads
      WHERE archived = 0
        AND source NOT LIKE '{"subagent"%'
        AND attached_thread_parent_id IS NULL
      ORDER BY updated_at_ms DESC
      LIMIT ?
    `)

    if (recentStmt) {
      try {
        recentStmt.bind_values(fetchLimit)
        while (recentStmt.step() === hs.sqlite3.ROW) {
          if (recentThreads.length >= RECENT_THREAD_LIMIT) {
            break
          }
          const thread = toThreadRow(recentStmt.get_named_values())
          if (thread && !matchedUnreadSet[thread.id]) {
            recentThreads.push(thread)
          }
        }
      }
      finally {
        recentStmt.finalize()
      }
    }
  })

  return { unreadThreads, recentThreads, projectNameById }
}

function resolveProjectName(
  thread: CodexThreadRow,
  projectNameById: Record<string, string | undefined>,
  globalState: CodexGlobalState,
): string {
  if (thread.projectId !== undefined && thread.projectId !== '') {
    const directName = projectNameById[thread.projectId]
    if (directName !== undefined && directName !== '') {
      return directName
    }
  }

  const assignedId = globalState.assignedProjectIdByThread[thread.id]
  if (assignedId !== undefined && assignedId !== '') {
    const assignedName = projectNameById[assignedId]
    if (assignedName !== undefined && assignedName !== '') {
      return assignedName
    }
    const migratedId = globalState.legacyToProjectId[assignedId]
    if (migratedId !== undefined && migratedId !== '') {
      const migratedName = projectNameById[migratedId]
      if (migratedName !== undefined && migratedName !== '') {
        return migratedName
      }
    }
  }

  return extractBasename(thread.cwd)
}

export function buildCodexChoices(): CodexChoice[] {
  const choices: CodexChoice[] = [
    {
      text: '[App] Open Codex',
      subText: 'Focus or launch Codex',
      actionType: 'open-app',
    },
  ]

  const paths = getCodexPaths()
  if (!paths) {
    return choices
  }

  const globalState = loadGlobalState(paths.globalStateDbPath)
  const { unreadThreads, recentThreads, projectNameById } = loadThreads(paths.stateDbPath, globalState)

  for (const thread of unreadThreads) {
    const projectName = resolveProjectName(thread, projectNameById, globalState)
    choices.push({
      text: `[Unread] ${thread.title}`,
      subText: `${projectName} · ${formatUpdatedAt(thread.updatedAt)}`,
      actionType: 'open-thread',
      threadId: thread.id,
    })
  }

  for (const thread of recentThreads) {
    const projectName = resolveProjectName(thread, projectNameById, globalState)
    choices.push({
      text: `[Recent] ${thread.title}`,
      subText: `${projectName} · ${formatUpdatedAt(thread.updatedAt)}`,
      actionType: 'open-thread',
      threadId: thread.id,
    })
  }

  return choices
}

function openCodexApp(): void {
  const app = hs.application.get(CODEX_BUNDLE_ID)
  if (!app || !app.isRunning()) {
    hs.application.launchOrFocusByBundleID(CODEX_BUNDLE_ID)
    return
  }

  app.unhide()
  app.activate()
  const win = app.focusedWindow() ?? app.mainWindow() ?? app.allWindows().find(candidate => candidate.isStandard())
  if (win) {
    if (win.isMinimized()) {
      win.unminimize()
    }
    win.focus()
  }
}

function openCodexThread(threadId: string): void {
  const url = `codex://threads/${threadId}`
  log.i(`Opening Codex thread: ${url}`)
  const ok = hs.urlevent.openURL(url)
  if (!ok) {
    log.w(`Failed to open Codex thread URL: ${url}`)
    hs.alert.show('Failed to open Codex thread')
  }
}

function showCodexChooser(): void {
  const choices = buildCodexChoices()

  const chooser = hs.chooser.new((choice: any) => {
    if (!choice) {
      return
    }

    const selected = choice as CodexChoice
    if (selected.actionType === 'open-app') {
      openCodexApp()
    }
    else if (selected.actionType === 'open-thread' && selected.threadId) {
      openCodexThread(selected.threadId)
    }
  })

  chooser.choices(choices)
    .placeholderText('Open Codex or jump to a thread...')
    .searchSubText(true)
    .show()
}

export function apply(prefix: PrefixController): void {
  prefix.bind('c', 'Codex', showCodexChooser)
}
