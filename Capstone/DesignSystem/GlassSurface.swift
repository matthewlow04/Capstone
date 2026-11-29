import SwiftUI

extension View {
    func glassSurface<Surface: InsettableShape>(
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
