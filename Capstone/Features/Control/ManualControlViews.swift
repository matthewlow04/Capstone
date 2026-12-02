import SwiftUI

struct ManualDetectionPanel: View {
    let caption: String
    let title: String
    let position: String
    let confidence: String
    let isLogged: Bool
    let onLog: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space2) {
            HStack {
                Text(caption)
                    .typography(.caption)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)

                Spacer(minLength: DesignSystem.Spacing.space2)

                Button(action: onLog) {
                    Text(isLogged ? "Logged" : "Log")
                        .font(.custom("DMSans-SemiBold", size: 14, relativeTo: .subheadline))
                        .padding(.horizontal, 17)
                        .frame(minHeight: 40)
                        .glassSurface(in: Capsule())
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isLogged ? "Edit detection log" : "Log detection")
            }

            HStack(spacing: DesignSystem.Spacing.space3) {
                Image("Manual/Detection")
                    .background(DesignSystem.Colors.mapWater)
                    .clipShape(.rect(cornerRadius: 16))
                    .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(DesignSystem.Colors.glassStroke) }
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: DesignSystem.Spacing.space1) {
                    Text(title)
                        .typography(.headline)
                        .frame(minHeight: 22)
                    Text(position)
                        .typography(.label)
                        .foregroundStyle(DesignSystem.Colors.inkMuted)
                        .frame(minHeight: 18)
                    Text(confidence)
                        .typography(.label)
                        .foregroundStyle(DesignSystem.Colors.warning)
                        .frame(minHeight: 18)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(13)
        .glassSurface(in: RoundedRectangle(cornerRadius: 24))
    }
}

struct ManualJoystick: View {
    let isConnected: Bool
    let onSteer: (Double, Double) -> Void
    let onStop: () -> Void

    private let diameter: CGFloat = 250
    private let artworkDiameter: CGFloat = 168
    private var artworkScale: CGFloat { diameter / artworkDiameter }
    private var travelRadius: CGFloat { 50 * artworkScale }
    @GestureState private var isDragging = false
    @GestureState(resetTransaction: Transaction(animation: .easeOut(duration: 0.16)))
    private var displacement = CGSize.zero

    var body: some View {
        ZStack {
            Image("Manual/Ring")

            Image("Manual/Up").offset(y: -66)
            Image("Manual/Down").offset(y: 66)
            Image("Manual/Left").offset(x: -66)
            Image("Manual/Right").offset(x: 66)

            Image("Manual/Knob")
                .offset(
                    x: displacement.width / artworkScale,
                    y: 8 + displacement.height / artworkScale
                )
        }
        .frame(width: artworkDiameter, height: artworkDiameter)
        .scaleEffect(artworkScale)
        .frame(width: diameter, height: diameter)
        .glassSurface(in: Circle())
        .contentShape(.circle)
        .highPriorityGesture(
            DragGesture(minimumDistance: 0)
                .updating($displacement) { drag, displacement, _ in
                    displacement = clampedDisplacement(drag.translation)
                }
                .updating($isDragging) { _, isDragging, _ in isDragging = true }
                .onChanged { drag in
                    guard isConnected else { return }
                    let movement = clampedDisplacement(drag.translation)
                    onSteer(Double(movement.width / travelRadius), Double(-movement.height / travelRadius))
                }
                .onEnded { _ in onStop() }
        )
        .onChange(of: isDragging) { _, dragging in
            if !dragging { onStop() }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Steering joystick")
        .accessibilityHint(isConnected ? "Hold and drag to steer" : "Connect the Raspberry Pi to steer")
        .accessibilityIdentifier("manual-joystick")
    }

    private func clampedDisplacement(_ movement: CGSize) -> CGSize {
        let distance = hypot(movement.width, movement.height)
        let scale = distance > travelRadius ? travelRadius / distance : 1
        return CGSize(width: movement.width * scale, height: movement.height * scale)
    }
}
