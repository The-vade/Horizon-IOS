import SwiftUI

struct LauncherView: View {
    @State private var selectedTab: LauncherTab = .play
    @State private var selectedVersion = "26.4.1"
    @State private var showControls = false
    @State private var showInstallNotice = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.055, green: 0.075, blue: 0.11), Color(red: 0.10, green: 0.13, blue: 0.18)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Spacer(minLength: 28)

                switch selectedTab {
                case .play:
                    playPanel
                case .versions:
                    versionsPanel
                case .settings:
                    settingsPanel
                }

                Spacer(minLength: 24)
                tabBar
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $showControls) {
            TouchControlsPreview()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .alert("Engine integration is not ready", isPresented: $showInstallNotice) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This build is only the launcher prototype. Horizon engine and game installation are not connected yet.")
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("HORIZON")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.cyan)
                Text("Java Edition · iOS")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Image(systemName: "person.crop.circle")
                .font(.system(size: 27, weight: .light))
                .foregroundStyle(.white.opacity(0.8))
                .accessibilityLabel("Account")
        }
    }

    private var playPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your worlds.\nYour controls.")
                    .font(.system(size: 35, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("A native iOS launcher for the Horizon engine.")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.58))
            }

            HStack(spacing: 12) {
                Label("Selected version", systemImage: "cube.transparent")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.65))
                Spacer()
                Text(selectedVersion)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
            }
            .padding(16)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))

            Button {
                showInstallNotice = true
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Launch")
                    Spacer()
                    Text("ENGINE NOT CONNECTED")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                        .opacity(0.65)
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color.black.opacity(0.85))
                .padding(18)
                .background(Color.cyan, in: RoundedRectangle(cornerRadius: 16))
            }

            Button {
                showControls = true
            } label: {
                Label("Preview touch controls", systemImage: "gamecontroller")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private var versionsPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Game version")
                .font(.system(size: 29, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Version selection UI. Official metadata and download/install support will be implemented in a later milestone.")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.58))
            ForEach(["26.4.1", "26.3", "26.2"], id: \.self) { version in
                Button {
                    selectedVersion = version
                } label: {
                    HStack {
                        Text(version)
                        Spacer()
                        if selectedVersion == version {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan)
                        }
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(16)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.system(size: 29, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Button { showControls = true } label: {
                settingsRow("Touch layout", detail: "Preview and configure HUD", icon: "gamecontroller")
            }
            settingsRow("Resource packs", detail: "Java ZIP packs · coming later", icon: "shippingbox")
            settingsRow("Accounts", detail: "Microsoft / Ely.by · coming later", icon: "person.crop.circle")
        }
    }

    private func settingsRow(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 19))
                .foregroundStyle(.cyan)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 12)).foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundStyle(.white.opacity(0.35))
        }
        .padding(16)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(LauncherTab.allCases) { tab in
                Button { selectedTab = tab } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tab.icon)
                        Text(tab.title).font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(selectedTab == tab ? .cyan : .white.opacity(0.45))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
        }
        .padding(.horizontal, 8)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }
}

private enum LauncherTab: String, CaseIterable, Identifiable {
    case play, versions, settings
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .play: return "play.rectangle"
        case .versions: return "square.stack.3d.up"
        case .settings: return "slider.horizontal.3"
        }
    }
}

private struct TouchControlsPreview: View {
    @State private var moveVector = CGSize.zero
    @State private var lookDelta = CGSize.zero
    @State private var activeButtons: Set<String> = []
    @State private var scheme = "Joystick + crosshair"
    @State private var showEditor = false
    @State private var opacity = 0.82
    @State private var buttonSize = 1.0

