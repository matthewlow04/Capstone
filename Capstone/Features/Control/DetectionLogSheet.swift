import SwiftUI

struct DetectionLogSheet: View {
    let viewModel: ControlViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var collected: Bool
    @State private var accepted: Bool

    init(viewModel: ControlViewModel) {
        self.viewModel = viewModel
        _collected = State(initialValue: viewModel.detectionLog?.success ?? true)
        _accepted = State(initialValue: viewModel.detectionLog?.accepted ?? true)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
                header
                detectionMedia

                question("Did you collect it?", selection: $collected,
                         positive: "Collected", negative: "Failed to collect")
                question("Was the detection right?", selection: $accepted,
                         positive: "Yes, \(viewModel.detectionTitle.lowercased())", negative: "No, something else")

                actions
                    .padding(.top, DesignSystem.Spacing.space3)
            }
            .padding(.horizontal, DesignSystem.Spacing.space5)
            .padding(.top, DesignSystem.Spacing.space6)
            .padding(.bottom, DesignSystem.Spacing.space1)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .foregroundStyle(DesignSystem.Colors.ink)
        .presentationDetents([.height(512), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
        .presentationBackground(.regularMaterial)
    }

    private var header: some View {
        HStack(spacing: DesignSystem.Spacing.space3) {
            Image("DetectionLog/Bin")
                .renderingMode(.template)
                .foregroundStyle(DesignSystem.Colors.accent)
                .frame(width: 44, height: 44)
                .background(DesignSystem.Colors.accentTint, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text("LOG DETECTION · MANUAL")
                    .typography(.caption)
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
                    .frame(minHeight: 16)
                Text(viewModel.detectionTitle)
                    .typography(.title)
                    .frame(minHeight: 28)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .frame(minHeight: 44, alignment: .leading)
    }

    private var detectionMedia: some View {
        GeometryReader { viewport in
            Image("DetectionLog/Still")
                .resizable()
                .scaledToFill()
                .frame(width: viewport.size.width, height: viewport.size.height)
                .clipped()
                .accessibilityHidden(true)
                .overlay(alignment: .top) {
                    Text("\(viewModel.detectionTitle) · \(viewModel.detectionConfidencePercentage)")
                        .typography(.caption)
                        .foregroundStyle(DesignSystem.Colors.bg)
                        .padding(.horizontal, DesignSystem.Spacing.space2)
                        .padding(.vertical, DesignSystem.Spacing.space1)
                        .background(DesignSystem.Colors.warning, in: .capsule)
                        .offset(x: -viewport.size.width * 0.065)
                        .padding(.top, DesignSystem.Spacing.space6 + 2)
                }
                .overlay(alignment: .bottomLeading) {
                    Text(viewModel.detectionCameraSource)
                        .typography(.caption)
                        .foregroundStyle(DesignSystem.Colors.inkMuted)
                        .padding(DesignSystem.Spacing.space3)
                }
        }
        .frame(height: 196)
        .background(DesignSystem.Colors.mapWater)
        .clipShape(.rect(cornerRadius: 24))
        .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(DesignSystem.Colors.glassStroke) }
        .environment(\.colorScheme, .dark)
    }

    private func question(
        _ label: String,
        selection: Binding<Bool>,
        positive: String,
        negative: String
    ) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space2) {
            Text(label)
                .typography(.label)
                .frame(minHeight: 18)

            GlassSegmentedControl(options: [true, false], selection: selection) {
                $0 ? positive : negative
            }
            .accessibilityLabel(label)
        }
    }

    private var actions: some View {
        HStack(spacing: DesignSystem.Spacing.space3) {
            Button(role: .cancel) {
                dismiss()
            } label: {
                Text("Cancel")
                    .typography(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .glassSurface(in: Capsule())
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)

            Button {
                viewModel.saveDetectionLog(accepted: accepted, success: collected)
            } label: {
                HStack(spacing: DesignSystem.Spacing.space2) {
                    Image("DetectionLog/Check")
                        .renderingMode(.template)
                        .accessibilityHidden(true)
                    Text("Save to log").typography(.headline)
                }
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(DesignSystem.Colors.onFill)
                .background {
                    Capsule()
                        .fill(DesignSystem.Colors.primary)
                        .overlay { Capsule().strokeBorder(DesignSystem.Colors.glassStroke) }
                        .shadow(color: DesignSystem.Colors.navy.opacity(0.7), radius: 12, y: 8)
                }
                .contentShape(.capsule)
            }
            .buttonStyle(.plain)
        }
    }
}
