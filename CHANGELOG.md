## 1.1.27
* Synchronously detach surfaces and release native players (with a bounded timeout) in `FplayerPlugin.onDetachedFromEngine` to prevent Mali/GLES destroyed-mutex crashes on engine teardown.
* Suppress stale native error and state callbacks while `reset()` is in flight until the next `setDataSource`, and ignore orphan `idle -> error` transitions without an exception code.

## 1.1.26
* Upgrade `fplayer-core` to `1.1.0-sarmay.5`:
  * Fix shared `ByteBuffer` reuse in `SDL_AMediaFormatJava_setBuffer` and split H.264 SPS (`csd-0`) / PPS (`csd-1`) buffers for Android MediaCodec.
  * Drop backward-PTS out-of-order MediaCodec output frames within the same playback serial when output reordering is disabled.
  * Prioritize hardware Codec 2.0 (`c2.*`) decoders via `MediaCodecList(REGULAR_CODECS)` and blacklist legacy Huawei/HiSilicon OMX AVC decoders.

## 1.1.25
* Serialize Android native `IjkMediaPlayer` lifecycle/control calls (`stop`, `reset`, `release`, `setDataSource`, `prepareAsync`, `start`, `pause`, `setOption`) on a single background executor to prevent `ffp_wait_stop_l` main-thread ANRs and cross-thread state races.
* Automatically reset, reapply per-source native options, and retry `setDataSource` once when a stale `FFP_MSG_ERROR` transitions native state to error right after `reset()` during rapid episode switching.
* Stop double-releasing `SurfaceTexture` alongside `SurfaceTextureEntry.release()` in `FPlayer.release()`, and guard native callbacks after release.
* Guard `panel2` `onVideoTimeChangeEnd` against negative `_seekPos` / non-playable states, check `mounted` in vertical brightness/volume gesture callbacks, and fix the `seekTo` `ArgumentError` message label.

## 1.1.24
* Add optional `FPanelLabels` to `fPanelBuilder` so all built-in panel texts can be localized (defaults unchanged).
* Add three-zone double-tap gestures: left/right zones seek by `doubleTapSeekSeconds` (default 15s, `<= 0` disables) with on-screen hints, center zone toggles play/pause.
* Add `onSelectVideo` callback so hosts can take over episode switching from the fullscreen episode list.
* Add `topActions` to insert custom buttons into the top control bar (e.g. aspect ratio, sleep timer, PiP).
* Add `hidePanel` to hide the whole control panel (e.g. in Android picture-in-picture mode).
* Add widget tests for panel labels and controls.

## 1.1.23
* Disable the Android native GLES snapshot path and detach the player surface before native release to avoid Mali renderer lifecycle crashes.
* Serialize native snapshot renderer access with the vout mutex and fix partial EGL/window cleanup.

## 1.1.22
* Restore persistent player/format/codec/host options and required native player options across `reset()`, normalize HTTP reconnect options to `formatCategory`, and clamp `bufferPercent` to `0..100`.

## 1.1.21
* Preserve an optional native secondary error code in `FException` diagnostics.

## 1.1.20
* Add an iOS XCFramework with arm64 device and arm64/x86_64 simulator slices.
* Fix black video textures after resetting or switching sources on Apple Silicon simulators.
* Preserve and synchronize Flutter texture pixel buffers across playback and shutdown.
* Use dynamic CocoaPods frameworks in the iOS example for Xcode 26 compatibility.
* Upgrade the maintained Android core to `1.1.0-sarmay.3`.

## 1.1.19
* Upgrade Android to the maintained `io.github.sarmay:fplayer-core:1.1.0-sarmay.2` artifact based on upstream core 1.1.0.
* Require the Android core release to pass 16KB ELF verification, with final APK ZIP alignment checked in consumer CI.
* Verify the release example APK keeps all native libraries and ZIP entries 16KB compatible.
* Keep iOS on the separately validated CocoaPods `fplayer-core 1.0.4` release.
* Ignore stale or duplicate native state callbacks after playback has already advanced.
* Keep play and pause controls synchronized across prepare, pause, resume, reset, and source changes.

## 1.1.18
* Improve fullscreen title contrast and typography, with the drama name as the primary title and the episode as secondary text.
* Keep long player titles and subtitles from colliding with fullscreen controls.

## 1.1.17
* Keep fullscreen controls inside display cutout and system gesture safe areas.
* Fix fullscreen route cleanup so system back and view disposal restore the player reliably.
* Trigger automatic next-episode playback only once per completed-state transition.

## 1.1.16
* Upgrade the development baseline to Flutter 3.41, Dart 3.11, Java 17, and iOS 13.
* Fix player view listener cleanup, HTTP header ordering, volume mode validation, and screenshot state cleanup.
* Preserve the native Android playback position across long pauses before resuming.

## 1.1.15
* 修复试看提示出来后调用play方法，后台还能播放问题

## 1.1.14
* 新增视频时间更新回调触发间隔参数onVideoTimeChangeInterval