    private let actions = [
        ("JUMP", "arrow.up", "jump"),
        ("SNEAK", "figure crouching", "sneak"),
        ("SPRINT", "hare.fill", "sprint"),
        ("ATTACK", "hand.raised.fill", "attack"),
        ("USE", "hand.tap.fill", "use"),
        ("INVENTORY", "backpack.fill", "inventory"),
        ("CHAT", "bubble.left.fill", "chat"),
        ("F3", "ant.fill", "debug")
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color(red: 0.035, green: 0.05, blue: 0.075).ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("TOUCH CONTROLS")
                                .font(.system(size: 12, weight: .black)).tracking(2).foregroundStyle(.cyan)
                            Text("Starling-style layout · interactive prototype")
                                .font(.system(size: 10)).foregroundStyle(.white.opacity(0.5))
                        }
                        Spacer()
                        Button { showEditor.toggle() } label: {
                            Label("Edit", systemImage: "slider.horizontal.3")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white).padding(9)
                                .background(.white.opacity(0.1), in: Capsule())
                        }
                    }
                    .padding(.horizontal, 18).padding(.top, 16)

                    if showEditor {
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("Control scheme", selection: $scheme) {
                                Text("Joystick + crosshair").tag("Joystick + crosshair")
                                Text("Joystick + tap").tag("Joystick + tap")
                                Text("D-pad + crosshair").tag("D-pad + crosshair")
                                Text("D-pad + tap").tag("D-pad + tap")
                            }.pickerStyle(.menu).tint(.cyan)
                            HStack {
                                Text("Button size").font(.caption)
                                Slider(value: $buttonSize, in: 0.75...1.3)
                            }
                            HStack {
                                Text("HUD opacity").font(.caption)
                                Slider(value: $opacity, in: 0.35...1)
                            }
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18).padding(.top, 10)
                    }

                    ZStack {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white.opacity(0.025))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.07)))
                        VStack {
                            HStack {
                                Text("SURVIVAL").font(.system(size: 9, weight: .black)).tracking(1.4)
                                Spacer()
                                Text("XYZ  128 / 64 / -32").font(.system(size: 9, design: .monospaced))
                            }
                            .foregroundStyle(.white.opacity(0.35))
                            Spacer()
                            HStack(alignment: .bottom) {
                                joystick
                                Spacer()
                                VStack(alignment: .trailing, spacing: 10) {
                                    HStack(spacing: 7) {
                                        hudButton("JUMP", icon: "arrow.up", id: "jump", diameter: 58)
                                        hudButton("SNEAK", icon: "figure.crouching", id: "sneak", diameter: 48)
                                    }
                                    HStack(spacing: 7) {
                                        hudButton("ATTACK", icon: "hand.raised.fill", id: "attack", diameter: 58)
                                        hudButton("USE", icon: "hand.tap.fill", id: "use", diameter: 58)
                                    }
                                }
                            }
                            HStack(spacing: 5) {
                                ForEach(0..<9) { slot in
                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(slot == 0 ? Color.cyan.opacity(0.28) : .white.opacity(0.08))
                                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(slot == 0 ? .cyan : .white.opacity(0.18), lineWidth: 1))
                                        .frame(height: 27)
                                        .overlay(Text("\(slot + 1)").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.65)))
                                }
                            }
                            .padding(.top, 12)
                        }
                        .padding(12)
                    }
                    .padding(12)
                    .frame(maxHeight: .infinity)

                    HStack(spacing: 8) {
                        statusPill("MOVE", value: String(format: "%.2f, %.2f", moveVector.width, moveVector.height))
                        statusPill("LOOK", value: String(format: "%.0f, %.0f", lookDelta.width, lookDelta.height))
                        statusPill("HELD", value: activeButtons.sorted().joined(separator: ", ").isEmpty ? "—" : activeButtons.sorted().joined(separator: ", "))
                    }
                    .padding(.horizontal, 14).padding(.bottom, 12)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        lookDelta = CGSize(width: value.translation.width, height: value.translation.height)
                    }
                    .onEnded { _ in lookDelta = .zero }
            )
        }
        .preferredColorScheme(.dark)
    }

    private var joystick: some View {
        GeometryReader { geo in
            let side: CGFloat = 126
            ZStack {
                Circle().fill(.white.opacity(0.07))
                Circle().stroke(.white.opacity(0.28), lineWidth: 1.5)
                Circle().fill(.white.opacity(0.10)).frame(width: 76, height: 76)
                Circle().fill(.white.opacity(0.65))
                    .frame(width: 43, height: 43)
                    .offset(x: moveVector.width * 38, y: moveVector.height * 38)
            }
            .frame(width: side, height: side)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .contentShape(Circle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let radius: CGFloat = 42
                    moveVector = CGSize(
                        width: max(-1, min(1, value.translation.width / radius)),
                        height: max(-1, min(1, value.translation.height / radius))
                    )
                }
                .onEnded { _ in moveVector = .zero })
        }
        .frame(width: 132, height: 132)
        .opacity(opacity)
    }

    private func hudButton(_ title: String, icon: String, id: String, diameter: CGFloat) -> some View {
        let held = activeButtons.contains(id)
        return VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 17 * buttonSize, weight: .bold))
            Text(title).font(.system(size: 7 * buttonSize, weight: .black)).tracking(0.5)
        }
        .foregroundStyle(.white)
        .frame(width: diameter * buttonSize, height: diameter * buttonSize)
        .background(held ? Color.cyan.opacity(0.55) : Color.white.opacity(0.13), in: Circle())
        .overlay(Circle().stroke(.white.opacity(held ? 0.65 : 0.22), lineWidth: 1))
        .opacity(opacity)
        .scaleEffect(held ? 0.94 : 1)
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { _ in activeButtons.insert(id) }
            .onEnded { _ in activeButtons.remove(id) })
        .accessibilityLabel(title)
    }

    private func statusPill(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 7, weight: .black)).foregroundStyle(.cyan.opacity(0.8))
            Text(value).font(.system(size: 8, weight: .medium, design: .monospaced)).foregroundStyle(.white.opacity(0.75)).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    LauncherView()
}
