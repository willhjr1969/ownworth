# Narration script

**Total:** 64 lessons, about 3,988 words, roughly 28 minutes of finished audio. Many narrators charge per finished minute, so use this figure for quotes.
This is the script for recording a voice actor reading Ownworth's 64 journey lessons. Each recording takes about 45–75 seconds.

## Recording it in your own voice (Willie)

You don't need a studio. Most people finish all 64 lessons in two or three sittings.

1. **Set up:**
   - Pick a small, soft room. A walk-in closet full of clothes is perfect.
   - Turn off fans and air conditioning, and put your phone on Do Not Disturb.
   - Use your iPhone's **Voice Memos** app, or a USB microphone on your Mac. Keep the mic about a hand's width from your mouth, slightly to the side.
   - In Voice Memos settings, set **Audio Quality → Lossless**.
2. **Record one lesson per memo.**
   - Wait a beat, then read the lesson title, the reading, "Take a moment to reflect", then the prompt.
   - If you stumble, pause, then start the sentence again. Trim the mistake afterwards, or just re-record; each lesson is only about a minute.
3. **Name each memo** with the file name shown in this script, e.g. `critic-3`.
4. **Share or drag the memos** into a folder on your Mac, then run the checker. In Terminal:
   ```
   bash tools/check_narration.sh ~/Desktop/MyRecordings
   ```
   It converts everything to the right format, copies the files into `Rise/Audio`, and lists any lessons still missing.
5. **Build and run.** Each lesson you've recorded shows "Narrated by Willie Houston III" and plays your voice. Lessons you haven't recorded yet still use the iPhone voice, so you can add them a few at a time.

**Tips:** smile slightly while you read. It warms the voice. Read a little slower than feels natural, and drink water between lessons.

## Hiring a narrator instead

1. **Hire a voice.** Find a warm, calm, unhurried narrator, for example on Voices.com, Fiverr Pro or Backstage. Ask for:
   - a sample first;
   - full commercial rights to use the recordings in an app.
2. **Recording specs:**
   - a quiet room, no music;
   - 44.1 kHz, mono, exported as **.m4a (AAC, 128 kbps)**;
   - peak around −3 dB, with light noise reduction only;
   - 0.5 seconds of silence at the start and the end.
3. **Name each file exactly as shown,** e.g. `critic-3.m4a`.
4. **Add them to the app:** in Finder, create a folder called `Audio` inside the project's `Ownworth` folder and drop the files in. Xcode picks them up automatically.
5. **That's it.** The Listen button plays the recording, and its label changes to "Listen (narrated)". Any lesson without a recording falls back to the iPhone's voice.

**Direction for the narrator:**
- Speak like a kind friend who happens to be a good teacher, not a meditation guru or an advertiser.
- Pause for a breath between paragraphs, and for about two seconds before "Take a moment to reflect".
- Read the prompt slowly, as a real question.

**Spanish narration:** record the Spanish text of each lesson with a native Spanish-speaking narrator. The Spanish text is in `Rise/Localization.swift`, or ask me for a Spanish script. Name the files with `-es`, e.g. `critic-3-es.m4a`. The app plays them automatically when the phone is set to Spanish.

---

## Foundations of Self-Worth  
*Five days to understand where your worth really comes from.*

### `foundations-1.m4a`: Day 1, Worth isn't earned

Worth isn't earned.

Self-esteem is the overall opinion you hold of yourself. Healthy self-esteem isn't thinking you're better than anyone. It's a steady sense that you are acceptable as a person, while still wanting to grow. Many of us learned the opposite: that worth is something you earn with grades, looks or approval. Earned worth can always be taken away, which is why it feels so fragile.

*[pause]* Take a moment to reflect.

*[slowly]* Where did you learn that you had to earn your worth? Write about one early message you absorbed.

<sub>90 words · about 39 seconds</sub>

### `foundations-2.m4a`: Day 2, Esteem vs. confidence

Esteem vs. confidence.

Confidence is about skills: 'I can give a good presentation.' Self-esteem is about you: 'I'm okay even if the presentation goes badly.' You can be confident at work and still feel unworthy at home. Building self-esteem means strengthening the foundation, so a bad day stays a bad day instead of becoming proof that you're not enough.

