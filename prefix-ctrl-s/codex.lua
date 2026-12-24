local ____lualib = require("lualib_bundle")
local __TS__StringTrim = ____lualib.__TS__StringTrim
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__SourceMapTraceBack = ____lualib.__TS__SourceMapTraceBack
__TS__SourceMapTraceBack(debug.getinfo(1).short_src, {["10"] = 5,["11"] = 6,["12"] = 8,["13"] = 9,["14"] = 10,["15"] = 11,["16"] = 33,["17"] = 34,["18"] = 35,["19"] = 36,["21"] = 39,["22"] = 33,["23"] = 45,["26"] = 50,["29"] = 47,["35"] = 46,["38"] = 45,["39"] = 54,["40"] = 55,["41"] = 56,["43"] = 59,["44"] = 60,["45"] = 54,["46"] = 63,["47"] = 64,["48"] = 65,["49"] = 66,["50"] = 63,["51"] = 69,["52"] = 70,["53"] = 71,["54"] = 72,["55"] = 73,["56"] = 74,["58"] = 77,["59"] = 78,["60"] = 79,["62"] = 82,["63"] = 69,["64"] = 85,["65"] = 86,["66"] = 87,["67"] = 88,["68"] = 89,["72"] = 97,["73"] = 98,["76"] = 93,["77"] = 94,["83"] = 101,["86"] = 92,["89"] = 85,["90"] = 105,["91"] = 106,["92"] = 112,["93"] = 112,["94"] = 112,["95"] = 113,["96"] = 123,["97"] = 124,["102"] = 129,["103"] = 131,["105"] = 132,["106"] = 133,["107"] = 134,["108"] = 135,["109"] = 136,["111"] = 139,["112"] = 140,["113"] = 141,["115"] = 144,["116"] = 145,["117"] = 146,["118"] = 147,["120"] = 148,["121"] = 149,["123"] = 151,["125"] = 152,["126"] = 153,["128"] = 155,["129"] = 156,["130"] = 157,["131"] = 158,["132"] = 158,["142"] = 165,["143"] = 166,["145"] = 167,["146"] = 168,["148"] = 170,["149"] = 171,["150"] = 172,["156"] = 177,["157"] = 178,["158"] = 179,["159"] = 180,["160"] = 182,["161"] = 183,["170"] = 190,["173"] = 112,["174"] = 112,["175"] = 194,["176"] = 105,["177"] = 197,["178"] = 198,["179"] = 199,["180"] = 200,["182"] = 203,["183"] = 204,["184"] = 205,["185"] = 207,["186"] = 207,["187"] = 207,["188"] = 207,["189"] = 207,["190"] = 207,["191"] = 207,["192"] = 207,["193"] = 197,["194"] = 217,["195"] = 225,["196"] = 226,["197"] = 227,["198"] = 229,["199"] = 229,["200"] = 229,["201"] = 230,["202"] = 231,["205"] = 233,["206"] = 234,["207"] = 235,["208"] = 236,["213"] = 241,["217"] = 245,["218"] = 246,["220"] = 248,["221"] = 248,["223"] = 249,["224"] = 250,["225"] = 251,["227"] = 254,["228"] = 254,["229"] = 254,["230"] = 254,["231"] = 254,["232"] = 254,["233"] = 254,["234"] = 255,["235"] = 270,["236"] = 271,["237"] = 272,["241"] = 276,["242"] = 277,["243"] = 278,["244"] = 279,["245"] = 280,["246"] = 281,["251"] = 286,["256"] = 248,["259"] = 290,["260"] = 290,["261"] = 290,["262"] = 290,["263"] = 292,["264"] = 293,["265"] = 309,["268"] = 311,["269"] = 312,["270"] = 313,["273"] = 316,["274"] = 317,["275"] = 318,["280"] = 323,["284"] = 229,["285"] = 229,["286"] = 328,["287"] = 217,["288"] = 331,["289"] = 336,["290"] = 337,["291"] = 338,["292"] = 339,["295"] = 343,["296"] = 344,["297"] = 345,["298"] = 346,["299"] = 347,["301"] = 349,["302"] = 350,["303"] = 351,["304"] = 352,["305"] = 353,["309"] = 358,["310"] = 331,["311"] = 361,["312"] = 362,["313"] = 370,["314"] = 371,["315"] = 372,["317"] = 375,["318"] = 376,["319"] = 376,["320"] = 376,["321"] = 376,["322"] = 378,["323"] = 379,["324"] = 380,["325"] = 380,["326"] = 380,["327"] = 380,["328"] = 380,["329"] = 380,["331"] = 388,["332"] = 389,["333"] = 390,["334"] = 390,["335"] = 390,["336"] = 390,["337"] = 390,["338"] = 390,["340"] = 398,["341"] = 361,["342"] = 401,["343"] = 402,["344"] = 403,["345"] = 404,["348"] = 408,["349"] = 409,["350"] = 410,["351"] = 410,["352"] = 410,["353"] = 410,["354"] = 411,["355"] = 412,["356"] = 413,["358"] = 415,["360"] = 401,["361"] = 419,["362"] = 420,["363"] = 421,["364"] = 422,["365"] = 423,["366"] = 424,["367"] = 425,["369"] = 419,["370"] = 429,["371"] = 430,["372"] = 432,["373"] = 433,["376"] = 437,["377"] = 438,["378"] = 439,["379"] = 441,["380"] = 442,["382"] = 432,["383"] = 446,["384"] = 429,["385"] = 452,["386"] = 453,["387"] = 452});
local ____exports = {}
____exports.moduleName = "prefix-ctrl-s.codex"
____exports.log = hs.logger.new(____exports.moduleName, "info")
local CODEX_BUNDLE_ID = "com.openai.codex"
local RECENT_THREAD_LIMIT = 5
local SQLITE_BUSY_TIMEOUT_MS = 200
local UNREAD_QUERY_CHUNK_SIZE = 100
local function getCodexPaths()
    local home = os.getenv("HOME")
    if not home or home == "" then
        return nil
    end
    return {stateDbPath = home .. "/.codex/state_5.sqlite", globalStateDbPath = home .. "/.codex/.codex-global-state.sqlite"}
