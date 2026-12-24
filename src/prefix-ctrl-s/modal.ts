/** @noSelfInFile */

export interface PrefixBinding {
  key: string
  label: string
}

export interface PrefixController {
  bind: (this: void, key: string, label: string, fn: (this: void) => void) => void
}

const prefixModal = hs.hotkey.modal.new()
const prefixHotkey = hs.hotkey.bind(['ctrl'], 's', () => prefixModal.enter())
const prefixBindings: PrefixBinding[] = []

const PREFIX_HEADER = 'Prefix Mode (Ctrl+S)'
const PREFIX_TIMEOUT_SECONDS = 3
const KEY_COLUMN_GAP = 3

const BUILTIN_BINDINGS: PrefixBinding[] = [
  { key: 'Ctrl+S', label: 'Send Ctrl+S' },
  { key: 'Esc', label: 'Cancel' },
]

let alertId: string | undefined
let timeoutTimer: hs.timer.Timer | undefined

function clearTimer(): void {
  if (timeoutTimer) {
    timeoutTimer.stop()
    timeoutTimer = undefined
  }
}

export function buildPrefixHintText(): string {
  const allEntries = [...prefixBindings, ...BUILTIN_BINDINGS]

  let maxKeyWidth = 0
  for (const entry of allEntries) {
    if (entry.key.length > maxKeyWidth) {
      maxKeyWidth = entry.key.length
    }
  }

  let maxRowWidth = PREFIX_HEADER.length
  const formatEntry = (entry: PrefixBinding): string => {
    const padding = string.rep(' ', maxKeyWidth - entry.key.length + KEY_COLUMN_GAP)
    const row = `${entry.key}${padding}${entry.label}`
    if (row.length > maxRowWidth) {
      maxRowWidth = row.length
    }
    return row
  }

  const userRows = prefixBindings.map(entry => formatEntry(entry))
  const builtinRows = BUILTIN_BINDINGS.map(entry => formatEntry(entry))
  const divider = string.rep('─', maxRowWidth)

  if (userRows.length === 0) {
    return [PREFIX_HEADER, divider, ...builtinRows].join('\n')
  }

  return [PREFIX_HEADER, divider, ...userRows, divider, ...builtinRows].join('\n')
}

prefixModal.entered = function () {
  if (alertId) {
    hs.alert.closeSpecific(alertId)
  }
  alertId = hs.alert.show(buildPrefixHintText(), {
    textFont: 'Menlo',
    textSize: 16,
    radius: 10,
    padding: 16,
    fillColor: { white: 0, alpha: 0.78 },
    strokeColor: { white: 1, alpha: 0.45 },
    textStyle: {
      paragraphStyle: {
        alignment: 'left',
        lineSpacing: 4,
      },
    },
  }, hs.screen.mainScreen(), 999999)

  clearTimer()
  timeoutTimer = hs.timer.doAfter(PREFIX_TIMEOUT_SECONDS, () => {
    prefixModal.exit()
  })
}

prefixModal.exited = function () {
  if (alertId) {
    hs.alert.closeSpecific(alertId)
    alertId = undefined
  }
  clearTimer()
}

prefixModal.bind([], 'escape', () => {
  prefixModal.exit()
})

prefixModal.bind(['ctrl'], 's', () => {
  prefixModal.exit()
  // Temporarily disable the entry hotkey to prevent simulated keystrokes from triggering a loop.
  prefixHotkey.disable()
  hs.eventtap.keyStroke(['ctrl'], 's')
  hs.timer.doAfter(0.1, () => prefixHotkey.enable())
})

export const prefixController: PrefixController = {
  bind(key, label, fn) {
    const existing = prefixBindings.find(item => item.key === key)
    if (existing) {
      existing.label = label
    }
    else {
      prefixBindings.push({ key, label })
    }

    prefixModal.bind([], key, () => {
      prefixModal.exit()
      fn()
    })
  },
}