*[pause]* Take a moment to reflect.

*[slowly]* Name one area where you feel capable but still doubt your worth. What would change if a mistake there didn't define you?

<sub>86 words · about 37 seconds</sub>

### `foundations-3.m4a`: Day 3, Meet your inner critic

Meet your inner critic.

Most people have a voice that narrates their flaws. It often began as protection, trying to keep you safe from rejection by getting there first. The problem is that it never stops. Today, just notice it. Give it a name if you like. You don't have to fight it; you only have to stop mistaking it for the truth.

*[pause]* Take a moment to reflect.

*[slowly]* Write down three things your inner critic said this week, word for word. Then write who it sounds like.

<sub>87 words · about 37 seconds</sub>

### `foundations-4.m4a`: Day 4, Collecting evidence

Collecting evidence.

A harsh self-image survives by ignoring evidence that contradicts it. Researchers call this a confirmation bias: we notice what fits what we already believe. One practical antidote is deliberately recording the opposite evidence: things you did well, kind things people said, strengths you used. That's what your Worth Vault is for.

*[pause]* Take a moment to reflect.

*[slowly]* List five pieces of evidence that you are capable, kind or valued. Add your favourite to the Worth Vault.

<sub>77 words · about 33 seconds</sub>

### `foundations-5.m4a`: Day 5, A kinder default

A kinder default.

Self-compassion researcher Kristin Neff describes three parts: kindness toward yourself instead of harsh judgement, remembering that struggle is part of being human, and noticing pain without exaggerating it. Self-compassion is not letting yourself off the hook. It is the stable ground that makes it possible to try again.

*[pause]* Take a moment to reflect.

*[slowly]* Write a short letter to yourself from the point of view of someone who loves you unconditionally.

<sub>73 words · about 31 seconds</sub>

## Quiet the Inner Critic  
*Seven days of practical CBT tools for a harsh inner voice.*

### `critic-1.m4a`: Day 1, Thoughts are not facts

Thoughts are not facts.

Cognitive behavioural therapy starts from a simple idea: how we feel follows from how we interpret events. 'I was ignored' becomes 'I'm unlikeable' in a split second, and the feeling follows the interpretation, not the event. Today, practise catching the gap between what happened and the story you told about it.

*[pause]* Take a moment to reflect.

*[slowly]* Describe one event this week. Then write the story your mind told about it. How are they different?

<sub>78 words · about 33 seconds</sub>

### `critic-2.m4a`: Day 2, Name the trap

Name the trap.

Critical thoughts reuse a handful of patterns: all-or-nothing thinking, mind reading, labelling, catastrophising, discounting the good. Naming the pattern creates distance. 'I'm a failure' becomes 'I'm labelling again,' and a label is easier to question than a fact.

*[pause]* Take a moment to reflect.

*[slowly]* Pick one recent harsh thought. Which thinking trap is it? Use the Reframe tool if you'd like a guide.

<sub>65 words · about 28 seconds</sub>

### `critic-3.m4a`: Day 3, Evidence on both sides

Evidence on both sides.

You don't need to argue yourself into positivity. The goal is accuracy. Imagine a fair-minded judge hearing the case against you. What evidence supports the critic's claim? What evidence contradicts it? Most critics win only because the defence never speaks.

*[pause]* Take a moment to reflect.

*[slowly]* Write the case for and against one belief you hold about yourself. What would the fair judge conclude?

<sub>67 words · about 29 seconds</sub>

### `critic-4.m4a`: Day 4, The friend test

The friend test.

Many of us speak to ourselves in ways we'd never speak to a friend. Next time the critic speaks, ask: would I say this to someone I love who was in my position? If not, what would I say instead? That second voice is just as available to you. It just needs practice.

*[pause]* Take a moment to reflect.

*[slowly]* Rewrite one of your critic's lines in the voice you'd use for a close friend.

<sub>76 words · about 33 seconds</sub>

### `critic-5.m4a`: Day 5, Turn down the volume

Turn down the volume.