end
local function safeJsonDecode(raw)
    do
        local function ____catch()
            return true, nil
        end
        local ____try, ____hasReturned, ____returnValue = pcall(function()
            return true, hs.json.decode(raw)
        end)
        if not ____try then
            ____hasReturned, ____returnValue = ____catch()
        end
        if ____hasReturned then
            return ____returnValue
        end
    end
end
local function normalizeText(raw)
    if not raw then
        return ""
    end
    local collapsed = string.gsub(raw, "%s+", " ")
    return __TS__StringTrim(collapsed)
end
local function extractBasename(path)
    local trimmed = string.gsub(path, "/+$", "")
    local base = string.match(trimmed, "([^/]+)$")
    return base or trimmed or "Codex"
end
local function formatUpdatedAt(timestampSec)
    local now = os.time()
    local targetDay = os.date("%Y-%m-%d", timestampSec)
    local today = os.date("%Y-%m-%d", now)
    if targetDay == today then
        return os.date("%H:%M", timestampSec)
    end
    local yesterday = os.date("%Y-%m-%d", now - 86400)
    if targetDay == yesterday then
        return "Yesterday " .. os.date("%H:%M", timestampSec)
    end
    return os.date("%m-%d %H:%M", timestampSec)
end
local function withReadOnlyDb(dbPath, fn)
    local db, errCode, errMsg = hs.sqlite3.open(dbPath, hs.sqlite3.OPEN_READONLY)
    if not db then
        ____exports.log.w((((("Failed to open SQLite DB " .. dbPath) .. ": ") .. tostring(errCode)) .. " ") .. tostring(errMsg))
        return nil
    end
    do
        local function ____catch(err)
            ____exports.log.w((("Error querying SQLite DB " .. dbPath) .. ": ") .. tostring(err))
            return true, nil
        end
        local ____try, ____hasReturned, ____returnValue = pcall(function()
            db:busy_timeout(SQLITE_BUSY_TIMEOUT_MS)
            return true, fn(db)
        end)
        if not ____try then
            ____hasReturned, ____returnValue = ____catch(____hasReturned)
        end
        do
            db:close()
        end
        if ____hasReturned then
            return ____returnValue
        end
    end
