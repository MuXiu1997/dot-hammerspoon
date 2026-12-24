/** @noSelfInFile */

import type { PrefixController } from './modal'

export const moduleName = 'prefix-ctrl-s.audio'
export const log = hs.logger.new(moduleName, 'info')

const blueutilPath = '/opt/homebrew/bin/blueutil'
const builtInSpeakerUID = 'BuiltInSpeakerDevice'
const headphonesBluetoothAddress = '50-f3-51-0c-32-f7'
const headphonesOutputUID = `${headphonesBluetoothAddress.toUpperCase()}:output`
const headphonesVolume = 45

const connectPollIntervalSeconds = 0.3
const connectTimeoutSeconds = 8
const guardCheckIntervalSeconds = 0.5
const guardDurationSeconds = 6
const maxGuardReapplies = 3

let activeOperationId = 0
let activePollTimer: hs.timer.Timer | undefined
let activeGuardTimer: hs.timer.Timer | undefined
let activeConnectTask: hs.task.Task | undefined

function stopPollTimer(): void {
  if (activePollTimer) {
    activePollTimer.stop()
    activePollTimer = undefined
  }
}

function stopGuardTimer(): void {
  if (activeGuardTimer) {
    activeGuardTimer.stop()
    activeGuardTimer = undefined
  }
}

function stopConnectTask(): void {
  if (activeConnectTask) {
    if (activeConnectTask.isRunning()) {
      activeConnectTask.terminate()
    }
    activeConnectTask = undefined
  }
}

function cancelPendingOperations(): number {
  activeOperationId += 1
  stopPollTimer()
  stopGuardTimer()
  stopConnectTask()
  return activeOperationId
}

function findBuiltInSpeakerDevice(): hs.audiodevice.AudioDevice | undefined {
  const byUid = hs.audiodevice.findOutputByUID(builtInSpeakerUID)
  if (byUid) {
    return byUid
  }

  return hs.audiodevice.allOutputDevices().find((device) => {
    return device.transportType() === 'Built-in' && !device.uid().includes('Headphone')
  })
}

function muteBuiltInSpeakerSilently(): void {
  const speaker = findBuiltInSpeakerDevice()
  if (!speaker) {
    log.w('Built-in speaker device not found; skipped muting')
    return
  }

  if (speaker.outputMuted() === true) {
    log.i(`Built-in speaker (${speaker.name()}) is already muted`)
    return
  }

  const ok = speaker.setOutputMuted(true)
  if (ok) {
    log.i(`Muted built-in speaker (${speaker.name()})`)
  }
  else {
    log.w(`Failed to mute built-in speaker (${speaker.name()})`)
  }
}

function applyOutputVolume(device: hs.audiodevice.AudioDevice, volume: number): void {
  const currentVolume = device.outputVolume() ?? device.volume()
  if (currentVolume !== undefined && Math.abs(currentVolume - volume) < 0.5) {
    return
  }

  const ok = device.setOutputVolume(volume) || device.setVolume(volume)
  if (!ok) {
    log.w(`Failed to set output volume for ${device.name()} to ${volume}%`)
  }
}

function setOutputDevice(device: hs.audiodevice.AudioDevice, volume?: number, silent = false): boolean {
  const currentDefault = hs.audiodevice.defaultOutputDevice()
  if (!currentDefault || currentDefault.uid() !== device.uid()) {
    const ok = device.setDefaultOutputDevice()
    if (!ok) {
      log.w(`Failed to switch default output to ${device.name()} (${device.uid()})`)
      if (!silent) {
        hs.alert.show(`Failed to switch to ${device.name()}`)
      }
      return false
    }
  }

  if (volume !== undefined) {
    applyOutputVolume(device, volume)
  }

  return true
}