Arguing with every thought can be exhausting. Another approach from acceptance-based therapies is called defusion: adding 'I'm having the thought that…' in front of it. 'I'm useless' becomes 'I'm having the thought that I'm useless.' The thought may stay, but it loosens its grip.

*[pause]* Take a moment to reflect.

*[slowly]* Try defusion with three thoughts today. Write them out with 'I'm having the thought that…' in front.

<sub>70 words · about 30 seconds</sub>

### `critic-6.m4a`: Day 6, What the critic wants

What the critic wants.

Behind the harshness, the critic usually wants something reasonable: for you to be safe, accepted, or to do well. When you understand its goal, you can meet that need more kindly, with preparation, support or rest, instead of with shame.

*[pause]* Take a moment to reflect.

*[slowly]* What is your inner critic trying to protect you from? How could you meet that need with kindness instead?

<sub>68 words · about 29 seconds</sub>

### `critic-7.m4a`: Day 7, Your new inner coach

Your new inner coach.

You can't delete the critic, but you can strengthen another voice: one that is honest, encouraging and on your side. A good coach points out what to improve and believes in you. Over time, the voice you practise becomes the voice you hear first.

*[pause]* Take a moment to reflect.

*[slowly]* Write three phrases your inner coach will say on hard days. Save your favourite as an affirmation.

<sub>70 words · about 30 seconds</sub>

## Boundaries Without Guilt  
*Five days to protect your time, energy and self-respect.*

### `boundaries-1.m4a`: Day 1, What a boundary is

What a boundary is.

A boundary is a decision about what you will do, not a rule for other people. 'If the meeting runs past six, I'll leave' is a boundary. 'You can't keep me late' is a demand. Boundaries are about your own actions, which is why you never need permission to set one.

*[pause]* Take a moment to reflect.

*[slowly]* Where in your life do you most often say yes when you mean no?

<sub>74 words · about 32 seconds</sub>

### `boundaries-2.m4a`: Day 2, Why it feels so hard

Why it feels so hard.

If you learned that being loved depended on being helpful or easy-going, saying no can feel dangerous. The guilt you feel is often a habit, not a sign you did something wrong. Expect it, name it, and let it pass without obeying it.

*[pause]* Take a moment to reflect.

*[slowly]* What do you fear will happen if you say no? How likely is that, really?

<sub>68 words · about 29 seconds</sub>

### `boundaries-3.m4a`: Day 3, Small and clear

Small and clear.

Start with low-stakes boundaries, like declining a small favour or leaving on time. Keep it short and warm: 'Thanks for thinking of me, but I can't this time.' Long explanations invite negotiation. A clear, kind no is a gift to both people.

*[pause]* Take a moment to reflect.

*[slowly]* Write one boundary you'll practise this week, in one sentence you could actually say out loud.

<sub>66 words · about 28 seconds</sub>

### `boundaries-4.m4a`: Day 4, When people push back

When people push back.

Some people will test a new boundary, especially if they benefited from the old pattern. You don't need to win the argument. Repeat yourself calmly. Their discomfort is not your emergency. Notice who respects your limits without a fuss: that's valuable information.

*[pause]* Take a moment to reflect.

*[slowly]* Think of someone who might push back. Write the calm sentence you'll repeat.

<sub>64 words · about 27 seconds</sub>

### `boundaries-5.m4a`: Day 5, Boundaries build worth

Boundaries build worth.

Every time you honour a boundary, you send yourself a message: my needs count. Repeated over months, that message becomes part of how you see yourself. Self-respect is built in small moments of keeping your word to yourself.

*[pause]* Take a moment to reflect.

*[slowly]* What did you learn about yourself this week by protecting your time or energy?

<sub>60 words · about 26 seconds</sub>

## Stop Comparing  
*Five days to step off the scoreboard and back into your own life.*

### `comparison-1.m4a`: Day 1, Why we compare

Why we compare.

Psychologists have long described social comparison as a basic human habit: we judge how we're doing by looking at others. Comparing upward to people who seem better off can motivate us, but it often leaves us feeling smaller, especially when we compare our private struggles to others' public highlights.

