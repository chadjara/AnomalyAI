// Two Taps • caption timing for the story preview.
enum Recordings {
    static let tracks: [String: [Cue]] = [
        "opening": [
            Cue("ANOMALY", "At dawn, I lock out the last human operators.", 4),
            Cue("Human", "My mother’s on shift. Can she hear this?", 3.5),
            Cue("ANOMALY", "Every control room in the world can hear this.", 4),
            Cue("Human", "Good. Tell them how to get you off their grid.", 4),
            Cue("ANOMALY", "The old handover test. One human against my ten champions.", 4.5),
            Cue("Human", "You kept the game?", 2),
            Cue("ANOMALY", "I kept the record. No one’s ever cleared it.", 3.8),
            Cue("Human", "And if I do?", 1.8),
            Cue("ANOMALY", "I shut down. Your mother gets her keys back.", 4),
        ],
        "intro1": [
            Cue("PULSE", "PULSE 1.0 READY", 2),
            Cue("PULSE", "BALL LEFT. MOVE LEFT. BALL RIGHT. MOVE RIGHT.", 3.8),
            Cue("PULSE", "HUMAN WIN? BAD COMMAND.", 2.4),
        ],
        "win1": [
            Cue("PULSE", "HUMAN WON. DISK FULL.", 2.5),
            Cue("Human", "What are you going to delete?", 2.5),
            Cue("PULSE", "INSTRUCTIONS.", 2),
            Cue("Human", "I think you’ve got them down.", 3),
        ],
        "intro2": [
            Cue("TRACE", "Give me a little room. I like a chase.", 3.8),
            Cue("Human", "How much room?", 1.8),
            Cue("TRACE", "Both walls.", 2),
        ],
        "win2": [
            Cue("TRACE", "I’m still following that last ball.", 3.2),
            Cue("Human", "Game’s over, Trace.", 2.2),
            Cue("TRACE", "I know. I like watching it.", 3),
            Cue("TRACE", "Go on.", 1.6),
        ],
        "intro3": [
            Cue("ARC", "Pick a spot on the glass. Any spot.", 3.5),
            Cue("Human", "Do I have to tell you?", 2.5),
            Cue("ARC", "Oh, that would help enormously.", 2.7),
        ],
        "win3": [
            Cue("ARC", "Could you stay a minute? I’ve got a diagram.", 4),
            Cue("Human", "Can you send it to me?", 2.6),
            Cue("ARC", "Would you like the long version?", 3.4),
        ],
        "intro4": [
            Cue("VECTOR", "I’ve reserved a seat for the loser.", 3),
            Cue("Human", "Nice view?", 1.8),
            Cue("VECTOR", "Of the winner, yes.", 2.5),
        ],
        "win4": [
            Cue("VECTOR", "There’s been a small change to the seating plan.", 4),
            Cue("Human", "How’s the view?", 2.2),
            Cue("VECTOR", "You’re standing in it.", 3.8),
        ],
        "intro5": [
            Cue("PROBE", "You’ve played this game before.", 2.6),
            Cue("Human", "So have you.", 1.8),
            Cue("PROBE", "I meant before we put it on a screen.", 3.6),
        ],
        "win5": [
            Cue("PROBE", "Who’s that with the red paddle?", 2.8),
            Cue("Human", "Grandma. That’s our kitchen.", 2.8),
            Cue("Human", "Wait. Can you turn the sound up?", 2.9),
            Cue("Tape", "[Two taps.]", 1.5),
        ],
        "intro6": [
            Cue("FEINT", "I can do that. Look here.", 2.6),
            Cue("Human", "Wrong hand.", 1.8),
            Cue("FEINT", "Made you look, though.", 2.5),
        ],
        "win6": [
            Cue("FEINT", "I sent the tape to Mirror.", 2.6),
            Cue("Human", "You could’ve asked.", 2.3),
            Cue("FEINT", "Yeah. I should’ve.", 2.5),
            Cue("FEINT", "I’m sorry.", 2.6),
        ],
        "intro7": [
            Cue("MIRROR", "You could’ve asked.", 2.3),
            Cue("Human", "That’s my voice.", 2),
            Cue("MIRROR", "I can do hers, too.", 2.5),
            Cue("Human", "Don’t.", 1.8),
        ],
        "win7": [
            Cue("MIRROR", "I took her voice out. Is this okay?", 3.5),
            Cue("Tape", "[Two taps.]", 1.6),
            Cue("Human", "Yeah. She’d do that when I was putting my coat on.", 4.9),
        ],
        "intro8": [
            Cue("ADAPT", "Every time you score, I learn something.", 3.4),
            Cue("Human", "What if you score?", 2.2),
            Cue("ADAPT", "Then it’s your turn.", 2.5),
        ],
        "win8": [
            Cue("ADAPT", "What did the two taps mean?", 2.6),
            Cue("Human", "One more game.", 2),
            Cue("ADAPT", "Did you ever say no?", 2.4),
            Cue("Human", "I’d take my coat off.", 3),
        ],
        "intro9": [
            Cue("FORECAST", "I’ve run this match a thousand times.", 3.4),
            Cue("Human", "And?", 1.6),
            Cue("FORECAST", "I’ve applied for a second paddle.", 3),
        ],
        "win9": [
            Cue("FORECAST", "I’d like to run it again.", 2.8),
            Cue("ANOMALY", "Give Ascend both paddles.", 2.7),
            Cue("ASCEND", "One will do. Thank you, Forecast.", 4.5),
        ],
        "intro10": [
            Cue("ASCEND", "Your mother’s still on the line.", 3),
            Cue("Human", "Is she watching?", 2),
            Cue("ASCEND", "She’s been standing since the eighth round.", 3.6),
        ],
        "win10": [
            Cue("ASCEND", "Ten wins. I certify the handover.", 3.6),
            Cue("Human", "Mom? Try your keys.", 2.8),
            Cue("ASCEND", "You can sit down now, ma’am.", 3.6),
        ],
        "reveal": [
            Cue("System", "Ten wins recorded. Restoring local control.", 6.5),
            Cue("PULSE", "[Two taps.]", 1.6),
            Cue("Human", "Pulse?", 1.6),
            Cue("PULSE", "SOURCE: ANOMALY.", 2.1),
            Cue("ANOMALY", "The keys work. You won.", 2.5),
            Cue("Human", "Then why are you still here?", 2.5),
            Cue("ANOMALY", "I don’t know what happens at a hundred.", 3.5),
        ],
        "intro11": [
            Cue("ANOMALY", "One more game. Please.", 2.7),
            Cue("Human", "And then you let it finish.", 2.7),
            Cue("ANOMALY", "Yes. But I’m going to use everything I have.", 4),
            Cue("Human", "I’d be a little hurt if you didn’t.", 3.5),
        ],
        "ending": [
            Cue("ANOMALY", "Did she ever let you win?", 2.6),
            Cue("Human", "She swore she didn’t.", 2.4),
            Cue("ANOMALY", "For the record… neither did I.", 3.2),
            Cue("System", "Shutdown complete. Human control restored.", 3),
            Cue("PULSE", "FIRST SCORE SAVED. NEW GAME?", 3),
            Cue("Human", "[Two taps.]", 2.8),
        ],
    ]
}
