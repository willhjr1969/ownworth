# Staying lawyer-free: the one-page guide

I'm not a lawyer, and no checklist can guarantee you'll never need one. But most app developers who end up needing a lawyer crossed one of the lines below. Ownworth was built to stay behind them. Keep it that way, and your risk stays low.

## ✅ Already done in the app

| Risk | How Ownworth avoids it |
|---|---|
| Health-data and privacy laws (GDPR, Washington's My Health My Data Act, state privacy laws) | Nothing leaves the user's devices. No accounts, servers, analytics, ads or third-party SDKs. You can't mishandle data you never receive. |
| Medical claims (FTC, FDA) | Clearly a self-help tool. No "treats", "cures" or "clinically proven" claims. Disclaimers appear in onboarding, Settings, the Terms and the listing. |
| Duty of care in a crisis | On-device crisis detection, with 988, findahelpline.com and emergency numbers. Cheerful pop-ups and rating prompts are suppressed after a hard entry. |
| Subscription laws (ROSCA, about 30 state auto-renewal laws) | Apple's purchase screen shows the price, length and auto-renewal before purchase. A "Manage or cancel subscription" button is one tap from Settings. Day 1 of every journey is free. |
| Copyright | All lessons, affirmations, artwork, icons and the jazz intro are original. The self-worth check is public domain and credited. Fonts are Apple's system fonts. |
| Trademark | The app was renamed from "Rise", which clashed with an existing app, to "Ownworth". |
| Impersonation on quote cards | Users are told to add only their own signature or name. The Terms say the same. |
| Fake reviews | The rating prompt appears only after good moments, has no rewards, and Apple limits it to 3 times a year. |
| Children (COPPA) | The app is for ages 13 and up, and collects no data from anyone. |
| Export rules | The app declares no non-exempt encryption. |

## ☐ Six things only you can do (no lawyer needed)

1. **Fill in the placeholders** in `PRIVACY_POLICY.md` and `TERMS_OF_USE.md`: your name or company, email, state and date. Publish both online, then paste the links into `Links` in `Services.swift` and into App Store Connect.
2. **Check the name.** Search "Ownworth" at https://tmsearch.uspto.gov. Optionally, file a trademark yourself in class 9; the base fee is 350 USD per class.
3. **Form an LLC** through your state's website, often 50–300 USD. If anything ever goes wrong, the LLC is what gets sued, not you personally. Sell the app as the LLC, using its DUNS number for Apple enrollment.
4. **Answer Apple's questionnaires honestly:**
   - App Privacy → "Data Not Collected".
   - Age rating → declare the wellness topics, then set the rating to **13+** to match your Terms.
   - EU trader status → yes, if you sell subscriptions. Use a business address.
5. **Check your logo's licence.** Your signature logo was made with the Davinci AI image tool. Make sure your plan allows commercial use in an app you sell. Watermarked free plans often don't.
6. **Keep records:** your Apple tax forms, App Store income, and a copy of each version of the privacy policy and terms.

## 🚫 The red lines: don't cross these without a lawyer

1. **Don't add servers, accounts, cloud sync or analytics** that receive journal, mood or health data. That brings in health-data laws with private lawsuits, data-breach duties and much more.
2. **Don't add AI chat or AI-written advice** about mental health.
3. **Don't make medical claims,** such as "reduces anxiety", "treats depression", "clinically proven" or "therapist in your pocket". Don't post outcome statistics you can't prove.
4. **Don't use music, images, quotes, logos or characters you didn't create or license.** That includes song lyrics and famous quotes from living authors.
5. **Don't use testimonials, reviews or expert names** without written permission. Never invent them.
6. **Don't target children under 13,** or add features meant for them.
7. **Don't make subscriptions hard to cancel,** hide the price, or start charging without clear consent.
8. **Don't partner with employers, schools, insurers or therapists** to share user information.
9. **Don't sell or share user data.** You don't collect any, so keep it that way.
10. **Don't ignore a legal letter.** If you ever receive a demand letter or trademark complaint, that's the moment to pay for a one-hour consultation. Many state bar associations run low-cost referral services.

## If you change the app later

Before any update, ask three questions:

1. Does any user data leave the phone?
2. Does any new text make a health claim?
3. Am I using anything I didn't make?

If all three answers are "no", you're very likely still in the clear.
