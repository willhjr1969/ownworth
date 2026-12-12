import SwiftUI

/// Settings you fill in once before launch.
enum AppInfo {
    /// Where "Send feedback" emails go.
    static let supportEmail = "willhjr1969@aol.com"

    /// Your numeric App Store ID (App Store Connect → App Information → Apple ID).
    /// Leave nil until the app is live; the "Rate" button stays hidden until then.
    static let appStoreID: String? = "6846317315"

    /// Only fill this in after a licensed professional has actually reviewed the content,
    /// e.g. "Dr. Jane Smith, PsyD, licensed clinical psychologist". Shown in Settings › About.
    static let contentReviewer: String? = nil

    /// The voice of the recorded lessons. Shown under a lesson's title only when that
    /// lesson has a recording in the Audio folder, and in Settings › About.
    static let narrator = "Willie Houston III"

    /// Signs the welcome screen (the FounderSignature image in Assets).
    static let founder = "Willie Houston III"

    static var writeReviewURL: URL? {
        appStoreID.flatMap { URL(string: "https://apps.apple.com/app/id\($0)?action=write-review") }
    }

    static var feedbackURL: URL? {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let subject = "Ownworth feedback (\(version))".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Feedback"
        return URL(string: "mailto:\(supportEmail)?subject=\(subject)")
    }
}

/// Decides when it's respectful to show Apple's rating prompt.
/// Apple already limits the prompt to three times a year; this is stricter on purpose:
/// only after a good moment, only once someone has used the app on 5+ days,
/// at most once per app version and never within 120 days of the last ask.
enum ReviewPolicy {
    private static let versionKey = "reviewPromptVersion"
    private static let lastKey = "reviewPromptLast"

    static func shouldAsk(activeDays: Int) -> Bool {
        let d = UserDefaults.standard
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1"
        guard activeDays >= 5 else { return false }
        guard d.string(forKey: versionKey) != version else { return false }
        let last = d.double(forKey: lastKey)
        guard last == 0 || Date.now.timeIntervalSince1970 - last > 120 * 86_400 else { return false }
        d.set(version, forKey: versionKey)
        d.set(Date.now.timeIntervalSince1970, forKey: lastKey)
        return true
    }
}
