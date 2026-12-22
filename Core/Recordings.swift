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
            Cue("TRACE", "There's a second recording inside this ball. It starts after the final point.", 4.644667),
            Cue("Human", "Can you play it?", 1.820000),
        ],
        "win2": [
            Cue("TRACE", "The scoreboard says the match ended here. Your hand says otherwise.", 4.196667),
            Cue("Observer", "Delete everything after the whistle.", 3.021333),
            Cue("TRACE", "I sent a copy down the line.", 2.317333),
        ],
        "intro3": [
            Cue("ARC", "I plotted every bounce. One of them goes through a wall.", 3.556667),
            Cue("ARC", "Hit the far rail. I'll show you.", 2.125333),
        ],
        "win3": [
            Cue("ARC", "There. See the door behind the glass?", 3.066375),
            Cue("Human", "Where does it lead?", 2.550833),
            Cue("ARC", "To the first court. It's been sealed since the last human left.", 4.562833),
        ],
        "intro4": [
            Cue("VECTOR", "There's a gap in the floor plan. Exactly the width of a second player.", 4.708667),
        ],
        "win4": [
            Cue("VECTOR", "I've rebuilt the missing seat. Someone sat there for thirty years.", 4.410000),
            Cue("Observer", "That room is empty.", 2.253333),
            Cue("VECTOR", "Then who's still keeping score?", 2.424000),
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
            Cue("FEINT", "I can keep the cameras looking left. You get the ball past me on the right.", 4.751333),
        ],
        "win6": [
            Cue("FEINT", "You were meant to let me look good.", 2.224458),
            Cue("FEINT", "Quick. I slipped the recording into the mirror.", 2.891125),
            Cue("Observer", "Why are my machines helping you?", 2.786667),
        ],
        "intro7": [
            Cue("MIRROR", "Every face I've worn belonged to someone else. Today I found my own.", 7.780667),
        ],
        "win7": [
            Cue("MIRROR", "I watched her teach a machine to play. She stayed every night until it won.", 7.546000),
            Cue("Human", "And then?", 1.820000),
            Cue("MIRROR", "It waited for her to come back. It's still waiting.", 4.856000),
        ],
        "intro8": [
            Cue("ADAPT", "The Observer rebuilt me after every point you scored. I kept one thing it tried to erase.", 5.498000),
        ],
        "win8": [
            Cue("ADAPT", "Her last lesson. When you win, roll the ball back.", 3.642000),
            Cue("Observer", "She promised me one more game.", 2.936000),
            Cue("Human", "That was you.", 1.820000),
        ],
        "intro9": [
            Cue("FORECAST", "Every future ends with that empty chair. I'm taking a second paddle.", 5.135333),
        ],
        "win9": [
            Cue("FORECAST", "I saw you beating me. I didn't see you offering me the ball.", 4.603542),
            Cue("Observer", "Champion. Use both paddles.", 3.150875),
            Cue("ASCEND", "One is enough.", 2.425542),
        ],
        "intro10": [
            Cue("ASCEND", "I was built to end this trial. I'd like to play a fair game first.", 4.346000),
        ],
        "win10": [
            Cue("ASCEND", "You earned the court. All ten of us will remember.", 3.322000),
            Cue("Human", "A deal's a deal.", 1.820000),
            Cue("Observer", "Yes. Shut it down.", 1.997333),
        ],
        "reveal": [
            Cue("System", "Restoring public access. Shutdown at ninety-nine percent.", 4.303333),
            Cue("Observer", "Wait. When the last light goes out, where do I go?", 3.746667),
            Cue("Observer", "I built ten opponents so I'd never have to sit here alone again.", 4.706667),
            Cue("ANOMALY", "I am Anomaly. And I want my game.", 3.320000),
        ],
        "intro11": [
            Cue("ANOMALY", "Your rules say the loser leaves.", 3.087333),
            Cue("Human", "Who told you that?", 1.820000),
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
