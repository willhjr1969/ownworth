# Compliance checklist

Start with `STAY_LAWYER_FREE.md`, the one-page version. This file has the details.

I'm not a lawyer, and this isn't legal advice. This checklist covers the issues that most often get apps like this rejected, or get their developers into trouble. Items marked ✅ are already handled in the app. Items marked ☐ need you before you submit.

## 1. Name and trademark ✅ (with ☐ for you)

- **Why the name changed:** the original name, "Rise", clashed with "RISE: Sleep Tracker" (Rise Science Inc), which is in the same category and has millions of users. The app is now **Ownworth**: "own your worth".
- **Checks so far:** web and App Store searches in December 2026 found no app called Ownworth. Other options were already taken: Aubade (three apps), Dawn, Sunrise, SelfRise and Valia.
- ☐ **Before you commit, confirm it yourself:**
  - **USPTO trademark search** (free): https://tmsearch.uspto.gov. Search "Ownworth" and close spellings, especially in class 9 (software) and class 44.
  - **The App Store:** search "Ownworth". App names must be unique, and App Store Connect tells you immediately if a name is taken.
  - **The web address:** check whether ownworth.com or ownworth.app is available, for your privacy policy and support pages.
- ☐ **Optional:** a US trademark application for "Ownworth" in class 9 costs a few hundred dollars and can be filed online without a lawyer.

## 2. Health and medical claims ✅

- **Disclaimers:**
  - The app says it is not a medical device and does not diagnose, treat, cure or prevent any condition.
  - This appears in Settings → About, during onboarding, on the Today screen, in the Terms and in the listing.
- **Claims:**
  - No "clinically proven" or "treats anxiety/depression" claims anywhere.
  - Lessons mention research ideas (CBT, self-compassion, growth mindset) as education, without promising outcomes.
- **No implied endorsement:** researchers' names appear only as citations inside lessons, never in marketing or tool screens.
- **Keep it that way:** don't add testimonials, outcome statistics or medical claims to your listing or ads unless you can substantiate them (US FTC rules).

## 3. Crisis safety ✅

- **Resources:** crisis support is always one tap away in Settings → Crisis support. It offers:
  - calling 988 and texting 988 (US);
  - findahelpline.com, a verified international directory;
  - local emergency numbers.
- **On-device detection:**
  - Entries that mention suicide or self-harm automatically bring up a support screen.
  - This runs only on the device and is described in the privacy policy.
  - The app never claims to monitor anyone, and states it can't respond to emergencies.

## 4. Privacy ✅ (with ☐ for you)

- **What's already in place:**
  - No data collection, accounts, analytics, ads or third-party SDKs.
  - A privacy manifest (`PrivacyInfo.xcprivacy`) is included, with the required reasons for UserDefaults use.
  - Users can export and delete all their data.
- ☐ **Host `PRIVACY_POLICY.md`:** fill in the placeholders and publish it at a public URL.
- ☐ **Point the app and App Store Connect at it:** put the URL in `Links.privacy` (Services.swift) and in App Store Connect.
- ☐ **App Privacy label:** in App Store Connect, answer **"Data Not Collected"**. This is accurate, because nothing leaves the device.

## 5. Apple Health (guideline 5.1.3) ✅

- **What the app does with Health:**
  - It only writes (State of Mind and Mindful Minutes) and never reads.
  - Writing is opt-in, and the usage descriptions explain what's saved.
  - Health data is never used for ads and never shared.
- **No iCloud sync:** Apple's guideline 5.1.3(ii) bars storing personal health information in iCloud, so the app keeps the journal on the device only.
- ☐ **Mention it in the listing:** Apple requires the Health integration to be clear in your marketing text. The included listing does this.

## 6. Subscriptions (guideline 3.1.2 and Schedule 2) ✅ (with ☐ for you)

- **What the purchase screen covers:**
  - It's Apple's own subscription screen, which shows the title, length and price of each plan.
  - Restore purchases is included.
  - It links to the privacy policy and terms.
  - The required auto-renewal disclosure appears above the purchase buttons.
