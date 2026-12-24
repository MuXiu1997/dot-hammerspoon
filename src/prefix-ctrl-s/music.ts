/** @noSelfInFile */

import type { PrefixController } from './modal'

export const moduleName = 'prefix-ctrl-s.music'
export const log = hs.logger.new(moduleName, 'info')

const NETEASE_MUSIC_BUNDLE_ID = 'com.netease.163music'

const PAUSE_MENU_PATHS: string[][] = [
  ['控制', '暂停'],
  ['Controls', 'Pause'],
]

const PLAY_MENU_PATHS: string[][] = [
  ['控制', '播放'],
  ['Controls', 'Play'],
]

function trySelectMenuPath(app: hs.application.Application, paths: string[][]): boolean {
  for (const path of paths) {
    if (app.selectMenuItem(path) === true) {
      return true
    }
  }
  return false
}

export function toggleNetEaseMusicPlayback(): void {
  const app = hs.application.get(NETEASE_MUSIC_BUNDLE_ID)
  if (!app || !app.isRunning()) {
    log.i('163music is not running')
    hs.alert.show('163music is not running')
    return
  }

  if (trySelectMenuPath(app, PAUSE_MENU_PATHS)) {
    log.i('Paused 163music')
    hs.alert.show('163music: Paused')
    return
  }

  if (trySelectMenuPath(app, PLAY_MENU_PATHS)) {
    log.i('Resumed 163music')
    hs.alert.show('163music: Playing')
    return
  }

  log.w('Failed to toggle 163music playback via menu item')
  hs.alert.show('Failed to toggle 163music')
}

export function apply(prefix: PrefixController): void {
  prefix.bind('m', '163music Play/Pause', toggleNetEaseMusicPlayback)
}
