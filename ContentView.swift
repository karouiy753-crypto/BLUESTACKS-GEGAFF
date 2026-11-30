import SwiftUI
import UIKit

@main
struct BlueStacksGegaffApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct HUDButton: Identifiable, Codable {
    var id: String
    var title: String
    var x: Double
    var y: Double
    var size: Double
}

struct ContentView: View {
    @AppStorage("sensitivityX") private var sensitivityX = 100.0
    @AppStorage("sensitivityY") private var sensitivityY = 100.0
    @AppStorage("activeProfile") private var activeProfile = "Balanced"
    @AppStorage("aimHeadEnabled") private var aimHeadEnabled = true
    @AppStorage("aimFOVEnabled") private var aimFOVEnabled = true

    @State private var selectedTab = 0
    @State private var touchStart: CGPoint?
    @State private var touchPoint: CGPoint?
    @State private var touchDistance = 0.0
    @State private var hudButtons: [HUDButton] = []
    @State private var selectedButton = "fire"
    @State private var showSaved = true
    @State private var normal_ff = true

    private let green = Color(red: 0.18, green: 0.92, blue: 0.48)
    private let profiles = ["Balanced", "Precise Aim", "Fast Drag"]

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.065).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch selectedTab {
                    case 0: dashboard
                    case 1: editor
                    case 2: sensitivity
                    default: profilesView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }
        }
        .onAppear(perform: loadHUD)
        .alert("Saved", isPresented: $showSaved) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your BLUESTACKS GEGAFF settings have been saved on this iPhone and normal_ff.")
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("BLUESTACKS GEGAFF").font(.system(size: 23, weight: .black, design: .rounded)).tracking(1.5)
                Text("FREE FIRE CONTROL STUDIO").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            Circle().fill(green.opacity(0.16)).frame(width: 42, height: 42)
                .overlay(Image(systemName: "gamecontroller.fill").foregroundStyle(green))
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 16)
    }

    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 22).fill(
                        LinearGradient(colors: [Color(red: 0.04, green: 0.30, blue: 0.20), Color(red: 0.05, green: 0.10, blue: 0.17)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    VStack(alignment: .leading, spacing: 10) {
                        Text("YOUR CONTROL CENTER").font(.caption.weight(.heavy)).tracking(1.5).foregroundStyle(green)
                        Text("Fine-tune every\nmovement.").font(.system(size: 29, weight: .bold, design: .rounded))
                        Text("Build a layout and keep your preferred settings together.").font(.subheadline).foregroundStyle(.white.opacity(0.65))
                        Button { selectedTab = 1 } label: {
                            Label("Open HUD Editor", systemImage: "slider.horizontal.3")
                                .font(.subheadline.bold()).padding(.horizontal, 15).padding(.vertical, 11)
                                .background(green).foregroundStyle(.black).clipShape(Capsule())
                        }.padding(.top, 5)
                    }.padding(20)
                }.frame(height: 220)

                HStack(spacing: 12) {
                    metricCard(title: "X AXIS", value: Int(sensitivityX), icon: "arrow.left.and.right")
                    metricCard(title: "Y AXIS", value: Int(sensitivityY), icon: "arrow.up.and.down")
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle("QUICK TOOLS", subtitle: "Your settings, ready to edit")
                    toolRow("Sensitivity Lab", detail: "Tune X and Y independently", icon: "scope") { selectedTab = 2 }
                    toolRow("HUD Layout Editor", detail: "Move and resize on-screen markers", icon: "square.dashed") { selectedTab = 1 }
                    toolRow("Profiles", detail: "Save different setup presets", icon: "folder") { selectedTab = 3 }
                }

                VStack(alignment: .leading, spacing: 14) {
                    sectionTitle("AIM CONTROL", subtitle: "Local BLUESTACKS GEGAFF settings")

                    VStack(spacing: 0) {
                        Toggle(isOn: $aimHeadEnabled) {
                            HStack(spacing: 12) {
                                Image(systemName: "scope")
                                    .foregroundStyle(green)
                                    .frame(width: 40, height: 40)
                                    .background(green.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("AIM HEAD")
                                        .font(.subheadline.bold())
                                    Text("Head aim setting")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.48))
                                }
                            }
                        }
                        .tint(green)
                        .padding(14)

                        Divider().overlay(.white.opacity(0.1))

                        Toggle(isOn: $aimFOVEnabled) {
                            HStack(spacing: 12) {
                                Image(systemName: "viewfinder")
                                    .foregroundStyle(green)
                                    .frame(width: 40, height: 40)
                                    .background(green.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("AIM FOV")
                                        .font(.subheadline.bold())
                                    Text("Field of view setting")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.48))
                                }
                            }
                        }
                        .tint(green)
                        .padding(14)
                    }
                    .background(Color.white.opacity(0.055))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                Text("Important: iOS support let this app inject touches into Free Fire or apply external X/Y sensitivity directly. Use these values as notes when adjusting the game's own settings.")
                    .font(.footnote).foregroundStyle(.white.opacity(0.52)).padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 14))
            }.padding(16)
        }
    }

    private var sensitivity: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                sectionTitle("SENSITIVITY LAB", subtitle: "Independent X and Y values • 0–200")
                axisCard(title: "X-AXIS SENSITIVITY", subtitle: "Horizontal movement", value: $sensitivityX, icon: "arrow.left.and.right")
                axisCard(title: "Y-AXIS SENSITIVITY", subtitle: "Vertical movement", value: $sensitivityY, icon: "arrow.up.and.down")

                VStack(alignment: .leading, spacing: 12) {
                    Text("TOUCH TEST PAD").font(.caption.bold()).tracking(1.2).foregroundStyle(green)
                    Text("Drag your finger here to test and preview movement. This test stays inside BLUESTACKS GEGAFF.")
                        .font(.footnote).foregroundStyle(.white.opacity(0.55))
                    GeometryReader { geo in
                        ZStack {
                            RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.28))
                            Path { path in
                                for i in 1..<4 {
                                    let x = geo.size.width * CGFloat(i) / 4
                                    let y = geo.size.height * CGFloat(i) / 4
                                    path.move(to: CGPoint(x: x, y: 0)); path.addLine(to: CGPoint(x: x, y: geo.size.height))
                                    path.move(to: CGPoint(x: 0, y: y)); path.addLine(to: CGPoint(x: geo.size.width, y: y))
                                }
                            }.stroke(.white.opacity(0.09), lineWidth: 1)
                            Circle().stroke(green.opacity(0.7), lineWidth: 1).frame(width: 110, height: 110)
                            if let point = touchPoint {
                                Circle().fill(green).frame(width: 13, height: 13).position(point)
                            } else {
                                Text("TOUCH & DRAG").font(.caption2.bold()).tracking(1.5).foregroundStyle(.white.opacity(0.35))
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                touchPoint = CGPoint(x: min(max(0, value.location.x), geo.size.width), y: min(max(0, value.location.y), geo.size.height))
                                touchDistance = Double(hypot(value.translation.width, value.translation.height))
                            }
                            .onEnded { _ in touchPoint = nil })
                    }.frame(height: 190)
                    Text("Finger movement preview: \(Int(touchDistance)) pt").font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.5))
                }.padding(16).background(Color.white.opacity(0.055)).clipShape(RoundedRectangle(cornerRadius: 20))

                Button { saveAll() } label: { Label("Save Sensitivity", systemImage: "checkmark.circle.fill").frame(maxWidth: .infinity).padding() }
                    .font(.headline).background(green).foregroundStyle(.black).clipShape(RoundedRectangle(cornerRadius: 15))
            }.padding(16)
        }
    }

    private var editor: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("HUD EDITOR", subtitle: "Drag markers to arrange your layout")
                Text("Preview only — positions are saved in BLUESTACKS GEGAFF and are not injected into Free Fire.")
                    .font(.footnote).foregroundStyle(.white.opacity(0.55))
                GeometryReader { geo in
                    ZStack {
                        RoundedRectangle(cornerRadius: 22).fill(
                            LinearGradient(colors: [Color(red: 0.10, green: 0.16, blue: 0.20), Color(red: 0.04, green: 0.07, blue: 0.11)], startPoint: .top, endPoint: .bottom)
                        )
                        VStack {
                            HStack { Text("FREE FIRE HUD PREVIEW").font(.system(size: 9, weight: .black)).tracking(1.4); Spacer(); Image(systemName: "eye") }
                            Spacer()
                            HStack { Text("MOVE").font(.system(size: 8, weight: .bold)); Spacer(); Text("AIM").font(.system(size: 8, weight: .bold)) }
                        }.foregroundStyle(.white.opacity(0.35)).padding(14)
                        ForEach(hudButtons) { item in
                            hudMarker(item)
                                .position(x: geo.size.width * CGFloat(item.x), y: geo.size.height * CGFloat(item.y))
                                .gesture(DragGesture().onChanged { v in
                                    updateButton(item.id, x: min(max(0.06, item.x + Double(v.translation.width / geo.size.width)), 0.94), y: min(max(0.12, item.y + Double(v.translation.height / geo.size.height)), 0.88))
                                })
                                .onTapGesture { selectedButton = item.id }
                        }
                    }.clipShape(RoundedRectangle(cornerRadius: 22))
                }.frame(height: 360)

                VStack(alignment: .leading, spacing: 12) {
                    Text("SELECTED CONTROL").font(.caption.bold()).tracking(1.2).foregroundStyle(green)
                    HStack {
                        ForEach(hudButtons) { item in
                            Button { selectedButton = item.id } label: {
                                Text(item.title).font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 8)
                                    .background(selectedButton == item.id ? green : Color.white.opacity(0.09))
                                    .foregroundStyle(selectedButton == item.id ? .black : .white).clipShape(Capsule())
                            }
                        }
                    }
                    if let current = hudButtons.first(where: { $0.id == selectedButton }) {
                        HStack {
                            Text("Button size").font(.subheadline)
                            Slider(value: Binding(get: { current.size }, set: { updateSize(current.id, size: $0) }), in: 34...76).tint(green)
                            Text("\(Int(current.size))").font(.caption.monospacedDigit())
                        }
                    }
                }.padding(16).background(Color.white.opacity(0.055)).clipShape(RoundedRectangle(cornerRadius: 18))

                Button { saveAll() } label: { Label("Save HUD Layout", systemImage: "square.and.arrow.down").frame(maxWidth: .infinity).padding() }
                    .font(.headline).background(green).foregroundStyle(.black).clipShape(RoundedRectangle(cornerRadius: 15))
            }.padding(16)
        }
    }

    private var profilesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("PROFILES", subtitle: "Choose a starting point for your setup")
            ForEach(profiles, id: \.self) { profile in
                Button {
                    activeProfile = profile
                    switch profile {
                    case "Precise Aim": sensitivityX = 75; sensitivityY = 65
                    case "Fast Drag": sensitivityX = 165; sensitivityY = 145
                    default: sensitivityX = 100; sensitivityY = 100
                    }
                    saveAll()
                } label: {
                    HStack {
                        Image(systemName: "target").foregroundStyle(green).frame(width: 42, height: 42).background(green.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading) {
                            Text(profile).font(.headline).foregroundStyle(.white)
                            Text(profile == activeProfile ? "Currently selected" : "Tap to load preset").font(.caption).foregroundStyle(.white.opacity(0.5))
                        }
                        Spacer()
                        if profile == activeProfile { Image(systemName: "checkmark.circle.fill").foregroundStyle(green) }
                    }.padding(14).background(Color.white.opacity(0.055)).clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            Spacer()
            Button { saveAll() } label: { Label("Save Current Profile", systemImage: "checkmark").frame(maxWidth: .infinity).padding() }
                .font(.headline).background(green).foregroundStyle(.black).clipShape(RoundedRectangle(cornerRadius: 15))
        }.padding(16)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            tabButton("Home", icon: "house.fill", index: 0)
            tabButton("HUD", icon: "square.dashed", index: 1)
            tabButton("X / Y", icon: "slider.horizontal.3", index: 2)
            tabButton("Profiles", icon: "square.stack.3d.up.fill", index: 3)
        }.padding(.top, 10).padding(.bottom, 6).background(Color.black.opacity(0.35))
    }

    private func tabButton(_ title: String, icon: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .bold))
            }.foregroundStyle(selectedTab == index ? green : .white.opacity(0.42)).frame(maxWidth: .infinity)
        }
    }

    private func metricCard(title: String, value: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(green)
            Text(title).font(.caption.bold()).foregroundStyle(.white.opacity(0.5))
            Text("\(value)").font(.system(size: 27, weight: .bold, design: .rounded))
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(Color.white.opacity(0.055)).clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func axisCard(title: String, subtitle: String, value: Binding<Double>, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: icon).foregroundStyle(green)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.caption.bold()).tracking(1)
                    Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.48))
                }
                Spacer()
                Text("\(Int(value.wrappedValue))").font(.system(size: 25, weight: .bold, design: .rounded)).foregroundStyle(green).monospacedDigit()
            }
            Slider(value: value, in: 0...200, step: 1).tint(green)
            HStack { Text("0"); Spacer(); Text("100"); Spacer(); Text("200") }.font(.caption2.monospacedDigit()).foregroundStyle(.white.opacity(0.4))
        }.padding(17).background(Color.white.opacity(0.055)).clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 18, weight: .black, design: .rounded)).tracking(1)
            Text(subtitle).font(.subheadline).foregroundStyle(.white.opacity(0.48))
        }
    }

    private func toolRow(_ title: String, detail: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundStyle(green).frame(width: 42, height: 42).background(green.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.subheadline.bold()).foregroundStyle(.white)
                    Text(detail).font(.caption).foregroundStyle(.white.opacity(0.48))
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.white.opacity(0.3))
            }.padding(12).background(Color.white.opacity(0.045)).clipShape(RoundedRectangle(cornerRadius: 15))
        }
    }

    private func hudMarker(_ item: HUDButton) -> some View {
        ZStack {
            Circle().fill(item.id == selectedButton ? green : Color.black.opacity(0.72))
            Circle().stroke(item.id == selectedButton ? Color.white : green.opacity(0.75), lineWidth: 1.5)
            Text(item.title).font(.system(size: 10, weight: .black)).foregroundStyle(item.id == selectedButton ? .black : .white)
        }.frame(width: CGFloat(item.size), height: CGFloat(item.size)).shadow(color: green.opacity(0.15), radius: 8)
    }

    private func updateButton(_ id: String, x: Double, y: Double) {
        guard let index = hudButtons.firstIndex(where: { $0.id == id }) else { return }
        hudButtons[index].x = x
        hudButtons[index].y = y
    }

    private func updateSize(_ id: String, size: Double) {
        guard let index = hudButtons.firstIndex(where: { $0.id == id }) else { return }
        hudButtons[index].size = size
    }

    private func loadHUD() {
        if let data = UserDefaults.standard.data(forKey: "hudButtons"),
           let saved = try? JSONDecoder().decode([HUDButton].self, from: data) {
            hudButtons = saved
        } else {
            hudButtons = [
                HUDButton(id: "move", title: "MOVE", x: 0.18, y: 0.72, size: 66),
                HUDButton(id: "aim", title: "AIM", x: 0.78, y: 0.34, size: 48),
                HUDButton(id: "fire", title: "FIRE", x: 0.88, y: 0.65, size: 58),
                HUDButton(id: "jump", title: "JUMP", x: 0.70, y: 0.78, size: 42),
                HUDButton(id: "crouch", title: "CROUCH", x: 0.57, y: 0.82, size: 42)
            ]
        }
    }

    private func saveAll() {
        if let data = try? JSONEncoder().encode(hudButtons) {
            UserDefaults.standard.set(data, forKey: "hudButtons")
        }
        showSaved = true
    }
}
