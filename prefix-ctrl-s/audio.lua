local ____lualib = require("lualib_bundle")
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__StringTrim = ____lualib.__TS__StringTrim
local __TS__SourceMapTraceBack = ____lualib.__TS__SourceMapTraceBack
__TS__SourceMapTraceBack(debug.getinfo(1).short_src, {["8"] = 5,["9"] = 6,["10"] = 8,["11"] = 9,["12"] = 10,["13"] = 11,["14"] = 12,["15"] = 14,["16"] = 15,["17"] = 16,["18"] = 17,["19"] = 18,["20"] = 20,["21"] = 21,["22"] = 22,["23"] = 23,["24"] = 25,["25"] = 26,["26"] = 27,["27"] = 28,["29"] = 25,["30"] = 32,["31"] = 33,["32"] = 34,["33"] = 35,["35"] = 32,["36"] = 39,["37"] = 40,["38"] = 41,["39"] = 42,["41"] = 44,["43"] = 39,["44"] = 48,["45"] = 49,["46"] = 50,["47"] = 51,["48"] = 52,["49"] = 53,["50"] = 48,["51"] = 56,["52"] = 57,["53"] = 58,["54"] = 59,["56"] = 62,["57"] = 62,["58"] = 62,["59"] = 63,["60"] = 63,["61"] = 63,["62"] = 63,["63"] = 62,["64"] = 62,["65"] = 56,["66"] = 67,["67"] = 68,["68"] = 69,["69"] = 70,["72"] = 74,["73"] = 75,["76"] = 79,["77"] = 80,["78"] = 81,["80"] = 84,["82"] = 67,["83"] = 88,["84"] = 89,["85"] = 90,["88"] = 94,["89"] = 95,["90"] = 96,["92"] = 88,["93"] = 100,["94"] = 100,["95"] = 100,["97"] = 101,["98"] = 102,["99"] = 103,["100"] = 104,["101"] = 105,["102"] = 106,["103"] = 107,["105"] = 109,["108"] = 113,["109"] = 114,["111"] = 117,["112"] = 100,["113"] = 120,["114"] = 121,["115"] = 123,["116"] = 124,["117"] = 126,["118"] = 126,["119"] = 126,["120"] = 127,["121"] = 128,["124"] = 132,["125"] = 133,["128"] = 137,["129"] = 138,["130"] = 139,["131"] = 140,["134"] = 144,["135"] = 145,["138"] = 149,["139"] = 150,["140"] = 151,["143"] = 155,["144"] = 156,["145"] = 157,["146"] = 159,["147"] = 160,["149"] = 126,["150"] = 126,["151"] = 120,["152"] = 165,["153"] = 166,["156"] = 170,["159"] = 174,["160"] = 175,["161"] = 176,["162"] = 165,["163"] = 179,["164"] = 180,["165"] = 182,["166"] = 183,["167"] = 184,["168"] = 185,["171"] = 189,["172"] = 190,["173"] = 191,["175"] = 179,["176"] = 195,["177"] = 196,["178"] = 196,["179"] = 198,["180"] = 199,["183"] = 202,["184"] = 203,["185"] = 204,["187"] = 196,["188"] = 196,["189"] = 196,["190"] = 210,["191"] = 211,["194"] = 215,["195"] = 195,["196"] = 218,["197"] = 219,["198"] = 221,["199"] = 222,["200"] = 223,["203"] = 227,["204"] = 229,["205"] = 230,["206"] = 230,["207"] = 230,["208"] = 231,["209"] = 232,["212"] = 236,["213"] = 237,["214"] = 238,["215"] = 239,["218"] = 243,["219"] = 244,["220"] = 245,["221"] = 246,["222"] = 247,["224"] = 230,["225"] = 230,["226"] = 218,["227"] = 252,["228"] = 253,["229"] = 266,["230"] = 267,["233"] = 271,["234"] = 272,["235"] = 274,["236"] = 275,["238"] = 266,["239"] = 279,["240"] = 252,["241"] = 285,["242"] = 286,["243"] = 285});
local ____exports = {}
____exports.moduleName = "prefix-ctrl-s.audio"
____exports.log = hs.logger.new(____exports.moduleName, "info")
local blueutilPath = "/opt/homebrew/bin/blueutil"
local builtInSpeakerUID = "BuiltInSpeakerDevice"
local headphonesBluetoothAddress = "50-f3-51-0c-32-f7"
local headphonesOutputUID = string.upper(headphonesBluetoothAddress) .. ":output"
local headphonesVolume = 45
local connectPollIntervalSeconds = 0.3
local connectTimeoutSeconds = 8
local guardCheckIntervalSeconds = 0.5
local guardDurationSeconds = 6
local maxGuardReapplies = 3
local activeOperationId = 0
local activePollTimer
local activeGuardTimer
local activeConnectTask
local function stopPollTimer()
    if activePollTimer then
        activePollTimer:stop()
        activePollTimer = nil
    end