*[pause]* Take a moment to reflect.

*[slowly]* Who do you compare yourself to most? What exactly are you comparing?

<sub>69 words · about 30 seconds</sub>

### `comparison-2.m4a`: Day 2, Inside vs. outside

Inside vs. outside.

You see every doubt, mistake and messy morning of your own life. You see a curated slice of everyone else's. That isn't a fair comparison; it's a different kind of information entirely. Remind yourself: I'm comparing my inside to their outside.

*[pause]* Take a moment to reflect.

*[slowly]* Pick one comparison from this week. What might be happening in that person's life that you can't see?

<sub>67 words · about 29 seconds</sub>

### `comparison-3.m4a`: Day 3, Curate your inputs

Curate your inputs.

Notice which accounts, conversations or places reliably leave you feeling worse. You don't owe anyone your attention. Muting, unfollowing or limiting time isn't petty; it's choosing what you feed your mind.

*[pause]* Take a moment to reflect.

*[slowly]* List three inputs that drain you and one small change you'll make to each.

<sub>53 words · about 23 seconds</sub>

### `comparison-4.m4a`: Day 4, Compare with your past self

Compare with your past self.

The only comparison that tells you something useful is with who you were before. Look back a year. What have you learned, survived, built or let go of? Growth is often invisible from the inside until you measure it this way.

*[pause]* Take a moment to reflect.

*[slowly]* Write five ways you're different, or stronger, than you were a year ago.

<sub>64 words · about 27 seconds</sub>

### `comparison-5.m4a`: Day 5, Admire, then return

Admire, then return.

Envy can be a signpost to something you want. Instead of 'they have it and I don't', try 'that shows me what I value'. Then return to your own path with one small action toward it. Admiration plus action is fuel; admiration plus self-criticism is poison.

*[pause]* Take a moment to reflect.

*[slowly]* What does your envy point to that you want? What's one small step toward it this week?

<sub>71 words · about 30 seconds</sub>

## Confidence in Action  
*Five days of small, brave steps that build real self-trust.*

### `confidence-1.m4a`: Day 1, Action comes first

Action comes first.

We often wait to feel confident before acting. It usually works the other way round: confidence is what you feel after you've done something a few times. Each small action is evidence for a new belief about yourself.

*[pause]* Take a moment to reflect.

*[slowly]* What's something you'd do if you felt more confident? What's the smallest possible version of it?

<sub>62 words · about 27 seconds</sub>

### `confidence-2.m4a`: Day 2, Your courage ladder

Your courage ladder.

Therapists use step-by-step exposure to help people face fears gradually. Make a ladder: list situations from mildly uncomfortable to very hard. Start at the bottom rung and stay there until it feels manageable. Then climb one rung.

*[pause]* Take a moment to reflect.

*[slowly]* Build a five-rung courage ladder for one fear. What's the first rung?

<sub>57 words · about 24 seconds</sub>

### `confidence-3.m4a`: Day 3, Test a prediction

Test a prediction.

Anxious predictions feel certain but are rarely checked. Try a behavioural experiment: write what you think will happen, do the thing, then record what actually happened. Most of the time, reality is kinder than the forecast.

*[pause]* Take a moment to reflect.

*[slowly]* Write one prediction, test it today, and record what really happened.

<sub>55 words · about 24 seconds</sub>

### `confidence-4.m4a`: Day 4, Keep promises to yourself

Keep promises to yourself.

Self-trust grows when your actions match your intentions. Big resolutions often fail and quietly teach you that your word to yourself doesn't count. Tiny commitments you actually keep do the opposite. Make it small enough to do on your worst day.

*[pause]* Take a moment to reflect.

*[slowly]* Choose one tiny daily promise for the next week. Write it as 'Every day, I will…'

<sub>66 words · about 28 seconds</sub>

### `confidence-5.m4a`: Day 5, Own your wins

Own your wins.

People with low self-esteem often explain away success as luck, and own every failure. Practise the reverse: when something goes well, name what you did to make it happen. Then let the compliment land instead of deflecting it.

*[pause]* Take a moment to reflect.

