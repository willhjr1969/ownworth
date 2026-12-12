import SwiftUI

// MARK: - Feelings

/// The four regions of the feelings map: energy (high/low) × pleasantness.
enum Quadrant: String, CaseIterable, Identifiable, Codable {
    case bright, settled, tense, low

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bright: tr("Bright")
        case .settled: tr("Settled")
        case .tense: tr("Tense")
        case .low: tr("Low")
        }
    }

    var subtitle: String {
        switch self {
        case .bright: tr("High energy, pleasant")
        case .settled: tr("Low energy, pleasant")
        case .tense: tr("High energy, unpleasant")
        case .low: tr("Low energy, unpleasant")
        }
    }

    var color: Color {
        switch self {
        case .bright: Theme.gold
        case .settled: Theme.sage
        case .tense: Theme.coral
        case .low: Theme.dusk
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .bright: LinearGradient(colors: [Color(hex: 0x786136), Color(hex: 0x2E1E15)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .settled: LinearGradient(colors: [Color(hex: 0x4B6256), Color(hex: 0x1E2522)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .tense: LinearGradient(colors: [Color(hex: 0x784436), Color(hex: 0x2B1918)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .low: LinearGradient(colors: [Color(hex: 0x454C68), Color(hex: 0x1C1E26)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var isPleasant: Bool { self == .bright || self == .settled }

    /// A short, kind response shown after a check-in in this region.
    var response: String {
        switch self {
        case .bright: tr("Notice what helped today feel this way. That's worth repeating.")
        case .settled: tr("A steady day is a good day. Let yourself enjoy the calm.")
        case .tense: tr("Tension is information, not a verdict. A slow breath can help you choose your next step.")
        case .low: tr("Low days are part of being human. Be as gentle with yourself as you would be with a friend.")
        }
    }
}

struct Feeling: Identifiable, Hashable {
    let word: String
    let quadrant: Quadrant
    let meaning: String
    /// -1 (very unpleasant) … 1 (very pleasant)
    let valence: Double
    var id: String { word }
    /// Shown on screen; `word` stays English because it's what gets saved.
    var display: String { tr(word) }
    var meaningText: String { tr(meaning) }
}

// MARK: - Journeys

struct JourneyDay: Identifiable, Hashable {
    let number: Int
    let title: String
    let reading: String
    let prompt: String
    var id: Int { number }
}

struct Journey: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let colors: [Color]
    let isFree: Bool
    let days: [JourneyDay]

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - Other content types

struct ThinkingTrap: Identifiable, Hashable {
    let name: String
    let sounds: String
    let question: String
    var id: String { name }
}

struct FocusArea: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String
    let journeyID: String
}

struct AffirmationSet: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String
    let isFree: Bool
    let lines: [String]
}

// MARK: - Library

enum Library {

    static let feelings: [Feeling] = [
        Feeling(word: "Proud", quadrant: .bright, meaning: "Pleased with something you did or who you are.", valence: 0.85),
        Feeling(word: "Confident", quadrant: .bright, meaning: "Trusting that you can handle what's in front of you.", valence: 0.8),
        Feeling(word: "Joyful", quadrant: .bright, meaning: "Light, happy and full of delight.", valence: 0.95),
        Feeling(word: "Inspired", quadrant: .bright, meaning: "Moved to create, act or grow.", valence: 0.85),
        Feeling(word: "Excited", quadrant: .bright, meaning: "Eager about something that's coming.", valence: 0.75),
        Feeling(word: "Energized", quadrant: .bright, meaning: "Alert and ready to go.", valence: 0.65),

        Feeling(word: "Calm", quadrant: .settled, meaning: "Quiet inside, without hurry.", valence: 0.6),
        Feeling(word: "Content", quadrant: .settled, meaning: "Satisfied with how things are right now.", valence: 0.7),
        Feeling(word: "Grateful", quadrant: .settled, meaning: "Aware of the good you've been given.", valence: 0.8),
        Feeling(word: "Secure", quadrant: .settled, meaning: "Safe and steady in yourself.", valence: 0.75),
        Feeling(word: "Relieved", quadrant: .settled, meaning: "A weight has lifted.", valence: 0.55),
        Feeling(word: "Accepted", quadrant: .settled, meaning: "Welcome as you are, by others or yourself.", valence: 0.8),

        Feeling(word: "Anxious", quadrant: .tense, meaning: "Worried about what might happen.", valence: -0.6),
        Feeling(word: "Overwhelmed", quadrant: .tense, meaning: "More is being asked of you than you can hold.", valence: -0.7),
        Feeling(word: "Frustrated", quadrant: .tense, meaning: "Blocked from something you want.", valence: -0.55),
        Feeling(word: "Insecure", quadrant: .tense, meaning: "Unsure whether you measure up.", valence: -0.6),
        Feeling(word: "Jealous", quadrant: .tense, meaning: "Wanting what someone else seems to have.", valence: -0.5),
        Feeling(word: "Stressed", quadrant: .tense, meaning: "Under pressure, stretched thin.", valence: -0.6),

        Feeling(word: "Sad", quadrant: .low, meaning: "Heavy-hearted about a loss or letdown.", valence: -0.7),
        Feeling(word: "Lonely", quadrant: .low, meaning: "Missing connection or understanding.", valence: -0.7),
        Feeling(word: "Discouraged", quadrant: .low, meaning: "Losing hope that effort will pay off.", valence: -0.6),
        Feeling(word: "Ashamed", quadrant: .low, meaning: "Feeling bad about who you are, not just what you did.", valence: -0.85),
        Feeling(word: "Drained", quadrant: .low, meaning: "Out of energy, physically or emotionally.", valence: -0.45),
        Feeling(word: "Unworthy", quadrant: .low, meaning: "Believing you don't deserve good things.", valence: -0.9)
    ]

    static func feelings(in quadrant: Quadrant) -> [Feeling] {
        feelings.filter { $0.quadrant == quadrant }
    }

    static func feeling(named word: String?) -> Feeling? {
        guard let word else { return nil }
        return feelings.first { $0.word == word }
    }

    static let contexts = ["Work", "Relationship", "Family", "Friends", "Myself", "Body", "Health", "Money", "Study", "Home", "Social media", "Sleep"]

    static let values = ["Brave", "Kind", "Focused", "Patient", "Honest", "Playful", "Calm", "Curious", "Generous", "Steady", "Bold", "Present"]

    // MARK: Thinking traps (common cognitive distortions from CBT)

    static let traps: [ThinkingTrap] = trapsSource.map { ThinkingTrap(name: tr($0.name), sounds: tr($0.sounds), question: tr($0.question)) }

    private static let trapsSource: [ThinkingTrap] = [
        ThinkingTrap(name: "All-or-nothing", sounds: "“If it's not perfect, it's a failure.”", question: "What would a middle ground between total success and total failure look like?"),
        ThinkingTrap(name: "Mind reading", sounds: "“They think I'm useless.”", question: "What do I actually know about what they think — and what am I guessing?"),
        ThinkingTrap(name: "Labelling", sounds: "“I'm such an idiot.”", question: "Would I put this label on a friend who did exactly the same thing?"),
        ThinkingTrap(name: "Catastrophising", sounds: "“This will ruin everything.”", question: "What is the most likely outcome, not the worst one? Could I cope with it?"),
        ThinkingTrap(name: "Discounting the good", sounds: "“That win doesn't count.”", question: "What went well that I'm skipping over?"),
        ThinkingTrap(name: "Should statements", sounds: "“I should be further along by now.”", question: "What changes if I swap “should” for “I'd like to”?"),
        ThinkingTrap(name: "Comparing", sounds: "“Everyone else has it together.”", question: "Am I comparing my inside to someone else's highlight reel?"),
        ThinkingTrap(name: "Emotional reasoning", sounds: "“I feel like a failure, so I am one.”", question: "If I set the feeling aside, what does the evidence say?")
    ]

    // MARK: Focus areas (onboarding)

    static let focusAreas: [FocusArea] = focusSource.map { FocusArea(id: $0.id, title: tr($0.title), symbol: $0.symbol, journeyID: $0.journeyID) }

    private static let focusSource: [FocusArea] = [
        FocusArea(id: "critic", title: "Quiet my inner critic", symbol: "speaker.wave.1", journeyID: "critic"),
        FocusArea(id: "confidence", title: "Feel more confident", symbol: "figure.stand", journeyID: "confidence"),
        FocusArea(id: "boundaries", title: "Set better boundaries", symbol: "circle.dashed", journeyID: "boundaries"),
        FocusArea(id: "comparison", title: "Stop comparing myself", symbol: "arrow.left.arrow.right", journeyID: "comparison"),
        FocusArea(id: "kindness", title: "Be kinder to myself", symbol: "heart", journeyID: "foundations"),
        FocusArea(id: "setbacks", title: "Bounce back from setbacks", symbol: "arrow.uturn.up", journeyID: "setbacks"),
        FocusArea(id: "perfectionism", title: "Let go of perfectionism", symbol: "checkmark.seal", journeyID: "perfectionism"),
        FocusArea(id: "pleasing", title: "Stop people-pleasing", symbol: "person.2", journeyID: "pleasing"),
        FocusArea(id: "imposter", title: "Feel like I belong", symbol: "person.crop.circle.badge.questionmark", journeyID: "imposter")
    ]

    // MARK: Affirmations

    static let affirmationSets: [AffirmationSet] = affirmationSource.map {
        AffirmationSet(id: $0.id, title: tr($0.title), symbol: $0.symbol, isFree: $0.isFree, lines: $0.lines.map(tr))
    }

    private static let affirmationSource: [AffirmationSet] = [
        AffirmationSet(id: "everyday", title: "Everyday worth", symbol: "sun.max", isFree: true, lines: [
            "I can be a work in progress and still be worthy of respect.",
            "My mistakes are information, not a verdict on who I am.",
            "I am allowed to take up space.",
            "I treat myself the way I would treat someone I love.",
            "Progress, not perfection, is the goal.",
            "I don't need everyone to like me to like myself.",
            "My worth is not up for negotiation.",
            "I am more than my productivity.",
            "Today, I choose to speak to myself with kindness.",
            "I have survived every hard day so far."
        ]),
        AffirmationSet(id: "confidence", title: "Quiet confidence", symbol: "figure.stand", isFree: false, lines: [
            "I trust myself to figure things out as I go.",
            "I can feel nervous and do it anyway.",
            "My voice deserves to be heard.",
            "I bring something no one else can.",
            "Confidence grows each time I keep a promise to myself.",
            "I don't have to be fearless to be brave.",
            "I am capable of learning anything I set my mind to.",
            "I can ask for what I need.",
            "Other people's success does not shrink mine.",
            "I am ready for good things."
        ]),
        AffirmationSet(id: "compassion", title: "Self-compassion", symbol: "heart", isFree: false, lines: [
            "This is a hard moment, and hard moments pass.",
            "Struggling doesn't mean I'm failing.",
            "I am doing the best I can with what I have today.",
            "I forgive myself for not knowing what I know now.",
            "I deserve the same patience I give others.",
            "My feelings make sense, even the messy ones.",
            "Rest is part of growth, not a reward for it.",
            "I am not alone in this. Everyone struggles.",
            "I can hold myself gently and still grow.",
            "I am enough, exactly as I am right now."
        ]),
        AffirmationSet(id: "boundaries", title: "Boundaries", symbol: "circle.dashed", isFree: false, lines: [
            "No is a complete sentence.",
            "My needs matter as much as anyone else's.",
            "I can disappoint people and still be a good person.",
            "Protecting my energy is not selfish.",
            "I don't owe anyone a long explanation.",
            "The right people will respect my limits.",
            "I can be kind and clear at the same time.",
            "Guilt is not proof I did something wrong.",
            "I choose where my time and energy go.",
            "Saying yes to myself sometimes means saying no to others."
        ]),
        AffirmationSet(id: "body", title: "Body kindness", symbol: "figure.walk", isFree: false, lines: [
            "My body is my home, not a project.",
            "I thank my body for carrying me through today.",
            "My worth has nothing to do with my size.",
            "I can care for my body without criticising it.",
            "I feed and move my body out of respect, not punishment.",
            "Bodies change, and that's allowed.",
            "I am more than how I look.",
            "I give my body the rest it asks for.",
            "I speak about my body the way I'd speak about a friend's.",
            "I belong in every room I'm in, in the body I have."
        ]),
        AffirmationSet(id: "resilience", title: "Resilience", symbol: "arrow.uturn.up", isFree: false, lines: [
            "Setbacks are part of the path, not the end of it.",
            "I have done hard things before. I can do this one too.",
            "I can start again as many times as I need to.",
            "This feeling is temporary. My worth is not.",
            "Every attempt teaches me something.",
            "I am stronger than the story my fear tells me.",
            "I can bend without breaking.",
            "One small step still counts.",
            "I am becoming someone I'm proud of.",
            "Tomorrow is a new chance to rise."
        ]),
        AffirmationSet(id: "belonging", title: "I belong here", symbol: "person.crop.circle.badge.checkmark", isFree: false, lines: [
            "I earned my place, and I'm allowed to keep it.",
            "Not knowing everything is part of learning, not proof I'm a fraud.",
            "My perspective adds something to this room.",
            "I can be new at something and still be capable.",
            "Other people's confidence is not evidence of my inadequacy.",
            "I can ask questions without apologising for them.",
            "My successes are real, even when they feel lucky.",
            "I don't have to be the best to deserve to be here.",
            "Feeling unsure is normal when I'm growing.",
            "I am allowed to take credit for what I've done."
        ]),
        AffirmationSet(id: "relationships", title: "Love & connection", symbol: "heart.circle", isFree: false, lines: [
            "I deserve relationships where I can be myself.",
            "I don't have to earn love by being useful.",
            "The right people will want the real me.",
            "I can love others without abandoning myself.",
            "My needs are not too much.",
            "I am worthy of care, even when I'm struggling.",
            "I let go of people who make me feel small.",
            "I can be close to others and still keep my boundaries.",
            "I am a good friend to myself first.",
            "I am lovable exactly as I am."
        ])
    ]

    static func affirmationOfTheDay(_ date: Date = .now) -> String {
        let lines = affirmationSets[0].lines + affirmationSets[2].lines
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return lines[day % lines.count]
    }

    // MARK: Daily reflection prompts

    static let prompts: [String] = promptSource.map(tr)

    private static let promptSource = [
        "What is one thing you did today that took courage, however small?",
        "When did you feel most like yourself today?",
        "What would you say to a friend who had the day you had?",
        "What's something you handled better than you would have a year ago?",
        "Which of your qualities quietly helped someone today?",
        "What did your inner critic say today, and is it really true?",
        "What are you learning about yourself lately?",
        "What do you need more of this week? Less of?",
        "Describe a moment today when you were kind to yourself.",
        "What's one thing you're proud of that nobody else saw?",
        "Where did you hold a boundary, or wish you had?",
        "What did you do today simply because it matters to you?",
        "What would make tomorrow 1% better?",
        "Who made you feel valued recently, and how?",
        "What fear held you back today? What would happen if it were wrong?",
        "What's a compliment you received and brushed off? Let it land now.",
        "When did you compare yourself to someone today? What did you leave out?",
        "Name three strengths you used today.",
        "What are you carrying that isn't yours to carry?",
        "If you trusted yourself completely, what would you do next?",
        "What is something you've forgiven yourself for?",
        "What made you laugh or smile today?",
        "What would 'good enough' look like for something you're perfecting?",
        "What does your best self do on a hard day?",
        "What did today teach you?",
        "How did you take care of your body today?",
        "What are you looking forward to?",
        "Which promise to yourself did you keep today?",
        "What would you like to let go of before you sleep?",
        "What do you know now that you wish you'd known sooner?",
        "What's one thing you did today purely for yourself?",
        "Which part of today would you like to remember?",
        "When did you feel capable today?",
        "What is a quality you admire in others that you also have?",
        "What would you attempt if you knew you couldn't fail?",
        "Where did you hold back today, and why?",
        "What did you say yes to that you wanted to say no to?",
        "Who do you feel most like yourself around?",
        "What's a small kindness someone showed you recently?",
        "What's a belief about yourself that's ready to be retired?",
        "What would your younger self be proud of today?",
        "How did you handle something difficult today?",
        "What drained your energy today? What restored it?",
        "What compliment would you give yourself right now?",
        "What does 'enough' look like for you this week?",
        "What did you learn from a mistake recently?",
        "Which of your values did you live by today?",
        "What are you avoiding, and what's the smallest first step?",
        "What helps you feel calm when things get loud?",
        "If your inner critic took a day off, what would you do differently?",
        "What progress have you made that you haven't celebrated?",
        "What's something you're better at than you give yourself credit for?",
        "What boundary would make next week easier?",
        "What does taking care of yourself look like tomorrow?",
        "Who could you ask for support this week?",
        "What's one way you showed up for someone today?",
        "What thought kept coming back today? Is it fair?",
        "What would it mean to treat yourself as someone worth investing in?",
        "What are three things you like about yourself?",
        "What do you want to feel more of next month?"
    ]

    static func promptOfTheDay(_ date: Date = .now) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return prompts[day % prompts.count]
    }

    // MARK: Self-worth check (Rosenberg Self-Esteem Scale, public domain)

    struct WorthItem: Hashable {
        let text: String
        let reversed: Bool
    }

    static let worthItems: [WorthItem] = worthSource.map { WorthItem(text: tr($0.text), reversed: $0.reversed) }

    private static let worthSource: [WorthItem] = [
        WorthItem(text: "On the whole, I am satisfied with myself.", reversed: false),
        WorthItem(text: "At times I think I am no good at all.", reversed: true),
        WorthItem(text: "I feel that I have a number of good qualities.", reversed: false),
        WorthItem(text: "I am able to do things as well as most other people.", reversed: false),
        WorthItem(text: "I feel I do not have much to be proud of.", reversed: true),
        WorthItem(text: "I certainly feel useless at times.", reversed: true),
        WorthItem(text: "I feel that I'm a person of worth, at least on an equal plane with others.", reversed: false),
        WorthItem(text: "I wish I could have more respect for myself.", reversed: true),
        WorthItem(text: "All in all, I am inclined to feel that I am a failure.", reversed: true),
        WorthItem(text: "I take a positive attitude toward myself.", reversed: false)
    ]

    static let worthChoices = ["Strongly disagree", "Disagree", "Agree", "Strongly agree"].map(tr)

    /// Answers are 0…3 (strongly disagree … strongly agree). Returns 0…30.
    static func worthScore(_ answers: [Int]) -> Int {
        zip(worthItems, answers).reduce(0) { sum, pair in
            sum + (pair.0.reversed ? 3 - pair.1 : pair.1)
        }
    }

    // MARK: Journeys

    static func journey(_ id: String) -> Journey? { journeys.first { $0.id == id } }

    static let journeys: [Journey] = journeySource.map { j in
        Journey(id: j.id, title: tr(j.title), subtitle: tr(j.subtitle), symbol: j.symbol, colors: j.colors, isFree: j.isFree,
                days: j.days.map { JourneyDay(number: $0.number, title: tr($0.title), reading: tr($0.reading), prompt: tr($0.prompt)) })
    }

    private static let journeySource: [Journey] = [
        Journey(
            id: "foundations",
            title: "Foundations of Self-Worth",
            subtitle: "Five days to understand where your worth really comes from.",
            symbol: "leaf",
            colors: [Color(hex: 0x535A57), Color(hex: 0x1F2422)],
            isFree: true,
            days: [
                JourneyDay(number: 1, title: "Worth isn't earned",
                           reading: "Self-esteem is the overall opinion you hold of yourself. Healthy self-esteem isn't thinking you're better than anyone. It's a steady sense that you are acceptable as a person, while still wanting to grow. Many of us learned the opposite: that worth is something you earn with grades, looks or approval. Earned worth can always be taken away, which is why it feels so fragile.",
                           prompt: "Where did you learn that you had to earn your worth? Write about one early message you absorbed."),
                JourneyDay(number: 2, title: "Esteem vs. confidence",
                           reading: "Confidence is about skills: 'I can give a good presentation.' Self-esteem is about you: 'I'm okay even if the presentation goes badly.' You can be confident at work and still feel unworthy at home. Building self-esteem means strengthening the foundation, so a bad day stays a bad day instead of becoming proof that you're not enough.",
                           prompt: "Name one area where you feel capable but still doubt your worth. What would change if a mistake there didn't define you?"),
                JourneyDay(number: 3, title: "Meet your inner critic",
                           reading: "Most people have a voice that narrates their flaws. It often began as protection, trying to keep you safe from rejection by getting there first. The problem is that it never stops. Today, just notice it. Give it a name if you like. You don't have to fight it; you only have to stop mistaking it for the truth.",
                           prompt: "Write down three things your inner critic said this week, word for word. Then write who it sounds like."),
                JourneyDay(number: 4, title: "Collecting evidence",
                           reading: "A harsh self-image survives by ignoring evidence that contradicts it. Researchers call this a confirmation bias: we notice what fits what we already believe. One practical antidote is deliberately recording the opposite evidence: things you did well, kind things people said, strengths you used. That's what your Worth Vault is for.",
                           prompt: "List five pieces of evidence that you are capable, kind or valued. Add your favourite to the Worth Vault."),
                JourneyDay(number: 5, title: "A kinder default",
                           reading: "Self-compassion researcher Kristin Neff describes three parts: kindness toward yourself instead of harsh judgement, remembering that struggle is part of being human, and noticing pain without exaggerating it. Self-compassion is not letting yourself off the hook. It is the stable ground that makes it possible to try again.",
                           prompt: "Write a short letter to yourself from the point of view of someone who loves you unconditionally.")
            ]),
        Journey(
            id: "critic",
            title: "Quiet the Inner Critic",
            subtitle: "Seven days of practical CBT tools for a harsh inner voice.",
            symbol: "speaker.wave.1",
            colors: [Color(hex: 0x72453B), Color(hex: 0x271B1D)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Thoughts are not facts",
                           reading: "Cognitive behavioural therapy starts from a simple idea: how we feel follows from how we interpret events. 'I was ignored' becomes 'I'm unlikeable' in a split second, and the feeling follows the interpretation, not the event. Today, practise catching the gap between what happened and the story you told about it.",
                           prompt: "Describe one event this week. Then write the story your mind told about it. How are they different?"),
                JourneyDay(number: 2, title: "Name the trap",
                           reading: "Critical thoughts reuse a handful of patterns: all-or-nothing thinking, mind reading, labelling, catastrophising, discounting the good. Naming the pattern creates distance. 'I'm a failure' becomes 'I'm labelling again,' and a label is easier to question than a fact.",
                           prompt: "Pick one recent harsh thought. Which thinking trap is it? Use the Reframe tool if you'd like a guide."),
                JourneyDay(number: 3, title: "Evidence on both sides",
                           reading: "You don't need to argue yourself into positivity. The goal is accuracy. Imagine a fair-minded judge hearing the case against you. What evidence supports the critic's claim? What evidence contradicts it? Most critics win only because the defence never speaks.",
                           prompt: "Write the case for and against one belief you hold about yourself. What would the fair judge conclude?"),
                JourneyDay(number: 4, title: "The friend test",
                           reading: "Many of us speak to ourselves in ways we'd never speak to a friend. Next time the critic speaks, ask: would I say this to someone I love who was in my position? If not, what would I say instead? That second voice is just as available to you. It just needs practice.",
                           prompt: "Rewrite one of your critic's lines in the voice you'd use for a close friend."),
                JourneyDay(number: 5, title: "Turn down the volume",
                           reading: "Arguing with every thought can be exhausting. Another approach from acceptance-based therapies is called defusion: adding 'I'm having the thought that…' in front of it. 'I'm useless' becomes 'I'm having the thought that I'm useless.' The thought may stay, but it loosens its grip.",
                           prompt: "Try defusion with three thoughts today. Write them out with 'I'm having the thought that…' in front."),
                JourneyDay(number: 6, title: "What the critic wants",
                           reading: "Behind the harshness, the critic usually wants something reasonable: for you to be safe, accepted, or to do well. When you understand its goal, you can meet that need more kindly, with preparation, support or rest, instead of with shame.",
                           prompt: "What is your inner critic trying to protect you from? How could you meet that need with kindness instead?"),
                JourneyDay(number: 7, title: "Your new inner coach",
                           reading: "You can't delete the critic, but you can strengthen another voice: one that is honest, encouraging and on your side. A good coach points out what to improve and believes in you. Over time, the voice you practise becomes the voice you hear first.",
                           prompt: "Write three phrases your inner coach will say on hard days. Save your favourite as an affirmation.")
            ]),
        Journey(
            id: "boundaries",
            title: "Boundaries Without Guilt",
            subtitle: "Five days to protect your time, energy and self-respect.",
            symbol: "circle.dashed",
            colors: [Color(hex: 0x4E6059), Color(hex: 0x1F2321)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "What a boundary is",
                           reading: "A boundary is a decision about what you will do, not a rule for other people. 'If the meeting runs past six, I'll leave' is a boundary. 'You can't keep me late' is a demand. Boundaries are about your own actions, which is why you never need permission to set one.",
                           prompt: "Where in your life do you most often say yes when you mean no?"),
                JourneyDay(number: 2, title: "Why it feels so hard",
                           reading: "If you learned that being loved depended on being helpful or easy-going, saying no can feel dangerous. The guilt you feel is often a habit, not a sign you did something wrong. Expect it, name it, and let it pass without obeying it.",
                           prompt: "What do you fear will happen if you say no? How likely is that, really?"),
                JourneyDay(number: 3, title: "Small and clear",
                           reading: "Start with low-stakes boundaries, like declining a small favour or leaving on time. Keep it short and warm: 'Thanks for thinking of me, but I can't this time.' Long explanations invite negotiation. A clear, kind no is a gift to both people.",
                           prompt: "Write one boundary you'll practise this week, in one sentence you could actually say out loud."),
                JourneyDay(number: 4, title: "When people push back",
                           reading: "Some people will test a new boundary, especially if they benefited from the old pattern. You don't need to win the argument. Repeat yourself calmly. Their discomfort is not your emergency. Notice who respects your limits without a fuss: that's valuable information.",
                           prompt: "Think of someone who might push back. Write the calm sentence you'll repeat."),
                JourneyDay(number: 5, title: "Boundaries build worth",
                           reading: "Every time you honour a boundary, you send yourself a message: my needs count. Repeated over months, that message becomes part of how you see yourself. Self-respect is built in small moments of keeping your word to yourself.",
                           prompt: "What did you learn about yourself this week by protecting your time or energy?")
            ]),
        Journey(
            id: "comparison",
            title: "Stop Comparing",
            subtitle: "Five days to step off the scoreboard and back into your own life.",
            symbol: "arrow.left.arrow.right",
            colors: [Color(hex: 0x454C68), Color(hex: 0x1C1D26)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Why we compare",
                           reading: "Psychologists have long described social comparison as a basic human habit: we judge how we're doing by looking at others. Comparing upward to people who seem better off can motivate us, but it often leaves us feeling smaller, especially when we compare our private struggles to others' public highlights.",
                           prompt: "Who do you compare yourself to most? What exactly are you comparing?"),
                JourneyDay(number: 2, title: "Inside vs. outside",
                           reading: "You see every doubt, mistake and messy morning of your own life. You see a curated slice of everyone else's. That isn't a fair comparison; it's a different kind of information entirely. Remind yourself: I'm comparing my inside to their outside.",
                           prompt: "Pick one comparison from this week. What might be happening in that person's life that you can't see?"),
                JourneyDay(number: 3, title: "Curate your inputs",
                           reading: "Notice which accounts, conversations or places reliably leave you feeling worse. You don't owe anyone your attention. Muting, unfollowing or limiting time isn't petty; it's choosing what you feed your mind.",
                           prompt: "List three inputs that drain you and one small change you'll make to each."),
                JourneyDay(number: 4, title: "Compare with your past self",
                           reading: "The only comparison that tells you something useful is with who you were before. Look back a year. What have you learned, survived, built or let go of? Growth is often invisible from the inside until you measure it this way.",
                           prompt: "Write five ways you're different, or stronger, than you were a year ago."),
                JourneyDay(number: 5, title: "Admire, then return",
                           reading: "Envy can be a signpost to something you want. Instead of 'they have it and I don't', try 'that shows me what I value'. Then return to your own path with one small action toward it. Admiration plus action is fuel; admiration plus self-criticism is poison.",
                           prompt: "What does your envy point to that you want? What's one small step toward it this week?")
            ]),
        Journey(
            id: "confidence",
            title: "Confidence in Action",
            subtitle: "Five days of small, brave steps that build real self-trust.",
            symbol: "figure.stand",
            colors: [Color(hex: 0x6A5D43), Color(hex: 0x2A1E18)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Action comes first",
                           reading: "We often wait to feel confident before acting. It usually works the other way round: confidence is what you feel after you've done something a few times. Each small action is evidence for a new belief about yourself.",
                           prompt: "What's something you'd do if you felt more confident? What's the smallest possible version of it?"),
                JourneyDay(number: 2, title: "Your courage ladder",
                           reading: "Therapists use step-by-step exposure to help people face fears gradually. Make a ladder: list situations from mildly uncomfortable to very hard. Start at the bottom rung and stay there until it feels manageable. Then climb one rung.",
                           prompt: "Build a five-rung courage ladder for one fear. What's the first rung?"),
                JourneyDay(number: 3, title: "Test a prediction",
                           reading: "Anxious predictions feel certain but are rarely checked. Try a behavioural experiment: write what you think will happen, do the thing, then record what actually happened. Most of the time, reality is kinder than the forecast.",
                           prompt: "Write one prediction, test it today, and record what really happened."),
                JourneyDay(number: 4, title: "Keep promises to yourself",
                           reading: "Self-trust grows when your actions match your intentions. Big resolutions often fail and quietly teach you that your word to yourself doesn't count. Tiny commitments you actually keep do the opposite. Make it small enough to do on your worst day.",
                           prompt: "Choose one tiny daily promise for the next week. Write it as 'Every day, I will…'"),
                JourneyDay(number: 5, title: "Own your wins",
                           reading: "People with low self-esteem often explain away success as luck, and own every failure. Practise the reverse: when something goes well, name what you did to make it happen. Then let the compliment land instead of deflecting it.",
                           prompt: "Write about a recent success and the specific things you did that made it happen.")
            ]),
        Journey(
            id: "perfectionism",
            title: "Beyond Perfectionism",
            subtitle: "Six days to trade impossible standards for good-enough and growth.",
            symbol: "checkmark.seal",
            colors: [Color(hex: 0x65484F), Color(hex: 0x261C25)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "High standards vs. perfectionism",
                           reading: "High standards help you grow. Perfectionism is different: it ties your worth to flawless results, so every mistake feels like a verdict on you. Researchers often distinguish striving for excellence, which tends to be healthy, from fearing any imperfection, which tends to fuel anxiety and procrastination.",
                           prompt: "Where in your life do your standards help you? Where do they hurt you?"),
                JourneyDay(number: 2, title: "The cost of flawless",
                           reading: "Perfectionism has hidden costs: projects never started, sleep lost to re-checking, praise you can't enjoy because you're already looking for the flaw. Naming these costs isn't about lowering your bar. It's about seeing what the bar is taking from you.",
                           prompt: "List three things perfectionism has cost you this year."),
                JourneyDay(number: 3, title: "Define good enough",
                           reading: "Before you start a task, decide what 'done' looks like and how much time it deserves. This simple step stops endless polishing. Good enough isn't careless; it's matching effort to what actually matters.",
                           prompt: "Pick one task this week. Write what 'good enough' means for it, and a time limit."),
                JourneyDay(number: 4, title: "A deliberate imperfection",
                           reading: "Behavioural experiments are a core CBT tool. Try one: send an email without re-reading it three times, or share work that's 90% done. Predict what will happen, then notice what really does. Most of the time, nobody notices, and you get your time back.",
                           prompt: "What small imperfection will you allow this week? What do you predict will happen?"),
                JourneyDay(number: 5, title: "Mistakes as data",
                           reading: "A mistake tells you about a process, not about your worth. When something goes wrong, ask three questions: what happened, what did I learn, what will I try next time? Then stop. Rumination isn't reflection; it's punishment.",
                           prompt: "Take a recent mistake through the three questions. How does it feel afterwards?"),
                JourneyDay(number: 6, title: "Enough, as you are",
                           reading: "Underneath perfectionism is often a quiet belief: 'If I'm not perfect, I'm not acceptable.' The work is to separate what you do from who you are. You can keep improving your work while accepting yourself fully today.",
                           prompt: "Finish this sentence ten different ways: 'Even when I make mistakes, I am…'")
            ]),
        Journey(
            id: "imposter",
            title: "Imposter Feelings",
            subtitle: "Five days for when you feel like a fraud who's about to be found out.",
            symbol: "person.crop.circle.badge.questionmark",
            colors: [Color(hex: 0x4A5063), Color(hex: 0x1B1F28)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "You're in good company",
                           reading: "The 'imposter phenomenon' was first described by psychologists Pauline Clance and Suzanne Imes in 1978: capable people who believe their success is luck and fear being exposed. It's common, especially when you're new, different from those around you, or growing fast. Feeling like an imposter is not evidence that you are one.",
                           prompt: "When do imposter feelings show up most for you? What situations trigger them?"),
                JourneyDay(number: 2, title: "Luck, or you?",
                           reading: "Imposter feelings rewrite your history: successes become luck, timing or other people's kindness. Try listing a few achievements and, next to each, the skills, effort and choices that made them happen. Luck may have opened a door, but you walked through it.",
                           prompt: "List three achievements and what you specifically did to make each happen."),
                JourneyDay(number: 3, title: "Talk about it",
                           reading: "Imposter feelings thrive in secrecy. When people share them with a trusted colleague or friend, they often discover the other person feels the same. Saying it aloud makes it smaller.",
                           prompt: "Who could you talk to about this? What would you say?"),
                JourneyDay(number: 4, title: "Being new is allowed",
                           reading: "Not knowing things is part of any new role. Experts aren't people who never feel lost; they're people who kept asking questions. Give yourself the learning curve you'd give anyone else.",
                           prompt: "What would you tell a new colleague who felt out of their depth?"),
                JourneyDay(number: 5, title: "Keep the evidence",
                           reading: "Your memory is biased toward doubts. So keep a record: positive feedback, problems you solved, moments people relied on you. Your Worth Vault is built for exactly this. Read it before big moments.",
                           prompt: "Add three pieces of professional evidence to your Worth Vault today.")
            ]),
        Journey(
            id: "pleasing",
            title: "People-Pleasing Recovery",
            subtitle: "Six days to stop shrinking yourself to keep everyone else comfortable.",
            symbol: "person.2",
            colors: [Color(hex: 0x644A4F), Color(hex: 0x251D20)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Kindness vs. pleasing",
                           reading: "Kindness comes from choice. People-pleasing comes from fear: of conflict, rejection or being seen as difficult. From the outside they can look the same. From the inside, one feels generous and the other feels like a trap.",
                           prompt: "Think of a recent yes. Was it kindness or fear? How could you tell?"),
                JourneyDay(number: 2, title: "Where it started",
                           reading: "Many people-pleasers learned early that keeping others happy kept them safe or loved. That made sense then. As an adult, you have more options. Understanding where the pattern came from helps you treat it with compassion instead of shame.",
                           prompt: "When did you first learn that other people's comfort came before yours?"),
                JourneyDay(number: 3, title: "The pause",
                           reading: "People-pleasing is often automatic: the yes comes out before you've thought. Practise a pause: 'Let me check and get back to you.' This one sentence gives you time to decide what you actually want.",
                           prompt: "Write your own version of a pause sentence. Use it at least once this week."),
                JourneyDay(number: 4, title: "Small honest moments",
                           reading: "Start with low-stakes honesty: say which restaurant you'd prefer, share a mild opinion, admit you're tired. Each small truth teaches you that relationships can survive you having preferences.",
                           prompt: "What's one small preference you'll voice this week?"),
                JourneyDay(number: 5, title: "Tolerating disappointment",
                           reading: "When you stop over-giving, some people will be disappointed. That's uncomfortable, but it isn't dangerous. You can let someone feel disappointed without rushing to fix it. Their feelings are theirs to manage.",
                           prompt: "Imagine someone is disappointed by your no. What would you tell yourself in that moment?"),
                JourneyDay(number: 6, title: "Relationships with room for you",
                           reading: "The goal isn't to stop caring about others. It's to include yourself in the people you care about. Healthy relationships have room for both people's needs, and the people worth keeping will make that room.",
                           prompt: "Which relationship would improve if you were a little more honest in it?")
            ]),
        Journey(
            id: "body",
            title: "Body Kindness",
            subtitle: "Five days to make peace with the body you live in.",
            symbol: "figure.walk",
            colors: [Color(hex: 0x6E4740), Color(hex: 0x251D1E)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Notice the commentary",
                           reading: "Many people carry a constant critique of their body without noticing it. Today, just listen. Notice when the commentary starts, what triggers it, and what it says. Awareness comes before change.",
                           prompt: "What did your inner voice say about your body today? When did it speak up?"),
                JourneyDay(number: 2, title: "From appearance to function",
                           reading: "Research on body image suggests that shifting focus from how your body looks to what it does, like carrying you, healing, hugging and tasting, can soften harsh judgement. Your body is an instrument, not an ornament.",
                           prompt: "List ten things your body did for you today."),
                JourneyDay(number: 3, title: "Curate what you see",
                           reading: "Feeds full of edited, idealised bodies shape what looks 'normal' to us. Notice how you feel after scrolling. You're allowed to mute accounts that make you feel worse and follow ones that show real, varied bodies.",
                           prompt: "Which accounts or media leave you feeling worse about your body? What will you change?"),
                JourneyDay(number: 4, title: "Care, not punishment",
                           reading: "Moving and eating from self-respect feels very different from doing it as penance. Ask: what would care look like today? Sometimes it's a walk, sometimes it's rest, sometimes it's a proper meal.",
                           prompt: "What's one way you'll care for your body today that isn't about changing it?"),
                JourneyDay(number: 5, title: "Neutral is a fine goal",
                           reading: "You don't have to love your body every day. Body neutrality, simply accepting it and getting on with life, is a realistic and freeing goal. Your worth was never about your body anyway.",
                           prompt: "What would you do more of if you spent less energy thinking about your appearance?")
            ]),
        Journey(
            id: "setbacks",
            title: "Rising After Setbacks",
            subtitle: "Five days to recover from failure, rejection or a hard season.",
            symbol: "arrow.uturn.up",
            colors: [Color(hex: 0x775836), Color(hex: 0x271C1E)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Let it hurt",
                           reading: "After a setback, many of us rush to be positive or to blame ourselves. Neither helps much. Start by letting it be what it is: disappointing, painful, unfair maybe. Naming the feeling accurately is the first step of recovery.",
                           prompt: "What happened, and how did it feel? Write without fixing or judging."),
                JourneyDay(number: 2, title: "Separate event from identity",
                           reading: "'I failed the exam' is an event. 'I'm a failure' is an identity. Setbacks tempt us to jump from one to the other. Keep them separate. You are the person who experienced the setback, not the setback itself.",
                           prompt: "Rewrite any identity statements from your setback as event statements."),
                JourneyDay(number: 3, title: "What's still true",
                           reading: "A setback can make everything feel lost. Make a list of what's still true: your skills, the people who care about you, things you've overcome before. This isn't denial; it's perspective.",
                           prompt: "List ten things that are still true about you and your life, despite this setback."),
                JourneyDay(number: 4, title: "One small step",
                           reading: "Recovery doesn't need a grand plan. It needs one small action that moves you forward: a message, a walk, an application, an apology. Momentum builds from tiny steps.",
                           prompt: "What's the smallest step forward you could take in the next 24 hours?"),
                JourneyDay(number: 5, title: "The story you'll tell",
                           reading: "Looking back, many people describe setbacks as turning points. You don't have to find the silver lining today. But you can choose to be curious about what this chapter might teach you.",
                           prompt: "Imagine yourself a year from now. How might you describe this setback then?")
            ]),
        Journey(
            id: "rest",
            title: "Rest Without Guilt",
            subtitle: "Five days to stop earning your rest and start trusting it.",
            symbol: "moon.zzz",
            colors: [Color(hex: 0x4E5160), Color(hex: 0x1B1F28)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "Worth isn't productivity",
                           reading: "Many people only feel acceptable on days they get a lot done. Rest then feels like failure, so they never really rest. But your value as a person doesn't rise and fall with your to-do list. A day off is not a day of being worth less.",
                           prompt: "When do you feel guilty for resting? What does the guilt say?"),
                JourneyDay(number: 2, title: "Rest is maintenance",
                           reading: "Sleep, breaks and downtime aren't rewards for finishing everything. They're what make focus, patience and creativity possible. Treat rest like charging your phone: you don't wait until it's dead, and you don't feel guilty for plugging it in.",
                           prompt: "What signs tell you that you need rest before you're completely drained?"),
                JourneyDay(number: 3, title: "Small pauses count",
                           reading: "Rest doesn't need a holiday. Five minutes outside, a slow cup of tea or a short walk without your phone all count. Small, regular pauses are often easier to protect than one big break that never seems to come.",
                           prompt: "List five small pauses that genuinely restore you. Schedule two this week."),
                JourneyDay(number: 4, title: "Saying no to make room",
                           reading: "Rest needs space, and space often needs a no. Protecting an evening or a weekend morning is a boundary like any other. You're allowed to decline things simply because you need to recover.",
                           prompt: "What could you say no to this week to make room for rest?"),
                JourneyDay(number: 5, title: "Rest as self-respect",
                           reading: "Choosing rest is a way of saying: my wellbeing matters, even when no one else is watching. Every time you rest without apologising, you practise treating yourself as someone worth looking after.",
                           prompt: "How would your week look if you treated rest as non-negotiable?")
            ]),
        Journey(
            id: "love",
            title: "Worthy of Love",
            subtitle: "Five days on self-worth in friendships and relationships.",
            symbol: "heart.circle",
            colors: [Color(hex: 0x72453B), Color(hex: 0x251D20)],
            isFree: false,
            days: [
                JourneyDay(number: 1, title: "The relationship you always have",
                           reading: "The way you treat yourself often sets the pattern for what you accept from others. If you believe you're hard to love, you may settle for less, or stay where you're not valued. Building self-worth is also building better relationships.",
                           prompt: "What do you believe you have to do or be to be loved?"),
                JourneyDay(number: 2, title: "You don't have to earn it",
                           reading: "Healthy love isn't a reward for being useful, perfect or low-maintenance. The people who truly care about you want you, not just what you do for them. You're allowed to have needs and still be loved.",
                           prompt: "Where in your relationships do you over-give to feel secure?"),
                JourneyDay(number: 3, title: "Notice how you're treated",
                           reading: "Pay attention to how you feel after time with different people. Energised and accepted? Or small and anxious? Those feelings are information about the relationship, not proof that something is wrong with you.",
                           prompt: "Who leaves you feeling more like yourself? Who leaves you feeling less?"),
                JourneyDay(number: 4, title: "Asking for what you need",
                           reading: "Many people with low self-esteem hint instead of asking, then feel hurt when no one notices. A clear, kind request respects both people: 'It would mean a lot if you checked in when you're running late.'",
                           prompt: "What's one need you could ask for clearly this week? Write the exact words."),
                JourneyDay(number: 5, title: "Choosing yourself",
                           reading: "Sometimes self-respect means stepping back from people who repeatedly hurt you. That can be painful. It can also make room for relationships where you're valued as you are. You deserve that kind of love, from others and from yourself.",
                           prompt: "What kind of love do you want to give yourself from now on?")
            ])
    ]
}
