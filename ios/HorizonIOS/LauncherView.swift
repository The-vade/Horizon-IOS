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
    @State private var move = CGSize.zero
    @State private var look = CGSize.zero
    @State private var held: Set<String> = []
    @State private var selectedSlot = 0
    @State private var editing = false
    @State private var fixedJoystick = true
    @State private var sensitivity = 1.0
    @State private var buttonScale = 1.0
    @State private var hudOpacity = 0.88

    private let slots = Array(0..<9)

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 0.025, green: 0.035, blue: 0.055).ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    if editing { editor }
                    ZStack {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color.white.opacity(0.025))
                            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08)))
                        VStack {
                            HStack {
                                Text("HORIZON HUD").font(.system(size: 10, weight: .black)).tracking(1.8)
                                Spacer()
                                Text("PREVIEW").font(.system(size: 9, weight: .bold)).tracking(1.2)
                            }
                            .foregroundStyle(.white.opacity(0.35))
                            Spacer(minLength: 8)
                            HStack(alignment: .bottom, spacing: 12) {
                                movementPad
                                Spacer(minLength: 0)
                                actionCluster
                            }
                            HStack(spacing: 5) {
                                ForEach(slots, id: \.self) { slot in
                                    Button { selectedSlot = slot } label: {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(selectedSlot == slot ? Color.cyan.opacity(0.28) : .white.opacity(0.07))
                                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(selectedSlot == slot ? .cyan : .white.opacity(0.18), lineWidth: selectedSlot == slot ? 1.5 : 1))
                                            .overlay(Text("\(slot + 1)").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.8)))
                                            .frame(height: 31)
                                    }.buttonStyle(.plain)
                                }
                            }
                            .padding(.top, 16)
                        }
                        .padding(14)
                    }
                    .padding(12)
                    .frame(maxHeight: .infinity)
                    HStack(spacing: 8) {
                        readout("MOVE", String(format: "%.2f / %.2f", move.width, move.height))
                        readout("LOOK", String(format: "%.0f / %.0f", look.width, look.height))
                        readout("INPUT", held.sorted().joined(separator: ", ").isEmpty ? "IDLE" : held.sorted().joined(separator: ", "))
                    }.padding(.horizontal, 12).padding(.bottom, 12)
                }
            }
            .contentShape(Rectangle())
            .simultaneousGesture(DragGesture(minimumDistance: 5)
                .onChanged { value in
                    look = CGSize(width: value.translation.width * sensitivity, height: value.translation.height * sensitivity)
                }
                .onEnded { _ in look = .zero })
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("TOUCH LAB").font(.system(size: 13, weight: .black)).tracking(2.2).foregroundStyle(.cyan)
                Text("Custom Horizon control system").font(.system(size: 10)).foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            Button { editing.toggle() } label: {
                Label(editing ? "Done" : "Customize", systemImage: editing ? "checkmark" : "slider.horizontal.3")
                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 9)
                    .background(.white.opacity(0.09), in: Capsule())
            }
        }.padding(.horizontal, 18).padding(.top, 16)
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 9) {
            Toggle("Fixed joystick", isOn: $fixedJoystick).tint(.cyan)
            HStack {
                Text("Camera sensitivity")
                Slider(value: $sensitivity, in: 0.3...2.5)
            }
            HStack {
                Text("Button scale")
                Slider(value: $buttonScale, in: 0.7...1.35)
            }
            HStack {
                Text("HUD opacity")
                Slider(value: $hudOpacity, in: 0.3...1)
            }
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(.white.opacity(0.85))
        .padding(13)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 14).padding(.top, 12)
    }

    private var movementPad: some View {
        GeometryReader { proxy in
            let side: CGFloat = 118
            ZStack {
                Circle().fill(.white.opacity(0.055))
                Circle().stroke(.white.opacity(0.22), lineWidth: 1.3)
                Circle().fill(.white.opacity(0.07)).frame(width: 76, height: 76)
                Circle().fill(.white.opacity(0.78)).frame(width: 39, height: 39)
                    .offset(x: move.width * 34, y: move.height * 34)
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            .contentShape(Circle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let radius: CGFloat = 40
                    move = CGSize(width: max(-1, min(1, value.translation.width / radius)),
                                  height: max(-1, min(1, value.translation.height / radius)))
                }
                .onEnded { _ in move = .zero })
        }
        .frame(width: 124, height: 124)
        .opacity(hudOpacity)
    }

    private var actionCluster: some View {
        VStack(alignment: .trailing, spacing: 9) {
            HStack(spacing: 8) {
                actionButton("JUMP", symbol: "arrow.up", id: "JUMP", size: 57)
                actionButton("SNEAK", symbol: "figure.crouching", id: "SNEAK", size: 48)
            }
            HStack(spacing: 8) {
                actionButton("ATTACK", symbol: "hand.raised.fill", id: "ATTACK", size: 57)
                actionButton("USE", symbol: "hand.tap.fill", id: "USE", size: 57)
            }
            HStack(spacing: 8) {
                actionButton("SPRINT", symbol: "hare.fill", id: "SPRINT", size: 43)
                actionButton("INV", symbol: "backpack.fill", id: "INVENTORY", size: 43)
            }
        }
    }

    private func actionButton(_ title: String, symbol: String, id: String, size: CGFloat) -> some View {
        let active = held.contains(id)
        return VStack(spacing: 3) {
            Image(systemName: symbol).font(.system(size: 16 * buttonScale, weight: .bold))
            Text(title).font(.system(size: 7 * buttonScale, weight: .black)).tracking(0.4)
        }
        .foregroundStyle(.white)
        .frame(width: size * buttonScale, height: size * buttonScale)
        .background(active ? Color.cyan.opacity(0.52) : Color.white.opacity(0.12), in: Circle())
        .overlay(Circle().stroke(.white.opacity(active ? 0.72 : 0.2), lineWidth: 1))
        .opacity(hudOpacity)
        .scaleEffect(active ? 0.94 : 1)
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { _ in held.insert(id) }
            .onEnded { _ in held.remove(id) })
    }

    private func readout(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 7, weight: .black)).foregroundStyle(.cyan)
            Text(value).font(.system(size: 8, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.72)).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8).background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    LauncherView()
}