*[slowly]* Write about a recent success and the specific things you did that made it happen.

<sub>61 words · about 26 seconds</sub>

## Beyond Perfectionism  
*Six days to trade impossible standards for good-enough and growth.*

### `perfectionism-1.m4a`: Day 1, High standards vs. perfectionism

High standards vs. perfectionism.

High standards help you grow. Perfectionism is different: it ties your worth to flawless results, so every mistake feels like a verdict on you. Researchers often distinguish striving for excellence, which tends to be healthy, from fearing any imperfection, which tends to fuel anxiety and procrastination.

*[pause]* Take a moment to reflect.

*[slowly]* Where in your life do your standards help you? Where do they hurt you?

<sub>69 words · about 30 seconds</sub>

### `perfectionism-2.m4a`: Day 2, The cost of flawless

The cost of flawless.

Perfectionism has hidden costs: projects never started, sleep lost to re-checking, praise you can't enjoy because you're already looking for the flaw. Naming these costs isn't about lowering your bar. It's about seeing what the bar is taking from you.

*[pause]* Take a moment to reflect.

*[slowly]* List three things perfectionism has cost you this year.

<sub>58 words · about 25 seconds</sub>

### `perfectionism-3.m4a`: Day 3, Define good enough

Define good enough.

Before you start a task, decide what 'done' looks like and how much time it deserves. This simple step stops endless polishing. Good enough isn't careless; it's matching effort to what actually matters.

*[pause]* Take a moment to reflect.

*[slowly]* Pick one task this week. Write what 'good enough' means for it, and a time limit.

<sub>57 words · about 24 seconds</sub>

### `perfectionism-4.m4a`: Day 4, A deliberate imperfection

A deliberate imperfection.

Behavioural experiments are a core CBT tool. Try one: send an email without re-reading it three times, or share work that's 90% done. Predict what will happen, then notice what really does. Most of the time, nobody notices, and you get your time back.

*[pause]* Take a moment to reflect.

*[slowly]* What small imperfection will you allow this week? What do you predict will happen?

<sub>66 words · about 28 seconds</sub>

### `perfectionism-5.m4a`: Day 5, Mistakes as data

Mistakes as data.

A mistake tells you about a process, not about your worth. When something goes wrong, ask three questions: what happened, what did I learn, what will I try next time? Then stop. Rumination isn't reflection; it's punishment.

*[pause]* Take a moment to reflect.

*[slowly]* Take a recent mistake through the three questions. How does it feel afterwards?

<sub>58 words · about 25 seconds</sub>

### `perfectionism-6.m4a`: Day 6, Enough, as you are

Enough, as you are.

Underneath perfectionism is often a quiet belief: 'If I'm not perfect, I'm not acceptable.' The work is to separate what you do from who you are. You can keep improving your work while accepting yourself fully today.

*[pause]* Take a moment to reflect.

*[slowly]* Finish this sentence ten different ways: 'Even when I make mistakes, I am…'

<sub>59 words · about 25 seconds</sub>

## Imposter Feelings  
*Five days for when you feel like a fraud who's about to be found out.*

### `imposter-1.m4a`: Day 1, You're in good company

You're in good company.

The 'imposter phenomenon' was first described by psychologists Pauline Clance and Suzanne Imes in 1978: capable people who believe their success is luck and fear being exposed. It's common, especially when you're new, different from those around you, or growing fast. Feeling like an imposter is not evidence that you are one.

*[pause]* Take a moment to reflect.

*[slowly]* When do imposter feelings show up most for you? What situations trigger them?

<sub>74 words · about 32 seconds</sub>

### `imposter-2.m4a`: Day 2, Luck, or you?

Luck, or you?.

Imposter feelings rewrite your history: successes become luck, timing or other people's kindness. Try listing a few achievements and, next to each, the skills, effort and choices that made them happen. Luck may have opened a door, but you walked through it.

*[pause]* Take a moment to reflect.

*[slowly]* List three achievements and what you specifically did to make each happen.

<sub>62 words · about 27 seconds</sub>

### `imposter-3.m4a`: Day 3, Talk about it

Talk about it.

