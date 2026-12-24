/** @noSelfInFile */

import * as audio from './audio'
import * as codex from './codex'
import * as edge from './edge'
import { prefixController } from './modal'
import * as music from './music'

export const moduleName = 'prefix-ctrl-s'
export const log = hs.logger.new(moduleName, 'info')

export function apply(): void {
  log.i(`Initializing [${moduleName}] module...`)
  codex.apply(prefixController)
  edge.apply(prefixController)
  audio.apply(prefixController)
  music.apply(prefixController)
}
