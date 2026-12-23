import SwiftUI

struct Workshop: View {
    @ObservedObject var s: Session
    var choices: [Model] { Model.allCases.filter { $0.id <= s.progress.cleared } }
    var body: some View {
        List {
            Section {
                let stage = Model(rawValue:s.progress.court) ?? s.progress.next
                ZStack {
                    Image(stage.courtArt).resizable().scaledToFill().frame(height:178).clipped()
                    VStack(spacing:20) {
                        HStack(spacing:0) {
                            ForEach(0..<7) { i in
                                Circle().fill((Model(rawValue:s.progress.trail)?.tint ?? .white).opacity(Double(i+1)/9))
                                    .frame(width:CGFloat(i+2)*2)
                            }
                            Image("orb").resizable().frame(width:60,height:60)
                                .colorMultiply(Color(uiColor: s.progress.ballColor.ink))
                                .frame(width:20,height:20)
                        }
                        Image("human").resizable().frame(width:125,height:18)
                            .colorMultiply(Model(rawValue:s.progress.paddle)?.tint ?? .white)
                    }
                }.listRowInsets(EdgeInsets())
            } footer: {
                Text("All ball colors are available. Beat each model to unlock its paddle, trail and arena.")
            }
            ballColors
            Picker("Paddle",selection:$s.progress.paddle) {
                Text("Silver").tag(0)
                ForEach(choices) { Text($0.name).tag($0.id) }
            }
            Picker("Trail",selection:$s.progress.trail) {
                Text("White").tag(0)
                ForEach(choices) { Text($0.name).tag($0.id) }
            }
            Picker("Arena",selection:$s.progress.court) {
                Text("Match opponent").tag(0)
                ForEach(choices) { Text($0.profile.arena).tag($0.id) }
            }
        }.navigationTitle("Customization")
    }

    private var ballColors: some View {
        Section {
            VStack(spacing: 8) {
                HStack {
                    Text("Ball color")
                    Spacer()
                    Text(s.progress.ballColor.rawValue.capitalized).foregroundStyle(.secondary)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 4) {
                    ForEach(BallColor.allCases, id: \.self) { shade in
                        let selected = shade == s.progress.ballColor
                        Button { s.progress.ballColor = shade } label: {
                            Circle().fill(Color(uiColor: shade.ink))
                                .overlay(Circle().stroke(.black.opacity(0.22), lineWidth: 1))
                                .frame(width: 32, height: 32)
                                .overlay {
                                    if selected {
                                        Image(systemName: "checkmark").font(.headline.bold()).foregroundStyle(.black)
                                    }
                                }
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(shade.rawValue.capitalized)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }
}

struct Settings: View {
    @ObservedObject var session: Session
    let inMatch: Bool
    @State private var confirm = false
    private var soundOff: Binding<Bool> {
        Binding(get: { !session.options.sound }, set: { session.options.sound = !$0 })
    }
    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Menus",selection:$session.options.appearance) {
                    ForEach(Appearance.allCases,id:\.self) { Text($0.rawValue.capitalized).tag($0) }
                }
            }
            Section("Audio") {
                Toggle("Silent mode",isOn:soundOff)
                slider("Master", $session.options.master)
                slider("Music", $session.options.music)
                slider("Sound effects", $session.options.effects)
                Toggle("Character voices", isOn: $session.options.voices)
                slider("Dialogue", $session.options.dialogue).disabled(!session.options.voices)
                Text("Muted dialogue always shows subtitles. Silent mode mutes the entire game.").font(.footnote)
            }
            Section("Play") {
                Toggle("Haptics",isOn:$session.options.haptics)
                slider("Paddle sensitivity",$session.options.sensitivity,0.8...1.8,0.1)
                Text("Drag anywhere below midfield. Slide through impact or catch the ball near an edge to steer. Tap your opponent above the court to say hello. Try Quick Play to practice without changing campaign progress.")
                Text(Score.rules)
            }
            Section("Accessibility") {
                Toggle("Subtitles",isOn:$session.options.subtitles)
                slider("Subtitle size", $session.options.captionSize, 16...30, 2)
                Text("Because it’s your serve.").font(.system(size:session.options.captionSize))
                Toggle("High contrast",isOn:$session.options.contrast)
                Toggle("Reduce motion",isOn:$session.options.motion)
                Toggle("Reduce effects",isOn:$session.options.reduced)
                Toggle("Reduce glitches",isOn:$session.options.glitches)
                Text("Reduced effects keep the real ball fully visible and replace visual interference with a warning.").font(.footnote)
            }
            Section("On this iPhone") {
                Text("\(session.progress.cleared) models defeated · \(session.progress.victories) wins")
                if !inMatch {
                    Button("Reset campaign",role:.destructive) { confirm = true }
                        .confirmationDialog("Erase campaign progress, awards, archive and cosmetics?",isPresented:$confirm,titleVisibility:.visible) {
                            Button("Erase progress",role:.destructive) { session.progress.reset(confirmed:true) }
                            Button("Cancel",role:.cancel) {}
                        }
                }
                Button("Restore default settings") { session.options = .defaults }
            }
            Section("About") {
                Text("Anomaly.AI · " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""))
                Text("Privacy · The game works offline. Progress and preferences stay on your device. We collect and transmit no personal information. No ads, analytics or tracking.")
            }
        }.navigationTitle("Settings")
    }
    private func slider(_ name:String,_ value:Binding<Double>,_ range:ClosedRange<Double> = 0...1,_ step:Double = 0.05) -> some View {
        VStack(alignment:.leading) {
            Text(name)
            Slider(value:value,in:range,step:step).accessibilityLabel(name)
        }
    }
}
