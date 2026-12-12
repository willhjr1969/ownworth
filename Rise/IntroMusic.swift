import AVFoundation

/// A 10-second original smooth-jazz intro that plays when the app opens.
/// It uses the "ambient" audio setting, so it stays silent when the iPhone's
/// silent switch is on and plays alongside (never interrupts) the person's own music.
@MainActor
final class IntroMusic: NSObject, AVAudioPlayerDelegate {
    static let shared = IntroMusic()
    static let enabledKey = "introMusicOn"

    private var player: AVAudioPlayer?
    private var playedThisLaunch = false

    var enabled: Bool {
        UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    func playOnLaunch() {
        guard enabled, !playedThisLaunch else { return }
        playedThisLaunch = true
        let url = Bundle.main.url(forResource: "intro-jazz", withExtension: "m4a")
            ?? Bundle.main.url(forResource: "intro-jazz", withExtension: "m4a", subdirectory: "Audio")
        guard let url else { return }

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        guard let p = try? AVAudioPlayer(contentsOf: url) else { return }
        p.delegate = self
        p.volume = 0.0
        p.prepareToPlay()
        p.play()
        p.setVolume(0.7, fadeDuration: 0.4)
        player = p
    }

    /// Fades out and stops, e.g. when the app goes to the background or a lesson is read aloud.
    func stop() {
        guard let p = player else { return }
        if p.isPlaying {
            p.setVolume(0, fadeDuration: 0.5)
            Task {
                try? await Task.sleep(for: .seconds(0.55))
                p.stop()
                if self.player === p { self.player = nil }
            }
        } else {
            player = nil
        }
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.player = nil }
    }
}
