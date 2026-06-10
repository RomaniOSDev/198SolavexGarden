import SwiftUI

struct GardenSceneView: View {
    let state: GardenState

    var body: some View {
        VStack(spacing: 0) {
            scene
            vitalityRow
        }
        .background(
            ElevatedSurface(cornerRadius: 20)
                .shadow(color: AppVisuals.cardShadowColor, radius: 9, y: 5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.35), Color("AppAccent").opacity(0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    private var scene: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color("AppAccent").opacity(0.18 + state.sunlightLevel * 0.12),
                    Color("AppBackground").opacity(0.3),
                    Color("AppPrimary").opacity(0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("AppAccent").opacity(0.9),
                            Color("AppAccent").opacity(0.25),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: 50
                    )
                )
                .frame(width: 36 + state.sunlightLevel * 28, height: 36 + state.sunlightLevel * 28)
                .offset(x: 110, y: -150)
                .opacity(0.55 + state.sunlightLevel * 0.45)

            if state.waterLevel > 0.2 {
                HStack(spacing: 18) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: "drop.fill")
                            .font(.caption)
                            .foregroundStyle(Color("AppPrimary").opacity(0.25 + state.waterLevel * 0.5))
                            .offset(y: CGFloat(i) * 4)
                    }
                }
                .offset(x: -90, y: -130)
            }

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                LinearGradient(
                    colors: [
                        Color("AppPrimary").opacity(0.35),
                        Color("AppPrimary").opacity(0.65)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 72)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color("AppAccent").opacity(0.25))
                        .frame(height: 3)
                }
            }

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(0..<state.plantCount, id: \.self) { index in
                    GardenPlantView(
                        stage: state.growthStage,
                        slot: index,
                        waterLevel: state.waterLevel
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var vitalityRow: some View {
        VStack(spacing: 10) {
            HStack {
                TagPill(text: state.stageTitle, icon: state.growthStage.icon, style: .accent)
                Spacer()
                Text("\(Int(state.vitality * 100))% vitality")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color("AppPrimary"))
            }

            HStack(spacing: 10) {
                vitalityMeter(icon: "sun.max.fill", label: "Sunlight", value: state.sunlightLevel, tint: Color("AppAccent"))
                vitalityMeter(icon: "drop.fill", label: "Water", value: state.waterLevel, tint: Color("AppPrimary"))
                vitalityMeter(icon: "leaf.fill", label: "Soil", value: state.soilRichness, tint: Color("AppAccent"))
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [Color("AppSurface").opacity(0.6), Color("AppBackground").opacity(0.4)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    private func vitalityMeter(icon: String, label: String, value: Double, tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
            ProgressView(value: value)
                .tint(tint)
                .scaleEffect(y: 1.6)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct GardenPlantView: View {
    let stage: GardenGrowthStage
    let slot: Int
    let waterLevel: Double

    private var plantHeight: CGFloat {
        let base: CGFloat = 28 + CGFloat(slot % 3) * 8
        return base + stage.plantScale * 36
    }

    private var plantIcon: String {
        switch stage {
        case .dormant: return "circle.dotted"
        case .seedling: return "leaf"
        case .sprout: return "leaf.fill"
        case .blooming: return "camera.macro"
        case .flourishing: return "tree.fill"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Image(systemName: plantIcon)
                .font(.system(size: 14 + stage.plantScale * 10, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color("AppAccent"), Color("AppPrimary")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: plantHeight * 0.45)

            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.7), Color("AppPrimary").opacity(0.4)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 3, height: plantHeight * 0.55)
        }
        .frame(maxWidth: .infinity)
        .frame(height: plantHeight + 8)
        .opacity(0.55 + waterLevel * 0.25 + stage.plantScale * 0.2)
    }
}

struct GardenLegendCard: View {
    let state: GardenState

    var body: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 10) {
                Text("How Your Garden Grows")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                legendRow(icon: "leaf.fill", color: Color("AppPrimary"), text: "Complete tasks to plant seeds (\(state.seedsPlanted) planted)")
                legendRow(icon: "drop.fill", color: Color("AppAccent"), text: "Check in habits to water your plants")
                legendRow(icon: "sun.max.fill", color: Color("AppAccent"), text: "Focus sessions bring sunlight to your garden")
            }
        }
    }

    private func legendRow(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
                .frame(width: 18)
            Text(text)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