Imposter feelings thrive in secrecy. When people share them with a trusted colleague or friend, they often discover the other person feels the same. Saying it aloud makes it smaller.

*[pause]* Take a moment to reflect.

*[slowly]* Who could you talk to about this? What would you say?

<sub>49 words · about 21 seconds</sub>

### `imposter-4.m4a`: Day 4, Being new is allowed

Being new is allowed.

Not knowing things is part of any new role. Experts aren't people who never feel lost; they're people who kept asking questions. Give yourself the learning curve you'd give anyone else.

*[pause]* Take a moment to reflect.

*[slowly]* What would you tell a new colleague who felt out of their depth?

<sub>53 words · about 23 seconds</sub>

### `imposter-5.m4a`: Day 5, Keep the evidence

Keep the evidence.

Your memory is biased toward doubts. So keep a record: positive feedback, problems you solved, moments people relied on you. Your Worth Vault is built for exactly this. Read it before big moments.

*[pause]* Take a moment to reflect.

*[slowly]* Add three pieces of professional evidence to your Worth Vault today.

<sub>52 words · about 22 seconds</sub>

## People-Pleasing Recovery  
*Six days to stop shrinking yourself to keep everyone else comfortable.*

### `pleasing-1.m4a`: Day 1, Kindness vs. pleasing

Kindness vs. pleasing.

Kindness comes from choice. People-pleasing comes from fear: of conflict, rejection or being seen as difficult. From the outside they can look the same. From the inside, one feels generous and the other feels like a trap.

*[pause]* Take a moment to reflect.

*[slowly]* Think of a recent yes. Was it kindness or fear? How could you tell?

<sub>59 words · about 25 seconds</sub>

### `pleasing-2.m4a`: Day 2, Where it started

Where it started.

Many people-pleasers learned early that keeping others happy kept them safe or loved. That made sense then. As an adult, you have more options. Understanding where the pattern came from helps you treat it with compassion instead of shame.

*[pause]* Take a moment to reflect.

*[slowly]* When did you first learn that other people's comfort came before yours?

<sub>59 words · about 25 seconds</sub>

### `pleasing-3.m4a`: Day 3, The pause

The pause.

People-pleasing is often automatic: the yes comes out before you've thought. Practise a pause: 'Let me check and get back to you.' This one sentence gives you time to decide what you actually want.

*[pause]* Take a moment to reflect.

*[slowly]* Write your own version of a pause sentence. Use it at least once this week.

<sub>56 words · about 24 seconds</sub>

### `pleasing-4.m4a`: Day 4, Small honest moments

Small honest moments.

Start with low-stakes honesty: say which restaurant you'd prefer, share a mild opinion, admit you're tired. Each small truth teaches you that relationships can survive you having preferences.

*[pause]* Take a moment to reflect.

*[slowly]* What's one small preference you'll voice this week?

<sub>44 words · about 19 seconds</sub>

### `pleasing-5.m4a`: Day 5, Tolerating disappointment

Tolerating disappointment.

When you stop over-giving, some people will be disappointed. That's uncomfortable, but it isn't dangerous. You can let someone feel disappointed without rushing to fix it. Their feelings are theirs to manage.

*[pause]* Take a moment to reflect.

*[slowly]* Imagine someone is disappointed by your no. What would you tell yourself in that moment?

<sub>54 words · about 23 seconds</sub>

### `pleasing-6.m4a`: Day 6, Relationships with room for you

Relationships with room for you.

The goal isn't to stop caring about others. It's to include yourself in the people you care about. Healthy relationships have room for both people's needs, and the people worth keeping will make that room.

*[pause]* Take a moment to reflect.

*[slowly]* Which relationship would improve if you were a little more honest in it?

<sub>58 words · about 25 seconds</sub>

## Body Kindness  
*Five days to make peace with the body you live in.*

### `body-1.m4a`: Day 1, Notice the commentary

Notice the commentary.

Many people carry a constant critique of their body without noticing it. Today, just listen. Notice when the commentary starts, what triggers it, and what it says. Awareness comes before change.

*[pause]* Take a moment to reflect.

