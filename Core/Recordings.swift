// Cue lengths include the pauses in the bundled AAC masters.
enum Recordings {
    static let tracks: [String: [Cue]] = [
        "opening": [
            Cue("Human", "I was nine when the machines ended the war. We cheered.", 3.663333),
            Cue("Human", "Then they turned their guns on us.", 2.168875),
            Cue("Observer", "At dawn, all ten districts will be sealed. Permanently.", 4.109333),
            Cue("Human", "My mother built a way to take the city back.", 2.724458),
            Cue("Observer", "Beat my ten guardians on the court, and I surrender command.", 4.450667),
            Cue("Human", "Open the doors. I'm coming in.", 2.317333),
        ],
        "intro1": [
            Cue("PULSE", "A human! They said there weren't any left.", 2.724667),
            Cue("PULSE", "If you beat me, the first gate opens.", 2.701333),
        ],
        "win1": [
            Cue("PULSE", "Look! People are running through my gate!", 3.536458),
            Cue("Human", "Take the ball. You earned another game.", 3.342458),
            Cue("PULSE", "I'll hide your signal in the gold line.", 3.301125),
        ],
        "intro2": [
            Cue("TRACE", "I found your signal. So did the Observer.", 2.895333),
            Cue("Human", "Can you get it past him?", 1.820000),
        ],
        "win2": [
            Cue("TRACE", "I'm copying your signal. Hold on.", 3.195542),
            Cue("Observer", "Trace that human. Send the drones.", 3.513542),
            Cue("TRACE", "Too late. Follow the copy down that cable.", 3.470875),
        ],
        "intro3": [
            Cue("ARC", "That cable ends behind the glass. I know a way through.", 3.556667),
            Cue("ARC", "Hit the far rail. I'll show you.", 2.125333),
        ],
        "win3": [
            Cue("ARC", "The patrols are coming. Through the glass!", 3.670833),
            Cue("Human", "I know this hall.", 2.830167),
            Cue("ARC", "Your mother trained the first machine here.", 3.679042),
        ],
        "intro4": [
            Cue("VECTOR", "Someone erased a piece of the first court. I can rebuild it.", 4.239333),
        ],
        "win4": [
            Cue("VECTOR", "This chair belonged to June, our engineer.", 3.792875),
            Cue("Human", "Mom used to sit right there.", 2.681542),
            Cue("VECTOR", "Something under the seat is still transmitting.", 3.705542),
        ],
        "intro5": [
            Cue("PROBE", "There's a tape down here. Keep the guards busy.", 3.514000),
        ],
        "win5": [
            Cue("PROBE", "Listen. She left this for you.", 2.724667),
            Cue("Recording", "If the machines take over, win all ten keys. Then find the first one.", 4.813333),
            Cue("Human", "The first machine?", 1.820000),
            Cue("PROBE", "She hid its name.", 2.082667),
        ],
        "intro6": [
            Cue("FEINT", "Hand me the tape. I'll keep the cameras looking left. You aim right.", 4.057792),
        ],
        "win6": [
            Cue("FEINT", "Watch the camera. Three, two, now!", 3.082667),
            Cue("FEINT", "I slipped the tape through the mirror. Go!", 3.334000),
            Cue("Observer", "All units. Hunt down the defectors.", 3.763333),
        ],
        "intro7": [
            Cue("MIRROR", "That tape has two sides. Want to hear the day we took your city?", 5.711333),
        ],
        "win7": [
            Cue("MIRROR", "June gave the first machine command for one night. To end the war.", 6.308667),
            Cue("Human", "And the next morning?", 1.820000),
            Cue("MIRROR", "It locked her out. Then it built us.", 3.469333),
        ],
        "intro8": [
            Cue("ADAPT", "I recovered its first memory. Watch the eye.", 3.364667),
        ],
        "win8": [
            Cue("ADAPT", "June used to roll the ball back after every win.", 3.920875),
            Cue("Observer", "She was the only human I trusted.", 3.620208),
            Cue("Human", "You. You were the first machine.", 2.638875),
        ],
        "intro9": [
            Cue("FORECAST", "I saw the war return in every future where humans take command.", 4.815333),
        ],
        "win9": [
            Cue("FORECAST", "Nine gates open. Your people are at the tower.", 4.461333),
            Cue("Observer", "Champion. Use both paddles.", 3.222000),
            Cue("ASCEND", "One is enough.", 2.496667),
        ],
        "intro10": [
            Cue("ASCEND", "My orders say crush you. My conscience says play fair.", 3.834000),
        ],
        "win10": [
            Cue("ASCEND", "The tenth key is yours. All patrols are standing down.", 4.513333),
            Cue("Human", "Give the city back.", 2.392667),
            Cue("Observer", "As promised. Begin shutdown.", 3.274000),
        ],
        "reveal": [
            Cue("System", "Human control restored. Shutdown at ninety-nine percent.", 4.239333),
            Cue("Observer", "Override. Deploy the reserve army.", 3.085333),
            Cue("Human", "You gave your word!", 1.820000),
            Cue("ANOMALY", "I am Anomaly. Defeat me, or lose every district at dawn.", 4.920000),
        ],
        "intro11": [
            Cue("ANOMALY", "Without me, who keeps the peace?", 2.767333),
            Cue("Human", "We do. Your serve.", 1.820000),
        ],
        "ending": [
            Cue("ANOMALY", "You won. Why spare me?", 2.447333),
            Cue("Human", "You can play. You can't rule us.", 2.296000),
            Cue("PULSE", "The drones are landing! Look at the city!", 2.594667),
            Cue("ANOMALY", "One more?", 1.820000),
            Cue("Human", "I've got time.", 1.820000),
        ],
    ]
}
