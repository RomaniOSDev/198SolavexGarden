import SwiftUI

enum GardenArt {
    static let hero = "garden_hero"
    static let sunlight = "garden_sunlight"
    static let watering = "garden_watering"
    static let planting = "garden_planting"
    static let wilt = "garden_wilt"
    static let species = "garden_species"
    static let flourish = "garden_flourish"
    static let icon = "garden_icon_art"

    static func sceneBackground(for state: GardenState) -> String {
        if state.isWilted { return wilt }
        if state.vitality >= 0.75 { return flourish }
        if state.hasSunlightToday && state.waterLevel > 0.4 { return hero }
        if state.hasSunlightToday { return sunlight }
        return planting
    }
}

struct GardenArtBanner: View {
    let imageName: String
    var height: CGFloat = 160
    var title: String? = nil
    var subtitle: String? = nil
    var cornerRadius: CGFloat = 20

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .clipped()

            LinearGradient(
                colors: [
                    Color.clear,
                    Color("AppBackground").opacity(0.55),
                    Color("AppBackground").opacity(0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            if title != nil || subtitle != nil {
                VStack(alignment: .leading, spacing: 4) {
                    if let title {
                        Text(title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .padding(16)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.4), Color("AppAccent").opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
    }
}
