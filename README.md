# Ownworth: Self-Esteem Journal (iPhone)

A fully native SwiftUI app. No web views.

> **Before you publish:**
> - Read `COMPLIANCE.md` first.
> - The app is called **Ownworth**. Inside Xcode, the project, folders and targets are still named "Rise". Users never see those names.
> - Host `PRIVACY_POLICY.md` and `TERMS_OF_USE.md` online, then paste their URLs into `Links` in `Services.swift`.
> - Set your support email (and, once live, your App Store ID) in `AppInfo` in `Rise/Growth.swift`.

**Other guides in this folder:**

| File | What it's for |
|---|---|
| `STAY_LAWYER_FREE.md` | One-page legal guide: what's handled, five to-dos, ten red lines |
| `COMPLIANCE.md` | Detailed legal and App Store checklist |
| `VOICE_SCRIPT.md` | Script for recording human narration of all 54 lessons, with file names |
| `CLINICAL_REVIEW.md` | Pack to send a licensed therapist for a content review |
| `LAUNCH_PLAN.md` | TestFlight beta, featuring nomination, and getting your first ratings within Apple's rules |
| `STORE_LISTING.md`, `PRIVACY_POLICY.md`, `TERMS_OF_USE.md` | Text to publish |
| `STORE_LISTING_ES.md` | Spanish App Store listing |

## What's inside

**Today**
- A sky at the top of the screen that follows the real time of day: dawn, day, dusk and a starry night.
- Three daily rings: a morning intention, one practice, and an evening reflection.
- A streak, a daily question and an affirmation of the day.

**Check-ins**
- A colour-coded feelings map (energy × pleasantness) with 24 precise emotion words.
- Tags for what's shaping the feeling.
- An evening "three wins" step.

**Journeys**
- Twelve guided programmes, 64 days in total.
- Day 1 of every journey is free.
- Each lesson can be read aloud. Recorded narration plays automatically if you add the audio files (see `VOICE_SCRIPT.md`).

**Journal**
- Every entry is searchable.
- Tap an entry for full detail. Swipe to delete.

**Self-worth check**
- A monthly Rosenberg Self-Esteem Scale check (public domain), shown as a trend chart.

**Milestones**
- Twelve milestones, with a confetti celebration when you earn one.
- A weekly review in Insights.

**Intro music**
- An original 10-second smooth-jazz intro plays when the app opens. It fades in and out.
- It stays silent when the phone's silent switch is on, plays alongside the person's own music, and stops when they leave the app or start a lesson.
- Turn it off in Settings → Play intro music.
- To use a different clip, replace `Rise/Audio/intro-jazz.m4a`.

**Encouragement pop-ups**
- A short, uplifting line slides in when the app opens (at most every 4 hours) and after finishing a practice.
- They're switched off for 6 hours after a difficult entry.
- An optional midday encouragement notification is available.
- Both can be turned on or off in Settings.

**Quote cards**
- Shared affirmations become portrait image cards topped with the user's name or a photo of their signature.
- Set this up in Settings → Quote cards.

**Apple Watch**
- A quick feelings check-in from the wrist.
- It shows the streak, today's rings and the affirmation.
- Check-ins sync to the iPhone journal through WatchConnectivity, directly between the person's own devices.

**Spanish**
- The whole app is translated: interface, all 64 lessons, affirmations, prompts, feelings, reminders, widget and Watch.
- It switches automatically when the iPhone's language is Spanish.
- To test in Spanish: Product → Scheme → Edit Scheme → Run → Options → App Language → Spanish.
- Recorded Spanish narration goes in `Audio/` named `critic-3-es.m4a`.

**Safety**
- If an entry mentions suicide or self-harm, a support screen offers 988 and findahelpline.com.
- The check runs on the device only.

**Tools**
- **Reframe:** a guided CBT thought record that measures how much you believe the thought before and after.
- **Self-compassion break:** a breathing orb, with a 1, 3 or 5 minute timer.
- **Worth Vault:** a store of evidence for the hard days, with a full-screen shuffle.
- **Affirmations:** six collections in a full-screen, swipe-up deck.

**Insights**
- Mood trend (Swift Charts).
- Feelings breakdown and most-used words.
- "What lifts you": which parts of life go with better or worse moods.
- A five-week consistency grid and practice totals.

**Widgets**
- Small, medium and Lock Screen sizes.
- Show your affirmation, streak and rings, under a sky that changes through the day.

**Ownworth Plus (subscription)**
- 39.99 USD a year with a 7-day free trial, or 6.99 USD a month.
- Unlocks nine more journeys, 30- and 90-day insights, "What lifts you", seven more affirmation collections and three alternate app icons.
- Everything else is free, including all check-ins, tools, widgets and data export.

**Native features**
- Face ID lock.
- Morning and evening reminders, with a different message for each weekday.
- Siri and Shortcuts: "Check in with Ownworth", "Open my Worth Vault in Ownworth", and more.
- Tapping the widget opens the right screen.
- Affirmations can be shared as images.
- A polite rating prompt appears only after good moments. Settings also has a feedback button.
- Apple Health: check-ins saved as State of Mind, breaks saved as Mindful Minutes.
- Haptics and the share sheet.
- Full JSON export.
- Delete-all-data.
- Privacy manifest.

