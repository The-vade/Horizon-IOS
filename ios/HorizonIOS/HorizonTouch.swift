import SwiftUI

// Touch layout model adapted from Starling's MIT-licensed
// crates/sunrise-client-render/src/touch/layout.rs.
// Original project: https://github.com/starling-client/starling
// Preserve this attribution when redistributing this adaptation.

enum HorizonTouchMode: String, CaseIterable, Codable, Identifiable, Hashable {
    case crosshair, tap, dpad
    var id: String { rawValue }
    var title: String {
        switch self {
        case .crosshair: return "Joystick + crosshair"
        case .tap: return "Joystick + tap"
        case .dpad: return "D-pad"
        }
    }
}

enum HorizonTouchControl: String, CaseIterable, Codable, Identifiable, Hashable {
    case move, sprint, jump, sneak, attack, use, chat, pause, settings
    case inventory, debug, perspective, offhand, shield
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .move: return "circle.dotted"
        case .sprint: return "hare.fill"
        case .jump: return "arrow.up"
        case .sneak: return "figure.crouching"
        case .attack: return "hand.raised.fill"
        case .use: return "hand.tap.fill"
        case .chat: return "bubble.left.fill"
        case .pause: return "pause.fill"
        case .settings: return "gearshape.fill"
        case .inventory: return "backpack.fill"
        case .debug: return "ant.fill"
        case .perspective: return "view.3d"
        case .offhand: return "arrow.left.arrow.right"
        case .shield: return "shield.fill"
        }
    }
}

struct HorizonTouchPlacement: Codable, Equatable {
    var x: Double
    var y: Double
    var size: Double
    var opacity: Double

    static func standard(_ control: HorizonTouchControl) -> Self {
        let p: (Double, Double, Double)
        switch control {
        case .move: p = (0.14, 0.76, 0.30)
        case .sprint: p = (0.69, 0.78, 0.10)
        case .jump: p = (0.91, 0.76, 0.15)
        case .sneak: p = (0.80, 0.87, 0.12)
        case .attack: p = (0.79, 0.62, 0.15)
        case .use: p = (0.92, 0.49, 0.15)
        case .chat: p = (0.43, 0.06, 0.07)
        case .pause: p = (0.50, 0.06, 0.07)
        case .settings: p = (0.57, 0.06, 0.07)
        case .inventory: p = (0.72, 0.94, 0.08)
        case .debug: p = (0.36, 0.06, 0.07)
        case .perspective: p = (0.64, 0.06, 0.07)
        case .offhand: p = (0.81, 0.95, 0.07)
        case .shield: p = (0.92, 0.34, 0.12)
        }
        return .init(x: p.0, y: p.1, size: p.2, opacity: 0.68)
    }

    mutating func sanitize() {
        x = x.isFinite ? min(0.98, max(0.02, x)) : 0.5
        y = y.isFinite ? min(0.98, max(0.02, y)) : 0.5
        size = size.isFinite ? min(0.42, max(0.045, size)) : 0.14
        opacity = opacity.isFinite ? min(1, max(0, opacity)) : 0.68
    }
}

struct HorizonTouchSettings: Codable {
    var mode: HorizonTouchMode = .crosshair
    var leftHanded = false
    var dynamicJoystick = false
    var sprintToggle = false
    var showSprint = true
    var showOffhand = false
    var showShield = true
    var sensitivity = 1.0
    var buttonScale = 1.0
    var circleSize = 32.0
    var placements: [HorizonTouchControl: HorizonTouchPlacement] =
        Dictionary(uniqueKeysWithValues: HorizonTouchControl.allCases.map { ($0, .standard($0)) })

    static let storageKey = "horizon.touch.settings.v1"

    static func load() -> Self {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let value = try? JSONDecoder().decode(Self.self, from: data) else { return .init() }
        var result = value
        result.sanitize()
        return result
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
    }

    mutating func sanitize() {
        sensitivity = sensitivity.isFinite ? min(3, max(0.1, sensitivity)) : 1
        buttonScale = buttonScale.isFinite ? min(2, max(0.5, buttonScale)) : 1
        circleSize = circleSize.isFinite ? min(64, max(16, circleSize)) : 32
        for control in HorizonTouchControl.allCases {
            var placement = placements[control] ?? .standard(control)
            placement.sanitize()
            placements[control] = placement
        }
    }

    func isVisible(_ control: HorizonTouchControl) -> Bool {
        switch control {
        case .move, .jump, .sneak, .chat, .pause, .settings, .inventory, .debug, .perspective: return true
        case .sprint: return showSprint && mode != .dpad
        case .attack, .use: return mode == .crosshair
        case .offhand: return showOffhand
        case .shield: return showShield && mode == .tap
        }
    }

