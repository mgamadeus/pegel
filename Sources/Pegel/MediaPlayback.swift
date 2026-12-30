import Foundation

/// The player the media keys act on: Music, Spotify, a video in the browser.
enum MediaPlayback {
    private typealias SendCommand = @convention(c) (UInt32, CFDictionary?) -> DarwinBoolean

    /// From a private framework, so it is looked up at run time and may be missing. The play key would be public, but
    /// it toggles: it would start a player that has already paused.
    private static let send: SendCommand? = {
        guard let library = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote", RTLD_NOW),
              let symbol = dlsym(library, "MRMediaRemoteSendCommand") else { return nil }
        return unsafeBitCast(symbol, to: SendCommand.self)
    }()

    /// Does nothing if it is paused already.
    static func pause() {
        let pauseCommand: UInt32 = 1
        _ = send?(pauseCommand, nil)
    }
}
