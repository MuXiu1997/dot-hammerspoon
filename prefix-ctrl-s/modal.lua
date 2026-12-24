local ____lualib = require("lualib_bundle")
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__SourceMapTraceBack = ____lualib.__TS__SourceMapTraceBack
__TS__SourceMapTraceBack(debug.getinfo(1).short_src, {["10"] = 12,["11"] = 13,["12"] = 13,["13"] = 13,["14"] = 13,["15"] = 13,["16"] = 14,["17"] = 16,["18"] = 17,["19"] = 18,["20"] = 20,["21"] = 25,["22"] = 26,["23"] = 28,["24"] = 29,["25"] = 30,["26"] = 31,["28"] = 28,["29"] = 35,["30"] = 36,["33"] = 36,["35"] = 36,["36"] = 38,["37"] = 39,["38"] = 40,["39"] = 41,["42"] = 45,["43"] = 46,["44"] = 47,["45"] = 48,["46"] = 49,["47"] = 50,["49"] = 52,["50"] = 46,["51"] = 55,["52"] = 55,["53"] = 55,["54"] = 55,["55"] = 56,["56"] = 56,["57"] = 56,["58"] = 56,["59"] = 57,["60"] = 59,["61"] = 60,["62"] = 60,["63"] = 60,["64"] = 60,["65"] = 60,["66"] = 60,["67"] = 60,["68"] = 60,["71"] = 63,["72"] = 63,["73"] = 63,["77"] = 63,["78"] = 63,["80"] = 63,["81"] = 63,["82"] = 63,["83"] = 63,["84"] = 35,["85"] = 66,["86"] = 67,["87"] = 68,["89"] = 70,["90"] = 70,["91"] = 70,["92"] = 70,["93"] = 70,["94"] = 70,["95"] = 70,["96"] = 70,["97"] = 70,["98"] = 70,["99"] = 70,["100"] = 70,["101"] = 70,["102"] = 70,["103"] = 85,["104"] = 86,["105"] = 86,["106"] = 86,["107"] = 87,["108"] = 86,["109"] = 86,["110"] = 66,["111"] = 91,["112"] = 92,["113"] = 93,["114"] = 94,["116"] = 96,["117"] = 91,["118"] = 99,["119"] = 99,["120"] = 99,["121"] = 99,["122"] = 100,["123"] = 99,["124"] = 99,["125"] = 103,["126"] = 103,["127"] = 103,["128"] = 103,["129"] = 104,["130"] = 106,["131"] = 107,["132"] = 108,["133"] = 108,["134"] = 108,["135"] = 108,["136"] = 103,["137"] = 103,["138"] = 111,["139"] = 113,["140"] = 113,["141"] = 113,["142"] = 113,["143"] = 114,["144"] = 115,["146"] = 118,["148"] = 121,["149"] = 121,["150"] = 121,["151"] = 121,["152"] = 122,["153"] = 123,["154"] = 121,["155"] = 121,["156"] = 111});
local ____exports = {}
local prefixModal = hs.hotkey.modal.new()
local prefixHotkey = hs.hotkey.bind(
    {"ctrl"},
    "s",
    function() return prefixModal:enter() end
)
local prefixBindings = {}
local PREFIX_HEADER = "Prefix Mode (Ctrl+S)"
local PREFIX_TIMEOUT_SECONDS = 3
local KEY_COLUMN_GAP = 3
local BUILTIN_BINDINGS = {{key = "Ctrl+S", label = "Send Ctrl+S"}, {key = "Esc", label = "Cancel"}}
local alertId
local timeoutTimer
local function clearTimer()
    if timeoutTimer then
        timeoutTimer:stop()
        timeoutTimer = nil
    end
end
function ____exports.buildPrefixHintText()
    local ____array_0 = __TS__SparseArrayNew(table.unpack(prefixBindings))
    __TS__SparseArrayPush(
        ____array_0,
        table.unpack(BUILTIN_BINDINGS)
    )
    local allEntries = {__TS__SparseArraySpread(____array_0)}
    local maxKeyWidth = 0
    for ____, entry in ipairs(allEntries) do
        if #entry.key > maxKeyWidth then
            maxKeyWidth = #entry.key
        end
    end
    local maxRowWidth = #PREFIX_HEADER
    local function formatEntry(entry)
        local padding = string.rep(" ", maxKeyWidth - #entry.key + KEY_COLUMN_GAP)
        local row = (entry.key .. padding) .. entry.label
        if #row > maxRowWidth then
            maxRowWidth = #row
        end
        return row
    end
    local userRows = __TS__ArrayMap(
        prefixBindings,
        function(____, entry) return formatEntry(entry) end
    )
    local builtinRows = __TS__ArrayMap(
        BUILTIN_BINDINGS,
        function(____, entry) return formatEntry(entry) end
    )
    local divider = string.rep("─", maxRowWidth)
    if #userRows == 0 then
        return table.concat(
            {
                PREFIX_HEADER,
                divider,
                table.unpack(builtinRows)
            },
            "\n"
        )
    end
    local ____array_1 = __TS__SparseArrayNew(
        PREFIX_HEADER,
        divider,
        table.unpack(userRows)
    )
    __TS__SparseArrayPush(
        ____array_1,
        divider,
        table.unpack(builtinRows)
    )
    return table.concat(
        {__TS__SparseArraySpread(____array_1)},
        "\n"
    )
end
prefixModal.entered = function()
    if alertId then
        hs.alert.closeSpecific(alertId)
    end
    alertId = hs.alert.show(
        ____exports.buildPrefixHintText(),
        {
            textFont = "Menlo",
            textSize = 16,
            radius = 10,
            padding = 16,
            fillColor = {white = 0, alpha = 0.78},
            strokeColor = {white = 1, alpha = 0.45},
            textStyle = {paragraphStyle = {alignment = "left", lineSpacing = 4}}
        },
        hs.screen.mainScreen(),
        999999
    )
    clearTimer()
    timeoutTimer = hs.timer.doAfter(
        PREFIX_TIMEOUT_SECONDS,
        function()
            prefixModal:exit()
        end
    )
end
prefixModal.exited = function()
    if alertId then
        hs.alert.closeSpecific(alertId)
        alertId = nil
    end
    clearTimer()
end
prefixModal:bind(
    {},
    "escape",
    function()
        prefixModal:exit()
    end
)
prefixModal:bind(
    {"ctrl"},
    "s",
    function()
        prefixModal:exit()
        prefixHotkey:disable()
        hs.eventtap.keyStroke({"ctrl"}, "s")
        hs.timer.doAfter(
            0.1,
            function() return prefixHotkey:enable() end
        )
    end
)
____exports.prefixController = {bind = function(key, label, fn)
    local existing = __TS__ArrayFind(
        prefixBindings,
        function(____, item) return item.key == key end
    )
    if existing then
        existing.label = label
    else
        prefixBindings[#prefixBindings + 1] = {key = key, label = label}
    end
    prefixModal:bind(
        {},
        key,
        function()
            prefixModal:exit()
            fn()
        end
    )
end}
return ____exports
