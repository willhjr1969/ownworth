# Content review pack (for a licensed professional)

Send this file, along with `VOICE_SCRIPT.md` (which contains every lesson in full), to the reviewer. A review by a licensed psychologist, therapist or counsellor builds trust with users, App Review and press. It also catches anything that could be unhelpful for vulnerable people.

## Who to ask

- **Credentials:** a licensed clinical psychologist (PhD/PsyD), LCSW, LPC or LMFT, ideally with CBT or self-compassion experience.
- **Where to find one:**
  - Psychology Today's therapist directory;
  - university psychology departments, where early-career clinicians often take review work;
  - LinkedIn;
  - professional networks.
- **Budget:** reviews like this are usually paid as a few hours of consulting. Agree the scope in writing first.
- **Credit:** ask for written permission to credit them by name in the app and listing. **Don't credit anyone who hasn't actually reviewed and approved the content.**

## About the app (for the reviewer)

Ownworth is a self-help iPhone app for self-esteem and self-compassion. It is positioned as general wellbeing and **not** as treatment. It has no accounts, and all data stays on the user's device.

### What to review

1. **Journeys:** 10 programmes and 54 short lessons with reflection prompts (full text in `VOICE_SCRIPT.md`). They draw on CBT (thought records, cognitive distortions, behavioural experiments, graded exposure), self-compassion, growth mindset, the imposter phenomenon and body image research.
2. **Thinking traps:** 8 cognitive distortions, each with a description and a questioning prompt (Reframe tool, in `Rise/Content.swift`).
3. **Reframe tool:** a 6-step thought record. The user rates belief in the thought (0–100%), picks a distortion, writes a balanced thought and rates belief again.
4. **Self-compassion break:** a 1, 3 or 5-minute guided breathing break with three steps (noticing, common humanity, kindness).
5. **Affirmations:** 80 lines in 8 collections (`Rise/Content.swift`).
6. **Feelings check-in:** 24 emotion words in 4 regions (energy × pleasantness), plus context tags.
7. **Monthly self-worth check:** the Rosenberg Self-Esteem Scale (public domain).
   - Scored 0–30 and shown as a personal trend, with no clinical labels.
   - Scores of 12 or below show a gentle suggestion to talk to a professional.
8. **Safety features:**
   - If written entries include crisis phrases (suicide, self-harm and similar), a support screen appears with 988 (call or text), findahelpline.com and emergency numbers.
   - Crisis resources are also always available in Settings.
   - Milestone celebrations and rating prompts are suppressed after a distressing entry.
9. **Disclaimers:** "not a medical device, not a substitute for professional care" appears in onboarding, on the Today screen, in Settings and in the Terms.

### Questions for the reviewer

1. Is any lesson inaccurate, oversimplified in a misleading way, or likely to be harmful to someone with depression, an eating disorder, trauma or suicidal thoughts?
2. Are the research references described fairly (Neff, Dweck, Clance & Imes, Rosenberg, CBT concepts)?
3. Is there any affirmation that could feel invalidating ("toxic positivity") on a very bad day?
4. Is the crisis phrase list sensible? What should be added or removed?
5. Is the wording of the support screen appropriate?
6. Is presenting the Rosenberg score as a trend, without labels, appropriate? Is the threshold of 12 or below for suggesting professional help reasonable?
7. Does the **Body Kindness** journey need any extra care or signposting for people with eating disorders?
8. Is there anything that should require a stronger "please see a professional" message?

### What you'll get back

Ask for a short written report: required changes, suggested changes, and a sentence you may quote, such as "Content reviewed by Dr. X, licensed clinical psychologist".

## After the review

1. Make the changes. For text changes, send me the report and I'll update `Content.swift`.
2. Set `AppInfo.contentReviewer` in `Rise/Growth.swift` to the exact credit line the reviewer approved.
3. Mention the review in your App Store description and featuring nomination.