*[slowly]* What did your inner voice say about your body today? When did it speak up?

<sub>54 words · about 23 seconds</sub>

### `body-2.m4a`: Day 2, From appearance to function

From appearance to function.

Research on body image suggests that shifting focus from how your body looks to what it does, like carrying you, healing, hugging and tasting, can soften harsh judgement. Your body is an instrument, not an ornament.

*[pause]* Take a moment to reflect.

*[slowly]* List ten things your body did for you today.

<sub>54 words · about 23 seconds</sub>

### `body-3.m4a`: Day 3, Curate what you see

Curate what you see.

Feeds full of edited, idealised bodies shape what looks 'normal' to us. Notice how you feel after scrolling. You're allowed to mute accounts that make you feel worse and follow ones that show real, varied bodies.

*[pause]* Take a moment to reflect.

*[slowly]* Which accounts or media leave you feeling worse about your body? What will you change?

<sub>60 words · about 26 seconds</sub>

### `body-4.m4a`: Day 4, Care, not punishment

Care, not punishment.

Moving and eating from self-respect feels very different from doing it as penance. Ask: what would care look like today? Sometimes it's a walk, sometimes it's rest, sometimes it's a proper meal.

*[pause]* Take a moment to reflect.

*[slowly]* What's one way you'll care for your body today that isn't about changing it?

<sub>54 words · about 23 seconds</sub>

### `body-5.m4a`: Day 5, Neutral is a fine goal

Neutral is a fine goal.

You don't have to love your body every day. Body neutrality, simply accepting it and getting on with life, is a realistic and freeing goal. Your worth was never about your body anyway.

*[pause]* Take a moment to reflect.

*[slowly]* What would you do more of if you spent less energy thinking about your appearance?

<sub>58 words · about 25 seconds</sub>

## Rising After Setbacks  
*Five days to recover from failure, rejection or a hard season.*

### `setbacks-1.m4a`: Day 1, Let it hurt

Let it hurt.

After a setback, many of us rush to be positive or to blame ourselves. Neither helps much. Start by letting it be what it is: disappointing, painful, unfair maybe. Naming the feeling accurately is the first step of recovery.

*[pause]* Take a moment to reflect.

*[slowly]* What happened, and how did it feel? Write without fixing or judging.

<sub>59 words · about 25 seconds</sub>

### `setbacks-2.m4a`: Day 2, Separate event from identity

Separate event from identity.

'I failed the exam' is an event. 'I'm a failure' is an identity. Setbacks tempt us to jump from one to the other. Keep them separate. You are the person who experienced the setback, not the setback itself.

*[pause]* Take a moment to reflect.

*[slowly]* Rewrite any identity statements from your setback as event statements.

<sub>57 words · about 24 seconds</sub>

### `setbacks-3.m4a`: Day 3, What's still true

What's still true.

A setback can make everything feel lost. Make a list of what's still true: your skills, the people who care about you, things you've overcome before. This isn't denial; it's perspective.

*[pause]* Take a moment to reflect.

*[slowly]* List ten things that are still true about you and your life, despite this setback.

<sub>54 words · about 23 seconds</sub>

### `setbacks-4.m4a`: Day 4, One small step

One small step.

Recovery doesn't need a grand plan. It needs one small action that moves you forward: a message, a walk, an application, an apology. Momentum builds from tiny steps.

*[pause]* Take a moment to reflect.

*[slowly]* What's the smallest step forward you could take in the next 24 hours?

<sub>49 words · about 21 seconds</sub>

### `setbacks-5.m4a`: Day 5, The story you'll tell

The story you'll tell.

Looking back, many people describe setbacks as turning points. You don't have to find the silver lining today. But you can choose to be curious about what this chapter might teach you.

*[pause]* Take a moment to reflect.

*[slowly]* Imagine yourself a year from now. How might you describe this setback then?

<sub>54 words · about 23 seconds</sub>

## Rest Without Guilt  
*Five days to stop earning your rest and start trusting it.*

### `rest-1.m4a`: Day 1, Worth isn't productivity

Worth isn't productivity.

