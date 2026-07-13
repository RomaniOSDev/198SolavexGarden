import SwiftUI

struct GardenSceneView: View {
    let state: GardenState
    var compact: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            scene
            if !compact {
                vitalityRow
            }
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
                        colors: state.isWilted
                            ? [Color("AppTextSecondary").opacity(0.35), Color("AppPrimary").opacity(0.1)]
                            : [Color("AppPrimary").opacity(0.35), Color("AppAccent").opacity(0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    private var scene: some View {
        ZStack(alignment: .bottom) {
            // Unique painted garden backdrop (changes with health/season state)
            Image(GardenArt.sceneBackground(for: state))
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: compact ? 160 : 230)
                .clipped()
                .opacity(0.92)

            LinearGradient(
                colors: [
                    Color("AppBackground").opacity(0.15),
                    Color("AppBackground").opacity(0.35),
                    Color("AppBackground").opacity(0.75)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Season badge
            HStack {
                TagPill(text: state.season.title, icon: state.season.icon, style: .accent)
                Spacer()
                if state.isWilted {
                    TagPill(text: state.health.title, icon: "exclamationmark.triangle.fill", style: .overdue)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            // Soil beds layer with live plant plots
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                ZStack(alignment: .bottom) {
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: soilColors,
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: compact ? 70 : 88)
                        .padding(.horizontal, 8)
                        .offset(y: 10)
                        .shadow(color: .black.opacity(0.25), radius: 6, y: 2)

                    if state.isWilted {
                        HStack(spacing: 28) {
                            ForEach(0..<4, id: \.self) { i in
                                Capsule()
                                    .fill(Color("AppBackground").opacity(0.45))
                                    .frame(width: 2, height: 18)
                                    .rotationEffect(.degrees(Double(i) * 8 - 12))
                            }
                        }
                        .padding(.bottom, 28)
                        .allowsHitTesting(false)
                    }

                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(state.beds) { bed in
                            GardenPlotView(bed: bed, wilted: state.isWilted)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 18)
                }
            }
        }
        .frame(height: compact ? 160 : 230)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var soilColors: [Color] {
        if state.isWilted {
            return [Color("AppTextSecondary").opacity(0.35), Color("AppPrimary").opacity(0.4)]
        }
        return [Color("AppPrimary").opacity(0.45), Color("AppPrimary").opacity(0.75)]
    }

    private var vitalityRow: some View {
        VStack(spacing: 10) {
            HStack {
                TagPill(text: state.stageTitle, icon: state.growthStageIcon, style: state.isWilted ? .overdue : .accent)
                Spacer()
                Text("\(Int(state.vitality * 100))% vitality")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(state.isWilted ? Color("AppTextSecondary") : Color("AppPrimary"))
            }

            if !state.canWaterToday {
                HStack(spacing: 6) {
                    Image(systemName: "sun.max.trianglebadge.exclamationmark")
                        .font(.caption2)
                    Text("Sunlight required before watering can nourish plants")
                        .font(.caption2)
                }
                .foregroundStyle(Color("AppAccent"))
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if state.missedCareDays >= 2 {
                HStack(spacing: 6) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.caption2)
                    Text("\(state.missedCareDays) days without care — garden is wilting")
                        .font(.caption2)
                }
                .foregroundStyle(Color("AppPrimary"))
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 10) {
                meter(icon: "sun.max.fill", label: "Sunlight", value: state.sunlightLevel, tint: Color("AppAccent"))
                meter(icon: "drop.fill", label: "Water", value: state.waterLevel, tint: Color("AppPrimary"))
                meter(icon: "leaf.fill", label: "Soil", value: state.soilRichness, tint: Color("AppAccent"))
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

    private func meter(icon: String, label: String, value: Double, tint: Color) -> some View {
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

// MARK: - Individual plot drawn with shapes

private struct GardenPlotView: View {
    let bed: GardenBed
    let wilted: Bool

    var body: some View {
        VStack(spacing: 2) {
            Spacer(minLength: 0)
            plantDrawing
            // Mound
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: wilted
                            ? [Color("AppTextSecondary").opacity(0.4), Color("AppPrimary").opacity(0.35)]
                            : [Color("AppPrimary").opacity(0.55), Color("AppPrimary").opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 14)
                .overlay(
                    Ellipse()
                        .stroke(Color("AppBackground").opacity(wilted ? 0.35 : 0.15), lineWidth: 1)
                )
        }
        .frame(maxWidth: .infinity)
        .frame(height: 110)
    }

    @ViewBuilder
    private var plantDrawing: some View {
        let h = 16 + bed.stage.heightFactor * 70
        let leafColor = wilted
            ? Color("AppTextSecondary")
            : Color("AppAccent")
        let stemColor = wilted
            ? Color("AppTextSecondary").opacity(0.7)
            : Color("AppPrimary")

        switch bed.stage {
        case .empty:
            Circle()
                .stroke(Color("AppTextSecondary").opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                .frame(width: 18, height: 18)
                .padding(.bottom, 4)

        case .seed:
            Circle()
                .fill(Color("AppPrimary").opacity(0.8))
                .frame(width: 8, height: 8)
                .padding(.bottom, 2)

        case .sprout, .sapling, .bloom, .mature:
            ZStack(alignment: .bottom) {
                // Stem
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(stemColor)
                    .frame(width: 3, height: h * 0.7)

                // Leaves
                if bed.stage.rawValue >= GardenGrowthStage.sprout.rawValue {
                    Capsule()
                        .fill(leafColor.opacity(0.85))
                        .frame(width: 16, height: 8)
                        .rotationEffect(.degrees(-35))
                        .offset(x: -10, y: -h * 0.35)
                    Capsule()
                        .fill(leafColor.opacity(0.75))
                        .frame(width: 14, height: 7)
                        .rotationEffect(.degrees(40))
                        .offset(x: 10, y: -h * 0.28)
                }

                if bed.stage.rawValue >= GardenGrowthStage.sapling.rawValue {
                    Capsule()
                        .fill(leafColor)
                        .frame(width: 18, height: 9)
                        .rotationEffect(.degrees(-20))
                        .offset(x: -8, y: -h * 0.55)
                }

                // Bloom / flower head
                if bed.stage == .bloom || bed.stage == .mature {
                    ZStack {
                        Circle()
                            .fill(wilted ? Color("AppTextSecondary") : Color("AppAccent"))
                            .frame(width: bed.stage == .mature ? 16 : 12, height: bed.stage == .mature ? 16 : 12)
                        Circle()
                            .fill(wilted ? Color("AppBackground") : Color("AppPrimary"))
                            .frame(width: 5, height: 5)
                    }
                    .offset(y: -h * 0.72)
                }
            }
            .frame(height: h)
            .opacity(wilted ? 0.55 : 1)
        }
    }
}

struct GardenLegendCard: View {
    let state: GardenState

    var body: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Garden Growth Rules")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                rule(icon: "leaf.fill", color: Color("AppPrimary"), text: "Planting seeds fills garden plots (\(state.seedsPlanted) planted)")
                rule(icon: "sun.max.fill", color: Color("AppAccent"), text: "Sun sessions add sunlight — required before watering works")
                rule(icon: "drop.fill", color: Color("AppAccent"), text: "Habits water plants only after sunlight today")
                rule(icon: "thermometer.snowflake", color: Color("AppPrimary"), text: "Skip 2+ days and the garden wilts until you return")
            }
        }
    }

    private func rule(icon: String, color: Color, text: String) -> some View {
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

struct GardenBlockedBanner: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        InfoBanner(
            icon: "sun.max.trianglebadge.exclamationmark",
            title: "Sunlight Needed",
            message: message,
            secondaryAction: "Got it",
            onSecondary: onDismiss
        )
    }
}