**Requirements:** Xcode 16 or newer. iOS 18 or later. iPhone only.

## 1. Run it

1. Unzip it and double-click `Rise.xcodeproj`.
2. Set your app ID:
   - Click the blue **Rise** project icon in the sidebar, then the **Rise** project (not a target), then **Build Settings**.
   - Search for `RISE_BUNDLE_ID` and change `com.williehouston.ownworth` to your own, e.g. `com.janesmith.rise`.
   - That one setting also sets the widget's ID (`….widget`) and the shared App Group (`group.…`). You can't change it after your first upload.
3. For **each** of the three targets (**Rise**, **RiseWidgetExtension** and **RiseWatch**), open **Signing & Capabilities** and pick your **Team**. Xcode registers the App Group and HealthKit for you.
4. Choose your iPhone at the top of the window and press ▶︎ (Cmd-R).

**Test purchases without paying.** The included `Rise.storekit` file simulates the subscriptions.
- If the paywall shows no prices, go to **Product → Scheme → Edit Scheme… → Run → Options → StoreKit Configuration** and select `Rise.storekit`.
- In debug builds, **Settings → Developer → Preview Ownworth Plus** unlocks everything for screenshots.
- **Replay onboarding** shows the first-run flow again.

**Add the widget:** long-press your Home Screen → Edit → Add Widget → Ownworth.

## 2. Set up App Store Connect

1. Join the Apple Developer Program (99 USD a year), then apply for the **App Store Small Business Program**, which cuts Apple's commission to 15%.
2. In App Store Connect → **Apps → +**, create the app with your bundle ID.
3. Under **Monetization → Subscriptions**:
   - Create a subscription group called "Ownworth Plus".
   - Add two subscriptions with these exact product IDs:
     - `ownworth.plus.yearly`: 1 year, 39.99 USD, with an **introductory offer** of a 1-week free trial.
     - `ownworth.plus.monthly`: 1 month, 6.99 USD.
   - Give each one a display name, a description and a review screenshot. The paywall screen works for the screenshot.
4. Under **Agreements, Tax and Banking**, accept the Paid Apps agreement and add your bank and tax details. Subscriptions won't work until you do.
5. Publish `PRIVACY_POLICY.md` as a web page (Notion, Google Sites or Carrd are fine).
   - Put its address in `Rise/Services.swift` (`Links.privacy`).
   - Put the same address in App Store Connect.
6. **App Privacy:** choose "Data Not Collected".
7. Copy the listing text from `STORE_LISTING.md`.

## 3. Screenshots

- Use the **iPhone 16 Pro Max** simulator, or whichever model App Store Connect asks for.
- Turn on **Preview Ownworth Plus**, add a few check-ins, then press Cmd-S on each screen.
- Suggested set:
  1. Today at dusk
  2. Feelings map
  3. Journeys
  4. Compassion break
  5. Worth Vault
  6. Insights
  7. Widgets
  8. Paywall

## 4. Upload

1. At the top of Xcode, choose **Any iOS Device (arm64)**.
2. **Product → Archive → Distribute App → App Store Connect → Upload**.
3. When the build appears in App Store Connect, attach it, add the subscriptions to the version, and **Add for Review**.

**Review notes to paste:**
> Ownworth is an offline self-reflection journal. No account is needed. To test Ownworth Plus, use the sandbox purchase on the paywall (Journeys tab → any locked journey). Native features: Face ID lock, reminders, widgets, Apple Health (State of Mind and Mindful Minutes), share sheet. Ownworth is not a medical device and does not diagnose or treat any condition; it shows crisis-line information in Settings and on the Today screen.

## Where things live

| File | What it holds |
|---|---|
| `Content.swift` | All lessons, feelings, affirmations, prompts and thinking traps. Edit the words here. |
| `Theme.swift` | Colours, type, the living sky, rings, buttons |
| `TodayView.swift`, `CheckInFlow.swift` | Today screen, morning intention, check-in flow |
| `JourneysView.swift`, `ToolsView.swift`, `VaultAndAffirmations.swift`, `InsightsView.swift` | The other tabs |
| `Store.swift` | Subscriptions and paywall |
| `Services.swift` | Reminders, Health, Face ID, widget data, export |
| `RiseWidget/RiseWidget.swift` | The widgets |

Raise **Build** (`CURRENT_PROJECT_VERSION`) for every upload, and **Version** (`MARKETING_VERSION`) for each public release. Both are set once at project level.

## If the Watch app blocks your first build

The Watch app is built into the iPhone app. If it causes build errors you want to set aside while testing the phone app:
1. Select the **Rise** target, then **Build Phases**.
2. Remove **RiseWatch** from *Target Dependencies* and from *Embed Watch Content*.
3. Add it back later. Better still, send me the errors and I'll fix them.

## Automatic builds on GitHub (no Mac needed to check for errors)

`.github/workflows/build.yml` builds the iPhone app, widget and Watch app on GitHub's free macOS servers every time the code changes.

1. On github.com, create a new **private** repository called `ownworth`.
2. Upload this folder's contents to it, or let Claude push it for you.
3. Open the **Actions** tab. A green tick means the app builds. A red cross lists every error under "List errors".