    func position(for control: HorizonTouchControl) -> CGPoint {
        let p = placements[control] ?? .standard(control)
        return CGPoint(x: leftHanded ? 1 - p.x : p.x, y: p.y)
    }
}

struct HorizonTouchView: View {
    @State private var settings = HorizonTouchSettings.load()
    @State private var held: Set<HorizonTouchControl> = []
    @State private var moveVector = CGSize.zero
    @State private var cameraDelta = CGSize.zero
    @State private var selectedSlot = 0
    @State private var editing = false
    @State private var selectedControl: HorizonTouchControl = .jump
    @State private var dragOrigins: [HorizonTouchControl: CGPoint] = [:]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color(red: 0.025, green: 0.035, blue: 0.055).ignoresSafeArea()
                cameraSurface
                ForEach(HorizonTouchControl.allCases) { control in
                    if settings.isVisible(control) {
                        controlView(control, in: proxy.size)
                    }
                }
                VStack {
                    HStack {
                        Text("HORIZON TOUCH").font(.system(size: 11, weight: .black)).tracking(1.8)
                        Spacer()
                        Button(editing ? "Done" : "Edit") { editing.toggle() }
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(.black.opacity(0.45), in: Capsule())
                    }
                    .foregroundStyle(.white.opacity(0.85))
                    Spacer()
                    hotbar
                }
                .padding(14)
                if editing { editorPanel(size: proxy.size) }
            }
            .onChange(of: settings.mode) { _ in persist() }
            .onChange(of: settings.leftHanded) { _ in persist() }
        }
        .preferredColorScheme(.dark)
    }

    private var cameraSurface: some View {
        GeometryReader { geo in
            Rectangle().fill(.clear).contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        cameraDelta = CGSize(width: value.translation.width * settings.sensitivity,
                                             height: value.translation.height * settings.sensitivity)
                    }
                    .onEnded { _ in cameraDelta = .zero })
        }
    }

    private var hotbar: some View {
        HStack(spacing: 4) {
            ForEach(0..<9, id: \.self) { slot in
                Button { selectedSlot = slot } label: {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(selectedSlot == slot ? Color.white.opacity(0.25) : Color.black.opacity(0.35))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(selectedSlot == slot ? .white : .white.opacity(0.35), lineWidth: selectedSlot == slot ? 2 : 1))
                        .overlay(Text("\(slot + 1)").font(.system(size: 9, weight: .bold)).foregroundStyle(.white))
                        .frame(height: 32)
                }.buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 300)
    }

    @ViewBuilder
    private func controlView(_ control: HorizonTouchControl, in size: CGSize) -> some View {
        let point = settings.position(for: control)
        let placement = settings.placements[control] ?? .standard(control)
        let diameter = CGFloat(placement.size * size.height * settings.buttonScale)
        let active = held.contains(control)
        Group {
            if control == .move {
                settings.mode == .dpad ? dpadControl(diameter: max(82, diameter)) : movementControl(diameter: max(72, diameter))
            } else {
                VStack(spacing: 3) {
                    Image(systemName: control.symbol).font(.system(size: max(12, diameter * 0.27), weight: .semibold))
                    if diameter > 45 {
                        Text(control.title.uppercased()).font(.system(size: max(6, diameter * 0.12), weight: .black))
                    }
                }
                .foregroundStyle(.white)
                .frame(width: diameter, height: diameter)
                .background(active ? Color.cyan.opacity(0.55) : Color.black.opacity(0.38), in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.55), lineWidth: 1))
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { _ in held.insert(control) }
                    .onEnded { _ in held.remove(control) })
            }
        }
        .opacity(placement.opacity)
        .position(x: point.x * size.width, y: point.y * size.height)
        .simultaneousGesture(DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard editing else { return }
                var p = settings.placements[control] ?? .standard(control)
                let origin = dragOrigins[control] ?? CGPoint(x: point.x * size.width, y: point.y * size.height)
                dragOrigins[control] = origin
                p.x = min(0.98, max(0.02, (origin.x + value.translation.width) / size.width))
                p.y = min(0.98, max(0.02, (origin.y + value.translation.height) / size.height))
                settings.placements[control] = p
            }
            .onEnded { _ in if editing { dragOrigins.removeValue(forKey: control); persist() } },
            including: editing ? .all : .none)
        .overlay(alignment: .top) {
            if editing {
                Text(control.title).font(.system(size: 8, weight: .bold))
                    .padding(3).background(.black.opacity(0.75), in: Capsule()).offset(y: -diameter / 2 - 13)
            }
        }
    }

    private func dpadControl(diameter: CGFloat) -> some View {
        let cell = diameter * 0.32
        return VStack(spacing: 3) {
            dpadArrow("chevron.up", vector: CGSize(width: 0, height: -1), size: cell)
            HStack(spacing: 3) {
                dpadArrow("chevron.left", vector: CGSize(width: -1, height: 0), size: cell)
                RoundedRectangle(cornerRadius: 7).fill(.white.opacity(0.13)).frame(width: cell, height: cell)
                dpadArrow("chevron.right", vector: CGSize(width: 1, height: 0), size: cell)
            }
            dpadArrow("chevron.down", vector: CGSize(width: 0, height: 1), size: cell)
        }
        .padding(5)
        .background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 16))
    }

    private func dpadArrow(_ symbol: String, vector: CGSize, size: CGFloat) -> some View {
        Image(systemName: symbol).font(.system(size: 13, weight: .black))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(.white.opacity(held.contains(.move) ? 0.3 : 0.13), in: RoundedRectangle(cornerRadius: 7))
            .onLongPressGesture(minimumDuration: 0, pressing: { pressing in
                if pressing {
                    held.insert(.move)
                    moveVector = vector
                } else {
                    held.remove(.move)
                    moveVector = .zero
                }
            }, perform: {})
    }

    private func movementControl(diameter: CGFloat) -> some View {
        ZStack {
            Circle().fill(.black.opacity(0.32))
            Circle().stroke(.white.opacity(0.55), lineWidth: 1.5)
            Circle().fill(.white.opacity(0.12)).frame(width: diameter * 0.58, height: diameter * 0.58)
            Circle().fill(.white.opacity(0.78)).frame(width: diameter * 0.31, height: diameter * 0.31)
                .offset(x: moveVector.width * diameter * 0.28, y: moveVector.height * diameter * 0.28)
        }
        .frame(width: diameter, height: diameter)
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { value in
                let r = max(1, diameter * 0.34)
                moveVector = CGSize(width: max(-1, min(1, value.translation.width / r)),
                                    height: max(-1, min(1, value.translation.height / r)))
            }
            .onEnded { _ in moveVector = .zero })
    }

    private func editorPanel(size: CGSize) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("LAYOUT EDITOR").font(.system(size: 10, weight: .black)).tracking(1.2)
                Spacer()
                Button("Reset") { settings = HorizonTouchSettings(); persist() }
                    .font(.system(size: 10, weight: .bold))
            }
            Picker("Scheme", selection: $settings.mode) {
                ForEach(HorizonTouchMode.allCases) { mode in Text(mode.title).tag(mode) }
            }.pickerStyle(.menu)
            Toggle("Left-handed layout", isOn: $settings.leftHanded)
            Toggle("Dynamic joystick", isOn: $settings.dynamicJoystick)
            Toggle("Sprint button", isOn: $settings.showSprint)
            HStack { Text("Sensitivity"); Slider(value: $settings.sensitivity, in: 0.1...3) }
            HStack { Text("Button scale"); Slider(value: $settings.buttonScale, in: 0.5...2) }
            Picker("Edit control", selection: $selectedControl) {
                ForEach(HorizonTouchControl.allCases) { c in Text(c.title).tag(c) }
            }.pickerStyle(.menu)
            HStack {
                Text("Size")
                Slider(value: placementBinding(\.size), in: 0.045...0.42)
            }
            HStack {
                Text("Opacity")
                Slider(value: placementBinding(\.opacity), in: 0...1)
            }
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(.white)
        .padding(13)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(14)
        .frame(maxWidth: 390)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onChange(of: settings.sensitivity) { _ in persist() }
        .onChange(of: settings.buttonScale) { _ in persist() }
        .onChange(of: selectedControl) { _ in }
    }

    private func placementBinding(_ keyPath: WritableKeyPath<HorizonTouchPlacement, Double>) -> Binding<Double> {
        Binding(
            get: { (settings.placements[selectedControl] ?? .standard(selectedControl))[keyPath: keyPath] },
            set: { value in
                var p = settings.placements[selectedControl] ?? .standard(selectedControl)
                p[keyPath: keyPath] = value
                settings.placements[selectedControl] = p
                persist()
            }
        )
    }

    private func persist() {
        settings.sanitize()
        settings.save()
    }
}