function startHeadphonesGuard(operationId: number): void {
  stopGuardTimer()

  const startedAt = hs.timer.secondsSinceEpoch()
  let reapplyCount = 0

  activeGuardTimer = hs.timer.doEvery(guardCheckIntervalSeconds, () => {
    if (operationId !== activeOperationId) {
      stopGuardTimer()
      return
    }

    if (hs.timer.secondsSinceEpoch() - startedAt >= guardDurationSeconds) {
      stopGuardTimer()
      return
    }

    const headphones = hs.audiodevice.findOutputByUID(headphonesOutputUID)
    if (!headphones) {
      log.i('AirPods disconnected during guard window; stopping guard')
      stopGuardTimer()
      return
    }

    const currentDefault = hs.audiodevice.defaultOutputDevice()
    if (currentDefault && currentDefault.uid() === headphonesOutputUID) {
      return
    }

    if (reapplyCount >= maxGuardReapplies) {
      log.w('Reached max guard re-apply attempts for AirPods; stopping guard')
      stopGuardTimer()
      return
    }

    reapplyCount += 1
    const revertedTo = currentDefault ? `${currentDefault.name()} (${currentDefault.uid()})` : 'none'
    log.i(`Default output reverted to ${revertedTo}; re-applying ${headphones.name()} (${reapplyCount}/${maxGuardReapplies})`)

    if (setOutputDevice(headphones, headphonesVolume, true)) {
      muteBuiltInSpeakerSilently()
    }
  })
}

function convergeToHeadphones(operationId: number, device: hs.audiodevice.AudioDevice): void {
  if (operationId !== activeOperationId) {
    return
  }

  if (!setOutputDevice(device, headphonesVolume)) {
    return
  }

  muteBuiltInSpeakerSilently()
  startHeadphonesGuard(operationId)
  hs.alert.show(`Switched to ${device.name()} at ${headphonesVolume}%`)
}

function switchToBuiltInOutput(): void {
  cancelPendingOperations()

  const device = findBuiltInSpeakerDevice()
  if (!device) {
    log.w('Built-in speaker output device not found')
    hs.alert.show('Built-in output device not found')
    return
  }

  if (setOutputDevice(device)) {
    log.i(`Switched to built-in speaker (${device.name()}), muted=${String(device.outputMuted())}`)
    hs.alert.show(`Switched to ${device.name()}`)
  }
}

function triggerBluetoothConnect(operationId: number): void {
  const task = hs.task.new(
    blueutilPath,
    (exitCode, _stdOut, stdErr) => {
      if (operationId !== activeOperationId) {
        return
      }
      activeConnectTask = undefined
      if (exitCode !== 0) {
        log.w(`blueutil --connect exited with code ${exitCode}: ${(stdErr ?? '').trim()}`)
      }
    },
    ['--connect', headphonesBluetoothAddress],
  )

  if (!task || !task.start()) {
    log.w(`Failed to start ${blueutilPath} --connect ${headphonesBluetoothAddress}`)
    return
  }

  activeConnectTask = task
}

function connectAndSwitchToHeadphones(): void {
  const operationId = cancelPendingOperations()

  const existingDevice = hs.audiodevice.findOutputByUID(headphonesOutputUID)
  if (existingDevice) {
    convergeToHeadphones(operationId, existingDevice)
    return
  }

  triggerBluetoothConnect(operationId)

  const startedAt = hs.timer.secondsSinceEpoch()
  activePollTimer = hs.timer.doEvery(connectPollIntervalSeconds, () => {
    if (operationId !== activeOperationId) {
      stopPollTimer()
      return
    }

    const device = hs.audiodevice.findOutputByUID(headphonesOutputUID)
    if (device) {
      stopPollTimer()
      convergeToHeadphones(operationId, device)
      return
    }

    if (hs.timer.secondsSinceEpoch() - startedAt >= connectTimeoutSeconds) {
      stopPollTimer()
      stopConnectTask()
      log.w(`Timed out waiting for AirPods output device (${headphonesOutputUID})`)
      hs.alert.show('AirPods output device not found')
    }
  })
}

function showAudioChooser(): void {
  const choices = [
    {
      text: 'AirPods',
      subText: 'Connect Bluetooth, switch output, set volume to 45%, and mute built-in speaker',
      actionId: 'headphones',
    },
    {
      text: 'Built-in Output',
      subText: 'Switch to the built-in speaker output device',
      actionId: 'built-in',
    },
  ]

  const chooser = hs.chooser.new((choice: any) => {
    if (!choice) {
      return
    }

    if (choice.actionId === 'built-in') {
      switchToBuiltInOutput()
    }
    else if (choice.actionId === 'headphones') {
      connectAndSwitchToHeadphones()
    }
  })

  chooser.choices(choices)
    .placeholderText('Select an audio action...')
    .searchSubText(true)
    .show()
}

export function apply(prefix: PrefixController): void {
  prefix.bind('a', 'Audio', showAudioChooser)
}
