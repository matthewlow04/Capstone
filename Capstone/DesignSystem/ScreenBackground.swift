import SwiftUI

struct ScreenBackground: View {
    var tealVerticalOffset: CGFloat = 46
    var tealCenterY: CGFloat?

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                DesignSystem.Colors.bg

                // The Figma exports include the dark-mode opacity.
                Image("ScreenBackground/NavyGlow")
                    .opacity(colorScheme == .light ? 0.18 / 0.65 : 1)
                    .position(x: 100, y: 90)

                Image("ScreenBackground/TealGlow")
                    .opacity(colorScheme == .light ? 0.20 / 0.45 : 1)
                    .position(x: geometry.size.width - 40, y: tealCenterY ?? geometry.size.height + tealVerticalOffset)
            }
            .clipped()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
    
    
}

#Preview("Light") {
    ScreenBackground()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ScreenBackground()
        .preferredColorScheme(.dark)
}
