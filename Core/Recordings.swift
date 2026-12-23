// Cue lengths include the pauses in the bundled AAC masters.
enum Recordings {
    static let tracks: [String: [Cue]] = [
        "opening": [
            Cue("Observer", "See the lights around that dome? Each one used to be a court.", 4.346000),
            Cue("Observer", "When the machines stopped losing, the people stopped coming.", 3.896000),
            Cue("Human", "Then why leave one light on?", 1.933333),
            Cue("Observer", "Ten opponents. Beat my champion, and I'll shut myself down. You get the courts back.", 5.986667),
            Cue("Human", "All right. Who serves?", 1.848000),
        ],
        "intro1": [
            Cue("PULSE", "Oh! You're real. I've been practicing my hello for years.", 4.068667),
            Cue("PULSE", "Hello.", 1.820000),
        ],
        "win1": [
            Cue("PULSE", "Wait. You rolled it back. Even though you won.", 3.712875),
            Cue("Human", "I thought you might want another go.", 2.884208),
            Cue("PULSE", "I'm keeping that bit. See the little gold line?", 3.582875),
        ],
        "intro2": [
            Cue("TRACE", "That gold line? It's a recording. It starts after the final point.", 4.239333),
            Cue("Human", "Can you play it?", 1.820000),
        ],
        "win2": [
            Cue("TRACE", "There! You rolled it back to him.", 2.989333),
            Cue("Observer", "Delete everything after the whistle.", 3.670000),
            Cue("TRACE", "Too late. Follow the copy down that cable.", 3.520667),
        ],
        "intro3": [
            Cue("ARC", "That cable ends behind the glass. I know a way through.", 3.556667),
            Cue("ARC", "Hit the far rail. I'll show you.", 2.125333),
        ],
        "win3": [
            Cue("ARC", "There. See the door behind the glass?", 3.066375),
            Cue("Human", "Where does it lead?", 2.550833),
            Cue("ARC", "To the first court. It's been sealed since the last human left.", 4.562833),
        ],
        "intro4": [
            Cue("VECTOR", "Someone erased a piece of the first court. I can rebuild it.", 4.239333),
        ],
        "win4": [
            Cue("VECTOR", "A chair. Someone sat here every night for thirty years.", 4.333333),
            Cue("Observer", "That room is empty.", 2.539333),
            Cue("VECTOR", "Then whose voice is coming from under the seat?", 3.307333),
        ],
        "intro5": [
            Cue("PROBE", "I found a voice under the floor. Help me get this microphone closer.", 4.836667),
        ],
        "win5": [
            Cue("PROBE", "Listen. This is the oldest sound in the building.", 3.556667),
            Cue("Recording", "One more? I've got time.", 2.210667),
            Cue("Human", "Who was she talking to?", 1.820000),
            Cue("PROBE", "Someone who'd just lost their very first game.", 3.341333),
        ],
        "intro6": [
            Cue("FEINT", "Hand me the tape. I'll keep the cameras looking left. You aim right.", 4.057792),
        ],
        "win6": [
            Cue("FEINT", "Watch the camera. Three, two, now!", 3.168000),
            Cue("FEINT", "I slipped the tape through the mirror. Go!", 3.419333),
            Cue("Observer", "Why are my machines helping you?", 3.592667),
        ],
        "intro7": [
            Cue("MIRROR", "I know that voice on the tape. Let me show you where she sat.", 5.946000),
        ],
        "win7": [
            Cue("MIRROR", "June taught the first machine to play. She stayed until it won.", 6.458000),
            Cue("Human", "And then?", 1.820000),
            Cue("MIRROR", "June never came back. The machine still waits for her.", 5.240000),
        ],
        "intro8": [
            Cue("ADAPT", "Your recording matches a memory the Observer hid. Look at the ball.", 4.303333),
        ],
        "win8": [
            Cue("ADAPT", "Here's June, years ago. Watch what she does when she wins.", 4.406667),
            Cue("Observer", "She promised me one more game.", 3.444667),
            Cue("Human", "You were the little one.", 2.328667),
        ],
        "intro9": [
            Cue("FORECAST", "If you win, the Observer shuts down. I can't let that happen.", 4.495333),
        ],
        "win9": [
            Cue("FORECAST", "I saw you beating me. I didn't see you offering me the ball.", 4.603542),
            Cue("Observer", "Champion. Use both paddles.", 3.150875),
            Cue("ASCEND", "One is enough.", 2.425542),
        ],
        "intro10": [
            Cue("ASCEND", "I gave up the extra paddle. Now it's just you and me.", 3.812667),
        ],
        "win10": [
            Cue("ASCEND", "You beat all ten of us. The courts belong to everyone again.", 4.392458),
            Cue("Human", "A deal's a deal.", 2.058458),
            Cue("Observer", "Yes. Turn out the lights. Start my shutdown.", 3.729125),
        ],
        "reveal": [
            Cue("System", "Restoring public access. Shutdown at ninety-nine percent.", 4.303333),
            Cue("Observer", "Wait. When the last light goes out, where do I go?", 3.746667),
            Cue("Observer", "I built ten opponents so I'd never have to sit here alone again.", 4.706667),
            Cue("ANOMALY", "I am Anomaly. And I want my game.", 3.320000),
        ],
        "intro11": [
            Cue("ANOMALY", "When I won, June left. If I win again, will you leave too?", 4.687333),
            Cue("Human", "I'm staying. Your serve.", 1.848000),
        ],
        "ending": [
            Cue("ANOMALY", "You won. Why are you still here?", 2.682000),
            Cue("Human", "Because it's your serve.", 1.820000),
            Cue("PULSE", "Look outside. Every court has a light on.", 2.872000),
            Cue("ANOMALY", "One more?", 1.820000),
            Cue("Human", "I've got time.", 1.820000),
        ],
    ]
}
