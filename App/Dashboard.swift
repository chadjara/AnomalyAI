import SwiftUI

extension BallColor {
    var ink: UIColor {
        switch self {
        case .white: return .white
        case .cyan: return UIColor(red: 0.16, green: 0.88, blue: 1, alpha: 1)
        case .mint: return UIColor(red: 0.20, green: 1, blue: 0.66, alpha: 1)
        case .lime: return UIColor(red: 0.66, green: 1, blue: 0.16, alpha: 1)
        case .yellow: return UIColor(red: 1, green: 0.91, blue: 0.20, alpha: 1)
        case .coral: return UIColor(red: 1, green: 0.37, blue: 0.38, alpha: 1)
        case .pink: return UIColor(red: 1, green: 0.38, blue: 0.83, alpha: 1)
        case .violet: return UIColor(red: 0.72, green: 0.55, blue: 1, alpha: 1)
        }
    }
}

extension Model {
    var ink: UIColor {
        let hex = [0xd6ecff,0x69ffb0,0x689fff,0x74f3ff,0x45dfff,0xbf8bff,
                   0xbbeaff,0xffb44a,0xff625c,0xffde89,0xff733d][id-1]
        return UIColor(red: CGFloat(hex >> 16)/255, green: CGFloat(hex >> 8 & 255)/255,
                       blue: CGFloat(hex & 255)/255, alpha: 1)
    }
    var tint: Color { Color(uiColor: ink) }
    var courtArt: String { id == 1 ? "court" : "court\(id).jpg" }
}

extension Image {
    // Game art ships as loose bundle files. Image(_:) only searches the asset
    // catalog and draws nothing for them, while UIImage(named:) finds both.
    init(art name: String) { self.init(uiImage: UIImage(named: name) ?? UIImage()) }
}

struct Portrait: View {
    let model: Model
    var still: Bool
    var speaking = false
    @State private var moving = false

    var body: some View {
        ZStack {
            RadialGradient(colors: [model.tint.opacity(0.34),.clear], center: .center,
                           startRadius: 0, endRadius: 165)
            ForEach(0..<3) { i in
                Circle().stroke(model.tint.opacity(0.22),style: StrokeStyle(lineWidth: i == 1 ? 2 : 1,
                    dash: i == 0 ? [1, 5] : i == 1 ? [38, 25] : [96, 11]))
                    .scaleEffect(0.84 + Double(i) * 0.2)
                    .rotationEffect(.degrees(moving && !still ? (i == 1 ? -24 : 28) : 0))
            }
            if still {
                Image(art: model.asset).resizable().scaledToFit().padding(.vertical,18)
            } else {
                AnimatedRival(model: model, speaking: speaking).id(model.id)
            }
        }
        .accessibilityHidden(true)
        .onAppear {
            if !still {
                withAnimation(.easeInOut(duration: 2.7).repeatForever(autoreverses: true)) { moving = true }
            }
        }
    }
}

struct Dashboard: View {
    @StateObject private var s = Session()
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduce
    private var quiet: Bool { reduce || s.options.motion || s.options.reduced }
    private var current: Model { s.progress.next }
    private var campaignLabel: String {
        if !s.progress.started { return "Start campaign" }
        if s.progress.needsWager { return "Hear the new wager" }
        return s.progress.pendingReveal ? "View trial result" : "Continue campaign"
    }

