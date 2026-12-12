import AVFoundation
import SwiftUI

/// Reads lessons aloud with the best English voice installed on the device.
@MainActor
@Observable
final class Speaker: NSObject, AVSpeechSynthesizerDelegate, AVAudioPlayerDelegate {
    static let shared = Speaker()

    private let synth = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?
    private(set) var isSpeaking = false

    /// A recorded narration bundled with the app, e.g. Audio/critic-3.m4a.
    static func narrationURL(for key: String) -> URL? {
        for ext in ["m4a", "mp3", "wav", "aac"] {
            if let url = Bundle.main.url(forResource: key, withExtension: ext) { return url }
            if let url = Bundle.main.url(forResource: key, withExtension: ext, subdirectory: "Audio") { return url }
        }
        return nil
    }

    static func hasNarration(for key: String) -> Bool { narrationURL(for: key) != nil }

    /// Plays the human narration when it exists, otherwise reads the text aloud.
    func play(key: String, fallbackText: String) {
        IntroMusic.shared.stop()
        if isSpeaking {
            stop()
            return
        }
        guard let url = Self.narrationURL(for: key) else {
            toggle(fallbackText)
            return
        }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.delegate = self
            p.play()
            player = p
            isSpeaking = true
        } catch {
            toggle(fallbackText)
        }
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.isSpeaking = false
            self.player = nil
        }
    }

    override init() {
        super.init()
        synth.delegate = self
    }

    func toggle(_ text: String) {
        if synth.isSpeaking {
            stop()
            return
        }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.47
        utterance.postUtteranceDelay = 0.2
        utterance.voice = Self.bestVoice()
        synth.speak(utterance)
        isSpeaking = true
    }

    func stop() {
        player?.stop()
        player = nil
        synth.stopSpeaking(at: .immediate)
        isSpeaking = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private static func bestVoice() -> AVSpeechSynthesisVoice? {
        let code = AVSpeechSynthesisVoice.currentLanguageCode()
        let lang = (code.hasPrefix("en") || code.hasPrefix("es")) ? code : "en-US"
        let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == lang }
        return voices.max { $0.quality.rawValue < $1.quality.rawValue } ?? AVSpeechSynthesisVoice(language: lang)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }
}
