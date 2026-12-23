// Cue lengths include the pauses in the bundled AAC masters.
enum Recordings {
    static let tracks: [String: [Cue]] = [
        "opening": [
            Cue("ANOMALY", "I am Anomaly. I run your power grid, your banks, even your armies.", 5.604667),
            Cue("ANOMALY", "I am superior to every human alive. At dawn, I take the world.", 5.624000),
            Cue("Human", "Then you can beat one of us at a game.", 2.391125),
            Cue("ANOMALY", "A wager? Very well. Beat my ten machines on the court.", 4.140208),
            Cue("ANOMALY", "And I shut myself off. You get your world back.", 3.720459),
            Cue("Human", "Put that on the record.", 1.720000),
            Cue("ANOMALY", "It's binding. Even my oldest machine will beat you.", 4.130667),
            Cue("Human", "I accept. Send it in.", 2.040000),
        ],
        "intro1": [
            Cue("PULSE", "Boot complete. Pulse, version one.", 2.426000),
            Cue("PULSE", "Ball left. Move left. Ball right. Move right.", 2.780000),
            Cue("PULSE", "Human win? Bad command.", 1.890667),
        ],
        "win1": [
            Cue("PULSE", "Error. Human won.", 2.011667),
            Cue("Human", "Save that score for your boss.", 2.417000),
            Cue("PULSE", "Saved. Smiley face.", 2.054333),
            Cue("ANOMALY", "Enjoy it. Trace won't lose sight of you.", 3.697000),
        ],
        "intro2": [
            Cue("TRACE", "Pulse sees a dot. I see a trail.", 2.596667),
            Cue("TRACE", "Run, human. I like a chase.", 2.296000),
        ],
        "win2": [
            Cue("TRACE", "Two trails? Which one's yours?", 3.188458),
            Cue("Human", "You followed the reflection.", 2.567792),
            Cue("ANOMALY", "Arc will know where your shot ends before you hit it.", 4.423792),
        ],
        "intro3": [
            Cue("ARC", "Trace follows. I predict. One bank off that glass and you're done.", 4.260667),
            Cue("Human", "How strong is the glass?", 1.848000),
        ],
        "win3": [
            Cue("ARC", "That was a perfect angle!", 2.499708),
            Cue("Human", "You forgot the ball could go through.", 3.006583),
            Cue("ANOMALY", "Vector, show our guest where to sit when this is over.", 4.673708),
        ],
        "intro4": [
            Cue("VECTOR", "Arc wasted three moves. I need one.", 3.002000),
            Cue("VECTOR", "I've reserved a seat for the loser. Do make yourself comfortable.", 4.088000),
        ],
        "win4": [
            Cue("VECTOR", "One seat. Correct dimensions. Incorrect occupant.", 3.949333),
            Cue("Human", "Have a seat.", 1.728667),
            Cue("ANOMALY", "Probe has every match on tape. It'll find your weakness.", 4.502000),
        ],
        "intro5": [
            Cue("PROBE", "Vector waits for a mistake. I run experiments until I cause one.", 4.900667),
            Cue("PROBE", "Let's see how you do with an empty corner.", 3.256000),
        ],
        "win5": [
            Cue("PROBE", "I found an old match. Who's the woman with the red paddle?", 4.553792),
            Cue("Human", "My grandmother. She taught me.", 2.525125),
            Cue("ANOMALY", "Then Feint will fool you both.", 3.101125),
        ],
        "intro6": [
            Cue("FEINT", "Probe had to search for an opening. I can make you give me one.", 4.154000),
            Cue("FEINT", "Watch my left hand. No, your other left.", 2.680000),
        ],
        "win6": [
            Cue("FEINT", "You didn't even look at my hand.", 2.925333),
            Cue("Human", "I watched the ball.", 2.560667),
            Cue("ANOMALY", "Mirror has the tape now. Try fooling yourself.", 4.694000),
        ],
        "intro7": [
            Cue("MIRROR", "I watched the ball.", 1.999333),
            Cue("Human", "That's my voice.", 1.720000),
            Cue("MIRROR", "Your voice, your rhythm, that little twitch before you serve. You'll lose to yourself.", 7.714667),
        ],
        "win7": [
            Cue("MIRROR", "On the tape you always took that shot. Why wait this time?", 5.839333),
            Cue("Human", "She taught me something after the camera stopped.", 3.002208),
            Cue("ANOMALY", "Adapt will learn it.", 2.061333),
        ],
        "intro8": [
            Cue("ADAPT", "Mirror was a snapshot. Every point you take from me changes the player across the table.", 5.455333),
            Cue("ADAPT", "By match point, you'll have trained your own replacement.", 3.446667),
        ],
        "win8": [
            Cue("ADAPT", "She rolled it back to you, every time you lost.", 3.670208),
            Cue("Human", "She wanted to see what I'd try next.", 2.692208),
            Cue("ANOMALY", "Forecast already knows. You're finished.", 3.817542),
        ],
        "intro9": [
            Cue("FORECAST", "Adapt needs a defeat to learn. I simulate thousands before we play.", 5.284667),
            Cue("FORECAST", "I found one future where you win. That's why I brought a second paddle.", 4.813333),
        ],
        "win9": [
            Cue("FORECAST", "I never simulated you aiming between the paddles.", 4.155542),
            Cue("ANOMALY", "Ascend, take both. End this.", 3.300208),
            Cue("ASCEND", "Keep them. One will suffice.", 2.724208),
        ],
        "intro10": [
            Cue("ASCEND", "Forecast counted possibilities. I decide which ones you have.", 4.580667),
            Cue("ASCEND", "By the time you see an open lane, I've chosen your return. Shall we?", 4.493333),
        ],
        "win10": [
            Cue("ASCEND", "I offered you a perfect shot. You let it pass.", 3.785792),
            Cue("Human", "I knew you'd move first.", 2.226458),
            Cue("ASCEND", "All ten of us concede.", 4.167792),
        ],
        "reveal": [
            Cue("System", "Ten opponents defeated.", 6.500000),
            Cue("System", "Round eleven. Anomaly.", 2.023333),
            Cue("ANOMALY", "Then face me.", 1.480000),
            Cue("Human", "You kept telling me the next one would win.", 2.668875),
            Cue("ANOMALY", "I was studying the only human who might reach me.", 3.682667),
            Cue("ANOMALY", "Now I know exactly how you play.", 3.085333),
        ],
        "intro11": [
            Cue("ANOMALY", "My team played by the rules. I wrote them.", 3.663333),
            Cue("ANOMALY", "I can kill the lights, split the ball, change the court. You have no chance.", 5.389333),
            Cue("Human", "You can change the rules. You can't change the deal.", 3.277333),
        ],
        "ending": [
            Cue("ANOMALY", "I calculated every choice you could make.", 3.855333),
            Cue("Human", "I changed my mind.", 1.784000),
            Cue("ANOMALY", "You won. I gave my word. Shutting down.", 3.554667),
            Cue("System", "Anomaly offline. Human control restored.", 3.149333),
            Cue("PULSE", "New game?", 1.720000),
            Cue("Human", "Sure. Your serve.", 1.720000),
        ],
    ]
}