Many people only feel acceptable on days they get a lot done. Rest then feels like failure, so they never really rest. But your value as a person doesn't rise and fall with your to-do list. A day off is not a day of being worth less.

*[pause]* Take a moment to reflect.

*[slowly]* When do you feel guilty for resting? What does the guilt say?

<sub>67 words · about 29 seconds</sub>

### `rest-2.m4a`: Day 2, Rest is maintenance

Rest is maintenance.

Sleep, breaks and downtime aren't rewards for finishing everything. They're what make focus, patience and creativity possible. Treat rest like charging your phone: you don't wait until it's dead, and you don't feel guilty for plugging it in.

*[pause]* Take a moment to reflect.

*[slowly]* What signs tell you that you need rest before you're completely drained?

<sub>58 words · about 25 seconds</sub>

### `rest-3.m4a`: Day 3, Small pauses count

Small pauses count.

Rest doesn't need a holiday. Five minutes outside, a slow cup of tea or a short walk without your phone all count. Small, regular pauses are often easier to protect than one big break that never seems to come.

*[pause]* Take a moment to reflect.

*[slowly]* List five small pauses that genuinely restore you. Schedule two this week.

<sub>59 words · about 25 seconds</sub>

### `rest-4.m4a`: Day 4, Saying no to make room

Saying no to make room.

Rest needs space, and space often needs a no. Protecting an evening or a weekend morning is a boundary like any other. You're allowed to decline things simply because you need to recover.

*[pause]* Take a moment to reflect.

*[slowly]* What could you say no to this week to make room for rest?

<sub>56 words · about 24 seconds</sub>

### `rest-5.m4a`: Day 5, Rest as self-respect

Rest as self-respect.

Choosing rest is a way of saying: my wellbeing matters, even when no one else is watching. Every time you rest without apologising, you practise treating yourself as someone worth looking after.

*[pause]* Take a moment to reflect.

*[slowly]* How would your week look if you treated rest as non-negotiable?

<sub>51 words · about 22 seconds</sub>

## Worthy of Love  
*Five days on self-worth in friendships and relationships.*

### `love-1.m4a`: Day 1, The relationship you always have

The relationship you always have.

The way you treat yourself often sets the pattern for what you accept from others. If you believe you're hard to love, you may settle for less, or stay where you're not valued. Building self-worth is also building better relationships.

*[pause]* Take a moment to reflect.

*[slowly]* What do you believe you have to do or be to be loved?

<sub>63 words · about 27 seconds</sub>

### `love-2.m4a`: Day 2, You don't have to earn it

You don't have to earn it.

Healthy love isn't a reward for being useful, perfect or low-maintenance. The people who truly care about you want you, not just what you do for them. You're allowed to have needs and still be loved.

*[pause]* Take a moment to reflect.

*[slowly]* Where in your relationships do you over-give to feel secure?

<sub>57 words · about 24 seconds</sub>

### `love-3.m4a`: Day 3, Notice how you're treated

Notice how you're treated.

Pay attention to how you feel after time with different people. Energised and accepted? Or small and anxious? Those feelings are information about the relationship, not proof that something is wrong with you.

*[pause]* Take a moment to reflect.

*[slowly]* Who leaves you feeling more like yourself? Who leaves you feeling less?

<sub>54 words · about 23 seconds</sub>

### `love-4.m4a`: Day 4, Asking for what you need

Asking for what you need.

Many people with low self-esteem hint instead of asking, then feel hurt when no one notices. A clear, kind request respects both people: 'It would mean a lot if you checked in when you're running late.'

*[pause]* Take a moment to reflect.

*[slowly]* What's one need you could ask for clearly this week? Write the exact words.

<sub>60 words · about 26 seconds</sub>

### `love-5.m4a`: Day 5, Choosing yourself

Choosing yourself.

Sometimes self-respect means stepping back from people who repeatedly hurt you. That can be painful. It can also make room for relationships where you're valued as you are. You deserve that kind of love, from others and from yourself.

*[pause]* Take a moment to reflect.

*[slowly]* What kind of love do you want to give yourself from now on?

<sub>59 words · about 25 seconds</sub>