end
local function stopGuardTimer()
    if activeGuardTimer then
        activeGuardTimer:stop()
        activeGuardTimer = nil
    end
end
local function stopConnectTask()
    if activeConnectTask then
        if activeConnectTask:isRunning() then
            activeConnectTask:terminate()
        end
        activeConnectTask = nil
    end
end
local function cancelPendingOperations()
    activeOperationId = activeOperationId + 1
    stopPollTimer()
    stopGuardTimer()
    stopConnectTask()
    return activeOperationId
end
local function findBuiltInSpeakerDevice()
    local byUid = hs.audiodevice.findOutputByUID(builtInSpeakerUID)
    if byUid then
        return byUid
    end
    return __TS__ArrayFind(
        hs.audiodevice.allOutputDevices(),
        function(____, device)
            return device:transportType() == "Built-in" and not __TS__StringIncludes(
                device:uid(),
                "Headphone"
            )
        end
    )
end
local function muteBuiltInSpeakerSilently()
    local speaker = findBuiltInSpeakerDevice()
    if not speaker then
        ____exports.log.w("Built-in speaker device not found; skipped muting")
        return
    end
    if speaker:outputMuted() == true then
        ____exports.log.i(("Built-in speaker (" .. speaker:name()) .. ") is already muted")
        return
    end
    local ok = speaker:setOutputMuted(true)
    if ok then
        ____exports.log.i(("Muted built-in speaker (" .. speaker:name()) .. ")")
    else
        ____exports.log.w(("Failed to mute built-in speaker (" .. speaker:name()) .. ")")
    end
end
local function applyOutputVolume(device, volume)
    local currentVolume = device:outputVolume() or device:volume()
    if currentVolume ~= nil and math.abs(currentVolume - volume) < 0.5 then
        return
    end
    local ok = device:setOutputVolume(volume) or device:setVolume(volume)
    if not ok then
        ____exports.log.w(((("Failed to set output volume for " .. device:name()) .. " to ") .. tostring(volume)) .. "%")
    end
end
local function setOutputDevice(device, volume, silent)
    if silent == nil then
        silent = false
    end
    local currentDefault = hs.audiodevice.defaultOutputDevice()
    if not currentDefault or currentDefault:uid() ~= device:uid() then
        local ok = device:setDefaultOutputDevice()
        if not ok then
            ____exports.log.w(((("Failed to switch default output to " .. device:name()) .. " (") .. device:uid()) .. ")")
            if not silent then
                hs.alert.show("Failed to switch to " .. device:name())
            end
            return false
        end
    end
    if volume ~= nil then
        applyOutputVolume(device, volume)
    end
    return true
end
local function startHeadphonesGuard(operationId)
    stopGuardTimer()
    local startedAt = hs.timer.secondsSinceEpoch()
    local reapplyCount = 0
    activeGuardTimer = hs.timer.doEvery(
        guardCheckIntervalSeconds,
        function()
            if operationId ~= activeOperationId then
                stopGuardTimer()
                return
            end
            if hs.timer.secondsSinceEpoch() - startedAt >= guardDurationSeconds then
                stopGuardTimer()
                return
            end
            local headphones = hs.audiodevice.findOutputByUID(headphonesOutputUID)
            if not headphones then
                ____exports.log.i("AirPods disconnected during guard window; stopping guard")
                stopGuardTimer()
                return
            end
            local currentDefault = hs.audiodevice.defaultOutputDevice()
            if currentDefault and currentDefault:uid() == headphonesOutputUID then
                return
            end
            if reapplyCount >= maxGuardReapplies then
                ____exports.log.w("Reached max guard re-apply attempts for AirPods; stopping guard")
                stopGuardTimer()
                return
            end
            reapplyCount = reapplyCount + 1
            local revertedTo = currentDefault and ((currentDefault:name() .. " (") .. currentDefault:uid()) .. ")" or "none"
            ____exports.log.i(((((((("Default output reverted to " .. revertedTo) .. "; re-applying ") .. headphones:name()) .. " (") .. tostring(reapplyCount)) .. "/") .. tostring(maxGuardReapplies)) .. ")")
            if setOutputDevice(headphones, headphonesVolume, true) then
                muteBuiltInSpeakerSilently()
            end
        end
    )