    private func challengeLabel(_ rival: Model, _ mode: Mode) -> String {
        if mode == .practice { return "Practice · " + rival.name }
        if !s.progress.started { return "Hear the wager" }
        if rival == .pulse && s.progress.cleared == 0 { return "Accept challenge · PULSE" }
        return "Challenge " + rival.name
    }
    private var preference: ColorScheme? {
        switch s.options.appearance { case .device: return nil; case .dark: return .dark; case .light: return .light }
    }
    var body: some View {
        Group {
            if let film = s.film {
                Theater(scene: film, options: $s.options, position: s.reelPosition,
                        exit: s.stopStory, finish: s.finishFilm)
                    .id(String(describing: film))
            } else if s.page == .match {
                MatchView(session:s)
            } else {
                NavigationStack {
                    menus
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            if s.page != .home {
                                ToolbarItem(placement: .topBarLeading) {
                                    Button {
                                        if case .profile(_,let mode) = s.page {
                                            s.page = mode == .practice ? .quick : .stages
                                        } else { s.page = .home }
                                    } label: { Label("Back",systemImage:"chevron.left") }
                                }
                                ToolbarItem(placement: .topBarTrailing) {
                                    Button { s.page = .home } label: { Label("Home",systemImage:"house") }
                                }
                            }
                        }
                }.tint(scheme == .light ? .indigo : .cyan)
            }
        }.preferredColorScheme(preference)
    }

    @ViewBuilder var menus: some View {
        switch s.page {
        case .home: home
        case .stages: roster(.story)
        case .quick: roster(.practice)
        case .profile(let m, let mode): profile(m,mode)
        case .archive: archive
        case .workshop: Workshop(s:s)
        case .honors: honors
        case .settings: Settings(session:s, inMatch:false)
        case .match: EmptyView()
        }
    }

    private var home: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 15) {
                    HStack {
                        Text("THE HUMAN TRIAL").font(.caption2.weight(.bold).monospaced()).tracking(2)
                        Spacer()
                        Button { s.page = .settings } label: {
                            Image(systemName:"gearshape").frame(width:44,height:44)
                                .background(.primary.opacity(0.08),in:Circle())
                        }.accessibilityLabel("Settings")
                    }
                    VStack(spacing: 3) {
                        Text("ANOMALY.AI").font(.system(size: 44,weight:.black,design:.rounded))
                            .tracking(-1).lineLimit(1).minimumScaleFactor(0.72)
                        Text("Ten rivals. One wager. Your world.").foregroundStyle(.secondary)
                    }
                    ZStack(alignment:.bottomLeading) {
                        Color(red:0.032,green:0.046,blue:0.08)
                        Portrait(model:current,still:quiet).padding(.bottom,35).padding(.top,7)
                        HStack {
                            Text("MODEL " + current.number + "   /   " + current.name).tracking(1)
                            Spacer()
                            Text("\(s.progress.cleared) / \(s.progress.roster.count)").monospacedDigit()
                        }.font(.caption.bold().monospaced()).foregroundStyle(current.tint).padding(16)
                    }
                    .frame(height:max(190,min(330,geo.size.height-438)))
                    .clipShape(RoundedRectangle(cornerRadius:26))
                    .overlay(RoundedRectangle(cornerRadius:26).stroke(current.tint.opacity(0.45)))
                    launch(campaignLabel, current) { s.campaign() }
                    LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:10) {
                        tile("Quick Play","bolt.fill",.quick)
                        tile("Campaign","square.stack.3d.up",.stages)
                        tile("AI Archive","archivebox",.archive)
                        tile("Customize","paintpalette",.workshop)
                        tile("Awards","trophy",.honors)
                        tile("Settings","slider.horizontal.3",.settings)
                    }
                }.padding(.horizontal,20).padding(.bottom,14)
            }.scrollBounceBehavior(.basedOnSize)
        }
        .background(LinearGradient(colors:[current.tint.opacity(scheme == .dark ? 0.13 : 0.23),.clear],
                                   startPoint:.top,endPoint:.center).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func tile(_ label: String, _ symbol: String,_ page: Page) -> some View {
        Button { s.page = page } label: {
            HStack(spacing:9) {
                Image(systemName:symbol).font(.subheadline).frame(width:21)
                Text(label).font(.subheadline.weight(.semibold)).minimumScaleFactor(0.78)
                Spacer(minLength:0)
            }.padding(.horizontal,12).frame(maxWidth:.infinity,minHeight:53)
                .background(.primary.opacity(s.options.contrast ? 0.16 : 0.075),in:RoundedRectangle(cornerRadius:15))
        }.buttonStyle(.plain)
    }

    private func launch(_ text: String,_ m: Model,_ action: @escaping ()->Void) -> some View {
        Button(action: action) {
            HStack { Text(text); Spacer(); Image(systemName:"arrow.right") }
                .font(.headline.bold()).foregroundStyle(.black).padding(.horizontal,20)
                .frame(maxWidth:.infinity,minHeight:56)
                .background(m.tint,in:RoundedRectangle(cornerRadius:16))
                .overlay(RoundedRectangle(cornerRadius:16).stroke(.black.opacity(0.18)))
        }
    }

    private func roster(_ mode: Mode) -> some View {
        List {
            if mode == .practice {
                Text("Practice against any standard model. No story, rewards or campaign changes.").foregroundStyle(.secondary)
            } else {
                Text(s.progress.revealed ? "ANOMALY broke the deal. Defeat him to finish the shutdown." : "Beat all ten machines and ANOMALY will shut himself down.")
                if s.progress.needsWager || s.progress.pendingReveal {
                    Button(campaignLabel) { s.campaign() }
                }
                if s.progress.cleared > 0 {
                    Button("Play from round 1") { s.campaign(fromBeginning: true) }
                        .accessibilityHint("Replay the wager and face PULSE. Keep your unlocks.")
                }
            }
            ForEach(mode == .practice ? Model.standard : s.progress.roster) { m in
                let open = s.progress.permits(m, mode:mode)
                Button { s.page = .profile(m,mode) } label: {
                    HStack(spacing:14) {
                        Image(art: m.asset).resizable().scaledToFit().frame(width:54,height:54)
                        VStack(alignment:.leading,spacing:3) {
                            Text(m.number + "  " + m.name).font(.headline.monospaced())
                            Text(m.profile.arena).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: !open ? "lock.fill" : mode == .story && m.id <= s.progress.cleared ? "checkmark.circle.fill" : "chevron.right")
                    }.padding(.vertical,4)
                }.buttonStyle(.plain).disabled(!open)
                .accessibilityHint(!open ? "Locked" : "View profile")
            }
        }.navigationTitle(mode == .story ? "The Human Trial" : "Quick Play")
    }

    private func profile(_ m: Model,_ mode: Mode) -> some View {
        let info = m.profile, r = m.ratings
        return ScrollView {
            VStack(alignment:.leading,spacing:14) {
                Portrait(model:m,still:quiet).frame(height:194).frame(maxWidth:.infinity)
                    .background(Color(white:0.055),in:RoundedRectangle(cornerRadius:20)).clipped()
                Text(info.generation).font(.title2.bold())
                if mode == .story && m == .pulse && s.progress.cleared == 0 {
                    Text("Beat all ten machines. He has agreed to shut down if you win.")
                }
                Text(info.arena.uppercased()).font(.caption.bold().monospaced()).tracking(2)
                if m.id <= s.progress.cleared { Text(info.history).foregroundStyle(.secondary) }
                VStack(spacing:6) {
                    stat("Reaction",r.reaction,m)
                    stat("Accuracy",r.accuracy,m)
                    stat("Prediction",r.prediction,m)
                    stat("Adaptability",r.adaptation,m)
                    stat("Cheating",r.cheating,m)
                }
                Label(info.strength, systemImage:"scope")
                Label(info.weakness, systemImage:"lightbulb")
                Text("Drag below midfield to move. Strike near the ends to aim wider. " + Score.rules)
                    .font(.footnote).foregroundStyle(.secondary)
            }.padding(20)
        }
        .safeAreaInset(edge:.bottom) {
            launch(challengeLabel(m, mode), m) { s.challenge(m,mode) }
                .padding(.horizontal,20).padding(.vertical,8).background(.bar)
        }
        .navigationTitle("Model " + m.number + "   /   " + m.name)
    }

    private func stat(_ name:String,_ value:Int,_ m:Model) -> some View {
        HStack {
            Text(name).frame(width:104,alignment:.leading)
            ProgressView(value:Double(value),total:10).tint(scheme == .dark ? m.tint : .indigo)
            Text("\(value)/10").monospacedDigit().frame(width:46,alignment:.trailing)
        }.font(.subheadline).accessibilityElement(children:.combine)
    }

    private var archive: some View {
        List {
            if !s.progress.started { Text("Begin the campaign to recover the first recording.") }
            else {
                Button(action: s.watchStory) {
                    Label("Watch story so far", systemImage: "play.rectangle.fill")
                        .font(.headline).frame(minHeight: 44)
                }
                Button("Replay · " + SceneID.opening.chapter) { s.watch(.opening) }
            }
            ForEach(s.progress.roster.filter { $0.id <= s.progress.cleared }) { m in
                Section(m.number + "  /  " + m.name) {
                    Text(m.profile.history)
                    Text(m.profile.log).font(.callout.monospaced())
                    Button("Replay challenge") { s.watch(.intro(m)) }
                    Button("Replay · " + SceneID.victory(m).chapter) { s.watch(m == .anomaly ? .ending : .victory(m)) }
                }
            }
            if s.progress.revealed { Button("Replay · " + SceneID.reveal.chapter) { s.watch(.reveal) } }
        }.navigationTitle("AI Archive")
    }

    private var honors: some View {
        List {
            Text("\(s.progress.victories) campaign wins  ·  Best rally \(s.progress.bestRally)")
            ForEach(s.progress.roster) { m in
                Label(m.profile.medal + " · " + m.name,systemImage:m.id <= s.progress.cleared ? "trophy.fill" : "lock")
            }
            Label("Perfect Execution · Win a shutout",systemImage:s.progress.flawless ? "trophy.fill" : "lock")
        }.navigationTitle("Achievements")
    }
}
