local ____lualib = require("lualib_bundle")
local __TS__SourceMapTraceBack = ____lualib.__TS__SourceMapTraceBack
__TS__SourceMapTraceBack(debug.getinfo(1).short_src, {["5"] = 3,["6"] = 4,["7"] = 5,["8"] = 6,["9"] = 6,["10"] = 7,["11"] = 9,["12"] = 10,["13"] = 12,["14"] = 13,["15"] = 14,["16"] = 15,["17"] = 16,["18"] = 17,["19"] = 12});
local ____exports = {}
local audio = require("prefix-ctrl-s.audio")
local codex = require("prefix-ctrl-s.codex")
local edge = require("prefix-ctrl-s.edge")
local ____modal = require("prefix-ctrl-s.modal")
local prefixController = ____modal.prefixController
local music = require("prefix-ctrl-s.music")
____exports.moduleName = "prefix-ctrl-s"
____exports.log = hs.logger.new(____exports.moduleName, "info")
function ____exports.apply()
    ____exports.log.i(("Initializing [" .. ____exports.moduleName) .. "] module...")
    codex.apply(prefixController)
    edge.apply(prefixController)
    audio.apply(prefixController)
    music.apply(prefixController)
end
return ____exports
