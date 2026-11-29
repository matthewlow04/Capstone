import SwiftUI

extension DesignSystem {
    struct Typography {
        static let display = Self(.semibold, size: 40, lineHeight: 44, trackingEm: -0.02, relativeTo: .largeTitle)
        static let metric = Self(.semibold, size: 34, lineHeight: 36, trackingEm: -0.02, relativeTo: .largeTitle, tabular: true)
        static let metricSmall = Self(.semibold, size: 22, lineHeight: 26, trackingEm: -0.01, relativeTo: .title2, tabular: true)
        static let title = Self(.semibold, size: 22, lineHeight: 28, trackingEm: -0.01, relativeTo: .title2)
        static let headline = Self(.semibold, size: 17, lineHeight: 22, relativeTo: .headline)
        static let body = Self(.regular, size: 15, lineHeight: 22, relativeTo: .body)
        static let label = Self(.medium, size: 13, lineHeight: 18, relativeTo: .footnote)
        static let caption = Self(.medium, size: 12, lineHeight: 16, trackingEm: 0.02, relativeTo: .caption)

        private enum Face: String {
            case regular = "DMSans-Regular"
            case medium = "DMSans-Medium"
            case semibold = "DMSans-SemiBold"
        }

        let font: Font
        let proportionalFont: Font
        fileprivate let lineHeight: CGFloat
        fileprivate let tracking: CGFloat
        fileprivate let textStyle: Font.TextStyle

        private init(
            _ face: Face,
            size: CGFloat,
            lineHeight: CGFloat,
            trackingEm: CGFloat = 0,
            relativeTo textStyle: Font.TextStyle,
            tabular: Bool = false
        ) {
            let font = Font.custom(face.rawValue, size: size, relativeTo: textStyle)
            proportionalFont = font
            self.font = tabular ? font.monospacedDigit() : font
            self.lineHeight = lineHeight
            tracking = size * trackingEm
            self.textStyle = textStyle
        }
    }
}

extension View {
    func typography(_ style: DesignSystem.Typography) -> some View {
        modifier(TypographyModifier(style: style))
    }
}

private struct TypographyModifier: ViewModifier {
    let style: DesignSystem.Typography
    @ScaledMetric private var scale: CGFloat

    init(style: DesignSystem.Typography) {
        self.style = style
        _scale = ScaledMetric(wrappedValue: 1, relativeTo: style.textStyle)
    }

    func body(content: Content) -> some View {
        content
            .font(style.font)
            .tracking(style.tracking * scale)
            .lineHeight(.exact(points: style.lineHeight * scale))
    }
}