end
local function convergeToHeadphones(operationId, device)
    if operationId ~= activeOperationId then
        return
    end
    if not setOutputDevice(device, headphonesVolume) then
        return
    end
    muteBuiltInSpeakerSilently()
    startHeadphonesGuard(operationId)
    hs.alert.show(((("Switched to " .. device:name()) .. " at ") .. tostring(headphonesVolume)) .. "%")
end
local function switchToBuiltInOutput()
    cancelPendingOperations()
    local device = findBuiltInSpeakerDevice()
    if not device then
        ____exports.log.w("Built-in speaker output device not found")
        hs.alert.show("Built-in output device not found")
        return
    end
    if setOutputDevice(device) then
        ____exports.log.i((("Switched to built-in speaker (" .. device:name()) .. "), muted=") .. tostring(device:outputMuted()))
        hs.alert.show("Switched to " .. device:name())
    end
end
local function triggerBluetoothConnect(operationId)
    local task = hs.task.new(
        blueutilPath,
        function(exitCode, _stdOut, stdErr)
            if operationId ~= activeOperationId then
                return
            end
            activeConnectTask = nil
            if exitCode ~= 0 then
                ____exports.log.w((("blueutil --connect exited with code " .. tostring(exitCode)) .. ": ") .. __TS__StringTrim(stdErr or ""))
            end
        end,
        {"--connect", headphonesBluetoothAddress}
    )
    if not task or not task:start() then
        ____exports.log.w((("Failed to start " .. blueutilPath) .. " --connect ") .. headphonesBluetoothAddress)
        return
    end
    activeConnectTask = task
end
local function connectAndSwitchToHeadphones()
    local operationId = cancelPendingOperations()
    local existingDevice = hs.audiodevice.findOutputByUID(headphonesOutputUID)
    if existingDevice then
        convergeToHeadphones(operationId, existingDevice)
        return
    end
    triggerBluetoothConnect(operationId)
    local startedAt = hs.timer.secondsSinceEpoch()
    activePollTimer = hs.timer.doEvery(
        connectPollIntervalSeconds,
        function()
            if operationId ~= activeOperationId then
                stopPollTimer()
                return
            end
            local device = hs.audiodevice.findOutputByUID(headphonesOutputUID)
            if device then
                stopPollTimer()
                convergeToHeadphones(operationId, device)
                return
            end
            if hs.timer.secondsSinceEpoch() - startedAt >= connectTimeoutSeconds then
                stopPollTimer()
                stopConnectTask()
                ____exports.log.w(("Timed out waiting for AirPods output device (" .. headphonesOutputUID) .. ")")
                hs.alert.show("AirPods output device not found")
            end
        end
    )
end
local function showAudioChooser()
    local choices = {{text = "AirPods", subText = "Connect Bluetooth, switch output, set volume to 45%, and mute built-in speaker", actionId = "headphones"}, {text = "Built-in Output", subText = "Switch to the built-in speaker output device", actionId = "built-in"}}
    local chooser = hs.chooser.new(function(choice)
        if not choice then
            return
        end
        if choice.actionId == "built-in" then
            switchToBuiltInOutput()
        elseif choice.actionId == "headphones" then
            connectAndSwitchToHeadphones()
        end
    end)
    chooser:choices(choices):placeholderText("Select an audio action..."):searchSubText(true):show()
end
function ____exports.apply(prefix)
    prefix.bind("a", "Audio", showAudioChooser)
end
return ____exports