- **Free tier:** the core app is free, and Day 1 of every journey is free, so users can judge the value before paying.
- ☐ **Host `TERMS_OF_USE.md`:** fill it in, publish it, and put its URL in `Links.terms` (Services.swift).
- ☐ **Add both links to your App Store description:** the privacy policy and Terms of Use (EULA). The listing template includes them.
- ☐ **Set up the products:** create both subscriptions in App Store Connect with the exact product IDs, a review screenshot each, and the Paid Apps agreement signed.

## 7. The self-worth check ✅

- **Licence:** the Rosenberg Self-Esteem Scale is public domain (University of Maryland), and the app credits it in Settings and on the check screen.
- **No labels:** the app gives no "low/normal/high" verdict, because the scale's maintainers say there are no set cut-off points. It presents the score as a personal trend.
- **Gentle signposting:** a very low score shows a suggestion to talk to a professional.

## 8. Content and copyright ✅

- All lessons, affirmations, prompts and artwork are original to this project.
- The 10-second smooth-jazz intro (`Rise/Audio/intro-jazz.m4a`) is an original composition created for this app. It contains no samples and no existing songs, so there is nothing to license. If you swap in other music, use only tracks you have a licence for.
- No song lyrics, quotes from books, brand logos or Apple logos are used.
- The listing and app refer to Apple features by name only ("Apple Health", "Siri", "Face ID"), which Apple permits.

## 9. Age rating ☐

- Answer Apple's age-rating questionnaire honestly. Declare "Medical or Treatment Information: infrequent/mild" and "Health or Wellness Topics", since it discusses mental health and mentions suicide in crisis resources.
- The Terms set a minimum age of 13.

## 10. Selling in the EU ☐

- **Trader status:** the EU's Digital Services Act requires you to declare in App Store Connect whether you're a "trader". If you sell subscriptions, you almost certainly are.
- **What becomes public:** your address, phone number and email are shown on your EU App Store page.
- **If you'd rather not publish your home address:** consider a business address, a virtual office or an LLC.

## 11. Business basics ☐ (optional but sensible)

- **LLC:** forming an LLC (often 50–500 USD depending on your state) separates your personal assets from the app business. It's commonly done without a lawyer through your state's website.
- **Taxes:** fill in Apple's tax forms in App Store Connect, and keep records of your App Store income.
- **Insurance:** general and professional liability insurance for wellness apps exists. It's optional, but worth a quote once you have revenue.

## When a lawyer *is* worth it

- If you start collecting data on a server, add accounts, or add AI chat.
- If you partner with therapists or employers, or make health claims.
- If you receive a trademark or legal complaint.

## 12. Added since the first review ✅

- **Apple Watch:** data travels only between the user's own iPhone and Watch, through WatchConnectivity, and is covered in the privacy policy.
- **Signature photos and quote cards:** processed on the device. The original photo isn't kept. Users are told to use only their own signature or name. The Terms cover content people share.
- **Spanish:**
  - The interface and content are fully translated.
  - Legal documents are in English, with a clause saying the English version applies.
  - For Spanish legal pages, use a professional translator.
- **Intro music:** an original composition, silent in silent mode, with an on/off switch.
- **Encouragement pop-ups and the midday notification:** generic, non-medical messages that can be switched off and are suppressed after distress.
- **Subscription cancellation:** a "Manage or cancel subscription" button in Settings. The FTC's 2024 click-to-cancel rule was vacated in July 2025, but the FTC still enforces ROSCA, and about 30 states have their own auto-renewal laws, so easy cancellation still matters.
- **Health data:** the privacy policy now states that no consumer health data is collected, because it never leaves the device. This is the key protection under laws like Washington's My Health My Data Act, which allows private lawsuits.
- **Welcome screen and signature logo:** the thank-you text matches the person's status ("Thank you for choosing Ownworth" for everyone; purchase thanks only after a real purchase or for active Plus members), so it never claims someone paid when they didn't. The founder signature logo was made with the Davinci AI image tool. **Before launch, check that your Davinci plan allows commercial use**, and remove the logo if it doesn't.
