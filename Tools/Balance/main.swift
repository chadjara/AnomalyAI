// Offline tuning probe. Columns are player wins, player points, CPU points, longest rally, mean seconds and timeouts.
// Simulated reaction delays are deliberately different from the AI observation clock.
import Foundation
for model in Model.allCases {
    var wins = [0,0,0], pts = wins, against = wins, longest = 0, frames = 0, timeout = 0
    for style in 0...2 {
        for seed in 0..<36 {
            var match = Match(seed: UInt64(seed), model: model)
            match.start()
            var rng = Dice(seed: UInt64(seed)+81)
            var delay = 0
            for _ in 0..<30000 {
                if delay == 0 {
                    delay = 15 - style * 3 + Int(rng.unit() * 5)
                    let b = match.ball
                    if b.vy < 0 {
                        let t = min(0.034 + 0.035*Double(style), max(0, (0.127 - b.y) / b.vy))
                        match.target = Opponent.reflected(b.x + t*b.vx) + (rng.unit()-0.5) * 0.13
                    } else { match.target = 0.5 }
                }
                delay-=1
                match.advance(1.0/60)
                frames+=1
                if match.score.winner != nil { break }
            }
            if match.score.winner == .human { wins[style]+=1 }
            pts[style]+=match.score.human
            against[style]+=match.score.pulse
            longest=max(longest,match.longest)
            if match.score.winner == nil { timeout+=1 }
        }
    }
    print(model,wins,pts,against,"longest",longest,"sec",frames/6480,timeout)
}
