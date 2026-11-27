import SwiftUI

struct ControlView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var metricLineHeight: CGFloat = 36
    @ScaledMetric(relativeTo: .caption) private var feedHeight: CGFloat = 160
    @State private var viewModel = ControlViewModel()

    private let spacing: CGFloat = 10
    private let cardShape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                header
                modeStrip
                telemetry
                Button {
                    viewModel.showsCamera = true
                } label: {
                    cameraCard(height: feedHeight, showsDelay: true)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(viewModel.cameraName)
                .accessibilityHint("Opens the camera preview")
                alerts
                actions
            }
            .padding(.horizontal, DesignSystem.Spacing.space4)
            .padding(.top, 5)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .foregroundStyle(DesignSystem.Colors.ink)
        .alert(viewModel.messageTitle, isPresented: $viewModel.showsMessage) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.messageBody)
        }
        .fullScreenCover(isPresented: $viewModel.showsCamera) {
            cameraPreview
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: DesignSystem.Spacing.space2) {
            VStack(alignment: .leading, spacing: 0) {
                Text(viewModel.boatID)
                    .typography(.caption)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
                    .frame(minHeight: 16)
                Text(viewModel.missionName)
                    .typography(.headline)
                    .frame(minHeight: 22)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 11)
            .controlGlass(in: RoundedRectangle(cornerRadius: 16))
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)
            statusChip(viewModel.operatingStatus)
        }
    }

    private var modeStrip: some View {
        HStack(spacing: DesignSystem.Spacing.space1) {
            Text("Autonomous")
                .frame(maxWidth: .infinity, minHeight: 36)
                .controlGlass(in: Capsule(), fill: DesignSystem.Colors.glassFillStrong, sheen: false)
                .accessibilityAddTraits(.isSelected)

            Text("Manual")
                .frame(maxWidth: .infinity, minHeight: 36)
                .foregroundStyle(DesignSystem.Colors.inkMuted)

            Text("Return")
                .frame(maxWidth: .infinity, minHeight: 36)
                .foregroundStyle(DesignSystem.Colors.inkMuted)
        }
        .font(.custom("DMSans-Medium", size: 14, relativeTo: .subheadline))
        .padding(5)
        .controlGlass(in: Capsule(), sheen: false, shadow: false)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Driving mode")
    }

    private var telemetry: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: spacing))
            : AnyLayout(HStackLayout(alignment: .top, spacing: spacing))

        return layout {
            metric("Battery", value: viewModel.batteryLevel, unit: "%", icon: "Battery")
            metric("Bin", value: viewModel.binLevel, unit: "%", icon: "Bin")
            metric(
                "Speed",
                value: viewModel.speed,
                unit: viewModel.speedUnit,
                icon: "Speed",
                detail: viewModel.elapsedTime
            )
        }
    }

    private func metric(
        _ label: String,
        value: String,
        unit: String,
        icon: String,
        detail: String? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: DesignSystem.Spacing.space1) {
                controlIcon(icon, color: icon == "Battery" ? DesignSystem.Colors.ink : DesignSystem.Colors.inkMuted)
                Text(label)
                    .typography(.label)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .frame(minHeight: 18)
            .padding(.bottom, 2)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.custom("DMSans-SemiBold", size: 34, relativeTo: .largeTitle))
                    .tracking(-0.68)
                    .lineHeight(.exact(points: metricLineHeight))
                Text(unit)
                    .font(.custom("DMSans-Medium", size: 15, relativeTo: .body))
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .frame(minHeight: metricLineHeight)
            .padding(.bottom, DesignSystem.Spacing.space1)

            if let detail {
                Text(detail)
                    .typography(.caption)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
                    .frame(minHeight: 16)
            } else {
                Capsule()
                    .fill(DesignSystem.Colors.accent)
                    .frame(height: 6)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 13)
        .padding(.top, 17)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .controlGlass(in: cardShape)
        .accessibilityElement(children: .combine)
    }

    private func statusChip(_ title: String) -> some View {
        HStack(spacing: DesignSystem.Spacing.space2) {
            Image("Control/StatusDot")
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(title)
                .typography(.label)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 4)
        .frame(minHeight: 28)
        .controlGlass(in: Capsule(), shadow: false)
    }

    private func cameraCard(height: CGFloat, showsDelay: Bool) -> some View {
        ZStack {
            cameraBackdrop

            VStack(alignment: .leading) {
                HStack {
                    statusChip(viewModel.cameraStatus)
                    if showsDelay {
                        Spacer(minLength: DesignSystem.Spacing.space2)
                        Text(viewModel.cameraDelay)
                            .typography(.caption)
                            .foregroundStyle(DesignSystem.Colors.inkMuted)
                    }
                }

                Spacer(minLength: DesignSystem.Spacing.space1)

                Text(showsDelay
                     ? "Feed starts when the boat\nconnects. Tap to go full screen."
                     : "Feed starts when the boat connects.")
                    .typography(.caption)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: 216, alignment: .leading)
            }
            .padding(12)
            .padding(.bottom, 2)
        }
        .frame(height: height)
        .clipShape(cardShape)
        .overlay { cardShape.strokeBorder(DesignSystem.Colors.glassStroke) }
        .contentShape(cardShape)
        .environment(\.colorScheme, .dark)
    }

    private var cameraBackdrop: some View {
        GeometryReader { geometry in
            Image("Control/CameraPlaceholder")
                .resizable()
                .frame(width: geometry.size.width, height: geometry.size.width * 196 / 358)
        }
        .background(DesignSystem.Colors.mapWater)
        .overlay {
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.35), location: 0),
                    .init(color: .clear, location: 0.35),
                    .init(color: .clear, location: 0.65),
                    .init(color: .black.opacity(0.45), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .accessibilityHidden(true)
    }

    private var cameraPreview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.space4) {
                HStack {
                    Text(viewModel.cameraName).typography(.title)
                    Spacer()
                    Button("Done") { viewModel.showsCamera = false }
                        .frame(minHeight: 44)
                        .foregroundStyle(DesignSystem.Colors.accent)
                }
                cameraCard(height: 230, showsDelay: false)
            }
            .padding(DesignSystem.Spacing.space4)
        }
        .foregroundStyle(DesignSystem.Colors.ink)
        .background {
            ScreenBackground()
                .ignoresSafeArea()
        }
    }

    private var alerts: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space2) {
            HStack {
                HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spacing.space2) {
                    Text("Alerts")
                        .typography(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text(viewModel.activeAlerts)
                        .typography(.caption)
                        .foregroundStyle(DesignSystem.Colors.inkMuted)
                }
                Spacer()
                Button {
                    viewModel.showAllAlerts()
                } label: {
                    Text("View all")
                        .font(.custom("DMSans-SemiBold", size: 14, relativeTo: .subheadline))
                        .padding(.horizontal, 17)
                        .frame(minHeight: 40)
                        .controlGlass(in: Capsule())
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
            }

            alertRow(
                viewModel.signalAlertTitle,
                detail: viewModel.signalAlertDetail,
                icon: "Signal",
                tint: DesignSystem.Colors.warningTint,
                foreground: DesignSystem.Colors.warning
            )
            alertRow(
                viewModel.debrisAlertTitle,
                detail: viewModel.debrisAlertDetail,
                icon: "Wave",
                tint: DesignSystem.Colors.accentTint,
                foreground: DesignSystem.Colors.accent
            )
        }
    }

    private func alertRow(
        _ title: String,
        detail: String,
        icon: String,
        tint: Color,
        foreground: Color
    ) -> some View {
        Button {
            viewModel.showMessage(title, detail)
        } label: {
            HStack(spacing: DesignSystem.Spacing.space3) {
                controlIcon(icon, color: foreground)
                    .frame(width: 44, height: 44)
                    .background(tint, in: .circle)

                VStack(alignment: .leading, spacing: 0) {
                    Text(title)
                        .font(.custom("DMSans-SemiBold", size: 15, relativeTo: .body))
                        .frame(minHeight: 20)
                    Text(detail)
                        .typography(.label)
                        .foregroundStyle(foreground)
                        .frame(minHeight: 18)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

                controlIcon("Chevron", color: DesignSystem.Colors.ink)
                    .frame(width: 44, height: 44)
                    .controlGlass(in: Circle())
            }
            .padding(13)
            .controlGlass(in: cardShape)
            .contentShape(cardShape)
        }
        .buttonStyle(.plain)
    }

    private var actions: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: spacing))
            : AnyLayout(HStackLayout(spacing: spacing))

        return layout {
            Button {
                viewModel.previewCommand("Pause")
            } label: {
                actionLabel("Pause", icon: "Pause", color: DesignSystem.Colors.ink)
                    .frame(minWidth: 100, minHeight: 52)
                    .controlGlass(in: Capsule())
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)

            Button {
                viewModel.previewCommand("Return to dock")
            } label: {
                actionLabel("Return to dock", icon: "Dock", color: DesignSystem.Colors.onFill)
                    .padding(.horizontal, DesignSystem.Spacing.space3)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background {
                        Capsule()
                            .fill(DesignSystem.Colors.accentFill)
                            .overlay { Capsule().strokeBorder(DesignSystem.Colors.glassStroke) }
                            .shadow(color: DesignSystem.Colors.navy.opacity(0.7), radius: 12, y: 8)
                    }
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)

            Button {
                viewModel.previewCommand("Emergency stop")
            } label: {
                controlIcon("Stop", color: DesignSystem.Colors.onFill)
                    .frame(width: 52, height: 52)
                    .background {
                        Circle()
                            .fill(DesignSystem.Colors.dangerFill)
                            .overlay { Circle().strokeBorder(DesignSystem.Colors.glassStroke) }
                            .shadow(color: DesignSystem.Colors.dangerFill.opacity(0.45), radius: 12, y: 8)
                    }
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Emergency stop")
        }
    }

    private func actionLabel(_ title: String, icon: String, color: Color) -> some View {
        HStack(spacing: DesignSystem.Spacing.space2) {
            controlIcon(icon, color: color)
            Text(title)
                .typography(.headline)
                .foregroundStyle(color)
        }
    }

    private func controlIcon(_ name: String, color: Color) -> some View {
        Image("Control/\(name)")
            .renderingMode(.template)
            .foregroundStyle(color)
            .accessibilityHidden(true)
    }
}

private extension View {
    func controlGlass<Surface: InsettableShape>(
        in shape: Surface,
        fill: Color = DesignSystem.Colors.glassFill,
        sheen: Bool = true,
        shadow: Bool = true
    ) -> some View {
        background {
            shape.fill(fill)
                .overlay {
                    if sheen {
                        shape.fill(
                            LinearGradient(
                                stops: [
                                    .init(color: DesignSystem.Colors.glassSheen, location: 0),
                                    .init(color: .clear, location: 0.45)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                }
                .overlay { shape.strokeBorder(DesignSystem.Colors.glassStroke) }
                .background(.ultraThinMaterial.opacity(0.15), in: shape)
                .shadow(color: .black.opacity(shadow ? 0.45 : 0), radius: 15, y: 10)
        }
    }
}
