local ____lualib = require("lualib_bundle")
local __TS__SourceMapTraceBack = ____lualib.__TS__SourceMapTraceBack
__TS__SourceMapTraceBack(debug.getinfo(1).short_src, {["5"] = 5,["6"] = 6,["7"] = 8,["8"] = 10,["9"] = 15,["10"] = 20,["11"] = 21,["12"] = 22,["13"] = 23,["16"] = 26,["17"] = 20,["18"] = 29,["19"] = 30,["20"] = 31,["21"] = 32,["22"] = 33,["25"] = 37,["26"] = 38,["27"] = 39,["30"] = 43,["31"] = 44,["32"] = 45,["35"] = 49,["36"] = 50,["37"] = 29,["38"] = 53,["39"] = 54,["40"] = 53});
local ____exports = {}
____exports.moduleName = "prefix-ctrl-s.music"
____exports.log = hs.logger.new(____exports.moduleName, "info")
local NETEASE_MUSIC_BUNDLE_ID = "com.netease.163music"
local PAUSE_MENU_PATHS = {{"控制", "暂停"}, {"Controls", "Pause"}}
local PLAY_MENU_PATHS = {{"控制", "播放"}, {"Controls", "Play"}}
local function trySelectMenuPath(app, paths)
    for ____, path in ipairs(paths) do
        if app:selectMenuItem(path) == true then
            return true
        end
    end
    return false
end
function ____exports.toggleNetEaseMusicPlayback()
    local app = hs.application.get(NETEASE_MUSIC_BUNDLE_ID)
    if not app or not app:isRunning() then
        ____exports.log.i("163music is not running")
        hs.alert.show("163music is not running")
        return
    end
    if trySelectMenuPath(app, PAUSE_MENU_PATHS) then
        ____exports.log.i("Paused 163music")
        hs.alert.show("163music: Paused")
        return
    end
    if trySelectMenuPath(app, PLAY_MENU_PATHS) then
        ____exports.log.i("Resumed 163music")
        hs.alert.show("163music: Playing")
        return
    end
    ____exports.log.w("Failed to toggle 163music playback via menu item")
    hs.alert.show("Failed to toggle 163music")
end
function ____exports.apply(prefix)
    prefix.bind("m", "163music Play/Pause", ____exports.toggleNetEaseMusicPlayback)
end
return ____exports
