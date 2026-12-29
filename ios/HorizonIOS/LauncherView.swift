import SwiftUI

struct LauncherView: View {
    @State private var selectedTab: LauncherTab = .play
    @State private var selectedVersion = "26.3"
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
                Text("Your worlds.
Your controls.")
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
            ForEach(["26.3", "26.2", "Latest release"], id: \.self) { version in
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
    @State private var buttonScale = 1.0

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.13).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("TOUCH HUD PREVIEW")
                    .font(.system(size: 12, weight: .black))
                    .tracking(2)
                    .foregroundStyle(.cyan)
                HStack {
                    ZStack {
                        Circle().fill(.white.opacity(0.10)).frame(width: 124, height: 124)
                        Circle().stroke(.white.opacity(0.28), lineWidth: 2).frame(width: 124, height: 124)
                        Circle().fill(.white.opacity(0.28)).frame(width: 48, height: 48)
                    }
                    Spacer()
                    VStack(spacing: 10) {
                        hudButton("arrow.up", label: "JUMP")
                        HStack(spacing: 10) {
                            hudButton("figure crouching", label: "SNEAK")
                            hudButton("hand.tap", label: "USE")
                        }
                    }
                }
                Text("Visual prototype — buttons are not connected to game input yet.")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.45))
            }
            .padding(24)
        }
    }

    private func hudButton(_ icon: String, label: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 18, weight: .bold))
            Text(label).font(.system(size: 8, weight: .black)).tracking(0.8)
        }
        .foregroundStyle(.white)
        .frame(width: 66, height: 66)
        .background(.white.opacity(0.13), in: Circle())
        .overlay(Circle().stroke(.white.opacity(0.22), lineWidth: 1))
    }
}

#Preview {
    LauncherView()
}