end
local function loadGlobalState(globalStateDbPath)
    local result = {unreadThreadIds = {}, legacyToProjectId = {}, assignedProjectIdByThread = {}}
    withReadOnlyDb(
        globalStateDbPath,
        function(db)
            local stmt = db:prepare("\n      SELECT key, value\n      FROM settings\n      WHERE scope = 'global'\n        AND key IN (\n          'electron-thread-read-state-v1',\n          'app-server-project-id-by-legacy-project-id-by-host',\n          'thread-project-assignments'\n        )\n    ")
            if not stmt then
                ____exports.log.w("Failed to prepare global state query: " .. db:errmsg())
                return
            end
            do
                pcall(function()
                    local seenUnread = {}
                    while stmt:step() == hs.sqlite3.ROW do
                        do
                            local row = stmt:get_named_values()
                            local key = row.key
                            local rawValue = row.value
                            if not key or not rawValue then
                                goto __continue22
                            end
                            local parsed = safeJsonDecode(rawValue)
                            if not parsed or type(parsed) ~= "table" then
                                goto __continue22
                            end
                            if key == "electron-thread-read-state-v1" then
                                local unreadByIdentity = parsed.unreadByIdentity
                                if unreadByIdentity and type(unreadByIdentity) == "table" then
                                    for ____, buckets in pairs(unreadByIdentity) do
                                        do
                                            if not buckets or type(buckets) ~= "table" then
                                                goto __continue27
                                            end
                                            for ____, threadIds in pairs(buckets) do
                                                do
                                                    if not threadIds or type(threadIds) ~= "table" then
                                                        goto __continue29
                                                    end
                                                    for ____, threadId in ipairs(threadIds) do
                                                        if type(threadId) == "string" and not seenUnread[threadId] then
                                                            seenUnread[threadId] = true
                                                            local ____result_unreadThreadIds_0 = result.unreadThreadIds
                                                            ____result_unreadThreadIds_0[#____result_unreadThreadIds_0 + 1] = threadId
                                                        end
                                                    end
                                                end
                                                ::__continue29::
                                            end
                                        end
                                        ::__continue27::
                                    end
                                end
                            elseif key == "app-server-project-id-by-legacy-project-id-by-host" then
                                for ____, hostMapping in pairs(parsed) do
                                    do
                                        if not hostMapping or type(hostMapping) ~= "table" then
                                            goto __continue35
                                        end
                                        for legacyId, projectId in pairs(hostMapping) do
                                            if type(projectId) == "string" then
                                                result.legacyToProjectId[legacyId] = projectId
                                            end
                                        end
                                    end
                                    ::__continue35::
                                end
                            elseif key == "thread-project-assignments" then
                                for threadId, entry in pairs(parsed) do
                                    if type(entry) == "string" then
                                        result.assignedProjectIdByThread[threadId] = entry
                                    elseif entry and type(entry) == "table" and type(entry.projectId) == "string" then
                                        result.assignedProjectIdByThread[threadId] = entry.projectId
                                    end
                                end
                            end
                        end
                        ::__continue22::
                    end
                end)
                do
                    stmt:finalize()
                end
            end
        end
    )
    return result
end
local function toThreadRow(row)
    local id = row.id
    if not id then
        return nil
    end
    local label = normalizeText(row.label)
    local updatedAt = row.updated_at or 0
    local updatedAtMs = row.updated_at_ms or updatedAt * 1000
    return {
        id = id,
        title = label ~= "" and label or id,
        projectId = row.project_id,
        cwd = row.cwd or "",
        updatedAt = updatedAt,
        updatedAtMs = updatedAtMs
    }
end
local function loadThreads(stateDbPath, globalState)
    local unreadThreads = {}
    local recentThreads = {}
    local projectNameById = {}
    withReadOnlyDb(
        stateDbPath,
        function(db)
            local projectStmt = db:prepare("SELECT id, name FROM projects")
            if projectStmt then
                do
                    pcall(function()
                        while projectStmt:step() == hs.sqlite3.ROW do
                            local row = projectStmt:get_named_values()
                            if type(row.id) == "string" and type(row.name) == "string" then
                                projectNameById[row.id] = row.name
                            end
                        end
                    end)
                    do
                        projectStmt:finalize()
                    end
                end
            end
            local matchedUnreadSet = {}
            local totalUnreadCandidates = #globalState.unreadThreadIds
            do
                local offset = 0
                while offset < totalUnreadCandidates do
                    do
                        local chunk = __TS__ArraySlice(globalState.unreadThreadIds, offset, offset + UNREAD_QUERY_CHUNK_SIZE)
                        if #chunk == 0 then
                            goto __continue54
                        end
                        local placeholders = table.concat(
                            __TS__ArrayMap(
                                chunk,
                                function() return "?" end
                            ),
                            ", "
                        )
                        local unreadStmt = db:prepare(("\n        SELECT\n          id,\n          COALESCE(NULLIF(trim(name), ''), NULLIF(trim(title), ''), trim(preview)) AS label,\n          project_id,\n          cwd,\n          updated_at,\n          updated_at_ms\n        FROM threads\n        WHERE archived = 0\n          AND source NOT LIKE '{\"subagent\"%'\n          AND attached_thread_parent_id IS NULL\n          AND id IN (" .. placeholders) .. ")\n      ")
                        if not unreadStmt then
                            ____exports.log.w("Failed to prepare unread threads query: " .. db:errmsg())
                            goto __continue54
                        end
                        do
                            pcall(function()
                                unreadStmt:bind_values(table.unpack(chunk))
                                while unreadStmt:step() == hs.sqlite3.ROW do
                                    local thread = toThreadRow(unreadStmt:get_named_values())
                                    if thread and not matchedUnreadSet[thread.id] then
                                        matchedUnreadSet[thread.id] = true
                                        unreadThreads[#unreadThreads + 1] = thread
                                    end
                                end
                            end)
                            do
                                unreadStmt:finalize()
                            end
                        end
                    end
                    ::__continue54::
                    offset = offset + UNREAD_QUERY_CHUNK_SIZE
                end
            end
            __TS__ArraySort(
                unreadThreads,
                function(____, a, b) return b.updatedAtMs - a.updatedAtMs end
            )
            local fetchLimit = RECENT_THREAD_LIMIT + #unreadThreads
            local recentStmt = db:prepare("\n      SELECT\n        id,\n        COALESCE(NULLIF(trim(name), ''), NULLIF(trim(title), ''), trim(preview)) AS label,\n        project_id,\n        cwd,\n        updated_at,\n        updated_at_ms\n      FROM threads\n      WHERE archived = 0\n        AND source NOT LIKE '{\"subagent\"%'\n        AND attached_thread_parent_id IS NULL\n      ORDER BY updated_at_ms DESC\n      LIMIT ?\n    ")
            if recentStmt then
                do
                    pcall(function()
                        recentStmt:bind_values(fetchLimit)
                        while recentStmt:step() == hs.sqlite3.ROW do
                            if #recentThreads >= RECENT_THREAD_LIMIT then
                                break
                            end
                            local thread = toThreadRow(recentStmt:get_named_values())
                            if thread and not matchedUnreadSet[thread.id] then
                                recentThreads[#recentThreads + 1] = thread
                            end
                        end
                    end)
                    do
                        recentStmt:finalize()
                    end
                end
            end
        end
    )
    return {unreadThreads = unreadThreads, recentThreads = recentThreads, projectNameById = projectNameById}
end
local function resolveProjectName(thread, projectNameById, globalState)
    if thread.projectId ~= nil and thread.projectId ~= "" then
        local directName = projectNameById[thread.projectId]
        if directName ~= nil and directName ~= "" then
            return directName
        end
    end
    local assignedId = globalState.assignedProjectIdByThread[thread.id]
    if assignedId ~= nil and assignedId ~= "" then
        local assignedName = projectNameById[assignedId]
        if assignedName ~= nil and assignedName ~= "" then
            return assignedName
        end
        local migratedId = globalState.legacyToProjectId[assignedId]
        if migratedId ~= nil and migratedId ~= "" then
            local migratedName = projectNameById[migratedId]
            if migratedName ~= nil and migratedName ~= "" then
                return migratedName
            end
        end
    end
    return extractBasename(thread.cwd)
end
function ____exports.buildCodexChoices()
    local choices = {{text = "[App] Open Codex", subText = "Focus or launch Codex", actionType = "open-app"}}
    local paths = getCodexPaths()
    if not paths then
        return choices
    end
    local globalState = loadGlobalState(paths.globalStateDbPath)
    local ____loadThreads_result_1 = loadThreads(paths.stateDbPath, globalState)
    local unreadThreads = ____loadThreads_result_1.unreadThreads
    local recentThreads = ____loadThreads_result_1.recentThreads
    local projectNameById = ____loadThreads_result_1.projectNameById
    for ____, thread in ipairs(unreadThreads) do
        local projectName = resolveProjectName(thread, projectNameById, globalState)
        choices[#choices + 1] = {
            text = "[Unread] " .. thread.title,
            subText = (projectName .. " · ") .. formatUpdatedAt(thread.updatedAt),
            actionType = "open-thread",
            threadId = thread.id
        }
    end
    for ____, thread in ipairs(recentThreads) do
        local projectName = resolveProjectName(thread, projectNameById, globalState)
        choices[#choices + 1] = {
            text = "[Recent] " .. thread.title,
            subText = (projectName .. " · ") .. formatUpdatedAt(thread.updatedAt),
            actionType = "open-thread",
            threadId = thread.id
        }
    end
    return choices
end
local function openCodexApp()
    local app = hs.application.get(CODEX_BUNDLE_ID)
    if not app or not app:isRunning() then
        hs.application.launchOrFocusByBundleID(CODEX_BUNDLE_ID)
        return
    end
    app:unhide()
    app:activate()
    local win = app:focusedWindow() or app:mainWindow() or __TS__ArrayFind(
        app:allWindows(),
        function(____, candidate) return candidate:isStandard() end
    )
    if win then
        if win:isMinimized() then
            win:unminimize()
        end
        win:focus()
    end
end
local function openCodexThread(threadId)
    local url = "codex://threads/" .. threadId
    ____exports.log.i("Opening Codex thread: " .. url)
    local ok = hs.urlevent.openURL(url)
    if not ok then
        ____exports.log.w("Failed to open Codex thread URL: " .. url)
        hs.alert.show("Failed to open Codex thread")
    end
end
local function showCodexChooser()
    local choices = ____exports.buildCodexChoices()
    local chooser = hs.chooser.new(function(choice)
        if not choice then
            return
        end
        local selected = choice
        if selected.actionType == "open-app" then
            openCodexApp()
        elseif selected.actionType == "open-thread" and selected.threadId then
            openCodexThread(selected.threadId)
        end
    end)
    chooser:choices(choices):placeholderText("Open Codex or jump to a thread..."):searchSubText(true):show()
end
function ____exports.apply(prefix)
    prefix.bind("c", "Codex", showCodexChooser)
end
return ____exports
