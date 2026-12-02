import MapKit
import SwiftUI

struct StartMissionView: View {
    @Bindable var viewModel: ControlViewModel
    @FocusState private var nameFocused: Bool
    @State private var showsLocationPicker = false

    private let fieldShape = RoundedRectangle(cornerRadius: 16)

    var body: some View {
        GeometryReader { viewport in
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
                    heading
                    missionNameField
                    locationOptions
                    dateField

                    Spacer(minLength: 0)
                    primaryAction
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, DesignSystem.Spacing.space4)
                .padding(.top, DesignSystem.Spacing.space1)
                .frame(minHeight: viewport.size.height)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollIndicators(.hidden)
        }
        .foregroundStyle(DesignSystem.Colors.ink)
        .sheet(isPresented: $showsLocationPicker) {
            MissionPinPicker(coordinate: viewModel.customLocation?.coordinate, onSelect: viewModel.setCustomLocation)
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space1) {
            Text(connectionCaption)
                .typography(.caption)
                .foregroundStyle(viewModel.steeringConnection == .connecting || viewModel.isPiConnected
                                 ? DesignSystem.Colors.inkMuted
                                 : DesignSystem.Colors.danger)
                .accessibilityIdentifier("mission-pi-status")
            Text("New mission")
                .typography(.display)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var connectionCaption: String {
        switch viewModel.steeringConnection {
        case .connected: "\(viewModel.boatID) · PI CONNECTED · NO ACTIVE MISSION"
        case .connecting: "\(viewModel.boatID) · CONNECTING TO PI"
        default: "\(viewModel.boatID) · PI NOT CONNECTED"
        }
    }

    private var missionNameField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space2) {
            Text("Mission name (optional)")
                .typography(.label)
                .accessibilityHidden(true)
            TextField("Mission name (optional)", text: $viewModel.draftMissionName, prompt:
                Text("e.g. Morning harbour sweep").foregroundStyle(DesignSystem.Colors.inkSubtle)
            )
            .font(DesignSystem.Typography.body.font)
            .accessibilityLabel("Mission name (optional)")
            .accessibilityIdentifier("draft-mission-name")
            .focused($nameFocused)
            .submitLabel(.done)
            .onSubmit { nameFocused = false }
            .padding(.horizontal, DesignSystem.Spacing.space4)
            .frame(minHeight: 52)
            .glassSurface(in: fieldShape, fill: nameFocused ? DesignSystem.Colors.glassFillStrong : DesignSystem.Colors.glassFill,
                          sheen: false, shadow: false)
            .overlay {
                if nameFocused {
                    fieldShape.strokeBorder(DesignSystem.Colors.focusRing, lineWidth: 2)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private var locationOptions: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space2) {
            Text("Location").typography(.label)
            ForEach(viewModel.locations) { location in
                let selected = location.id == viewModel.selectedLocation.id
                Button {
                    viewModel.selectLocation(location)
                } label: {
                    locationLabel(location.name, detail: location.detail, icon: selected ? "PinSelected" : "Pin",
                                  highlightedIcon: selected) {
                        Circle()
                            .strokeBorder(selected ? .clear : DesignSystem.Colors.inkSubtle, lineWidth: 1.5)
                            .background(selected ? DesignSystem.Colors.accent : .clear, in: .circle)
                            .overlay {
                                if selected { icon("Check") }
                            }
                            .frame(width: 22, height: 22)
                    }
                    .background(selected ? DesignSystem.Colors.glassFillStrong : DesignSystem.Colors.glassFill, in: fieldShape)
                    .overlay {
                        fieldShape.strokeBorder(selected ? DesignSystem.Colors.accent : DesignSystem.Colors.glassStroke,
                                                lineWidth: selected ? 1.5 : 1)
                    }
                    .contentShape(fieldShape)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("mission-location-\(location.id)")
            }

            Button {
                nameFocused = false
                showsLocationPicker = true
            } label: {
                locationLabel("Set a new location", detail: "Drop a pin on the map", icon: "Plus", highlightedIcon: true,
                              titleColor: DesignSystem.Colors.accent) {
                    icon("Chevron")
                }
                .background(DesignSystem.Colors.glassFill, in: fieldShape)
                .overlay {
                    fieldShape.strokeBorder(DesignSystem.Colors.glassStroke, style: StrokeStyle(dash: [4, 4]))
                }
                .contentShape(fieldShape)
            }
            .buttonStyle(.plain)
        }
    }

    private func locationLabel<Trailing: View>(
        _ title: String, detail: String, icon iconName: String, highlightedIcon: Bool,
        titleColor: Color = DesignSystem.Colors.ink, @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: DesignSystem.Spacing.space3) {
            icon(iconName)
                .frame(width: 36, height: 36)
                .background(highlightedIcon ? DesignSystem.Colors.accentTint : DesignSystem.Colors.glassFillStrong, in: .circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.custom("DMSans-SemiBold", size: 15, relativeTo: .body))
                    .lineHeight(.exact(points: 20))
                    .foregroundStyle(titleColor)
                Text(detail)
                    .font(DesignSystem.Typography.caption.font)
                    .lineHeight(.exact(points: 16))
                    .foregroundStyle(DesignSystem.Colors.inkMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing()
                .accessibilityHidden(true)
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, DesignSystem.Spacing.space3)
        .padding(.vertical, DesignSystem.Spacing.space2)
        .accessibilityElement(children: .combine)
    }

    private var dateField: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space2) {
            Text("Date · set automatically").typography(.label)
            TimelineView(.everyMinute) { timeline in
                HStack(spacing: DesignSystem.Spacing.space2) {
                    icon("Calendar")
                    Text("\(timeline.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())) · \(timeline.date.formatted(.dateTime.hour().minute()))")
                        .typography(.body)
                }
                .padding(.horizontal, DesignSystem.Spacing.space4)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .glassSurface(in: fieldShape, sheen: false, shadow: false)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var primaryAction: some View {
        let connecting = viewModel.steeringConnection == .connecting
        return Button {
            nameFocused = false
            if viewModel.isPiConnected {
                viewModel.startMission()
            } else {
                viewModel.connectToPi()
            }
        } label: {
            HStack(spacing: DesignSystem.Spacing.space2) {
                if connecting {
                    ProgressView().tint(DesignSystem.Colors.onFill)
                        .accessibilityHidden(true)
                } else {
                    icon(viewModel.isPiConnected ? "Play" : "WiFi")
                }
                Text(viewModel.isPiConnected ? "Start mission" : connecting ? "Connecting to Pi…" : "Connect to Pi")
                    .typography(.headline)
            }
            .foregroundStyle(DesignSystem.Colors.onFill)
            .frame(maxWidth: .infinity, minHeight: 52)
            .glassSurface(in: Capsule(), fill: DesignSystem.Colors.primary, sheen: false, shadow: false)
            .shadow(color: DesignSystem.Colors.navy.opacity(0.7), radius: 12, y: 8)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(connecting || viewModel.steeringConnection == .disconnecting)
    }

    private func icon(_ name: String) -> some View {
        Image("StartMission/\(name)").accessibilityHidden(true)
    }
}

private struct MissionPinPicker: View {
    @Environment(\.dismiss) private var dismiss
    @State private var coordinate: CLLocationCoordinate2D?
    private let onSelect: (CLLocationCoordinate2D) -> Void

    init(coordinate: CLLocationCoordinate2D?, onSelect: @escaping (CLLocationCoordinate2D) -> Void) {
        _coordinate = State(initialValue: coordinate)
        self.onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            MapReader { reader in
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: coordinate ?? CLLocationCoordinate2D(latitude: 43.633, longitude: -79.411),
                    latitudinalMeters: 7_000,
                    longitudinalMeters: 7_000
                ))) {
                    if let coordinate {
                        Marker("Pinned location", coordinate: coordinate)
                    }
                }
                .onTapGesture { point in
                    coordinate = reader.convert(point, from: .local)
                }
                .safeAreaInset(edge: .bottom) {
                    Text("Tap the map to drop a pin")
                        .font(.footnote)
                        .padding(DesignSystem.Spacing.space3)
                        .frame(maxWidth: .infinity)
                        .background(.regularMaterial)
                }
            }
            .navigationTitle("Set a new location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Use pin") {
                        guard let coordinate else { return }
                        onSelect(coordinate)
                        dismiss()
                    }
                    .disabled(coordinate == nil)
                }
            }
        }
    }
}
