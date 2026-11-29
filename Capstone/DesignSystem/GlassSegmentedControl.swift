import SwiftUI

struct GlassSegmentedControl<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.space1) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(.custom("DMSans-Medium", size: 14, relativeTo: .subheadline))
                        .foregroundStyle(isSelected ? DesignSystem.Colors.ink : DesignSystem.Colors.inkMuted)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(DesignSystem.Colors.glassFillStrong)
                                    .overlay { Capsule().strokeBorder(DesignSystem.Colors.glassStroke) }
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(5)
        .glassSurface(in: Capsule(), sheen: false, shadow: false)
        .accessibilityElement(children: .contain)
    }
}
