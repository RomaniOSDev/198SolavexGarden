import SwiftUI

struct OnboardingPageData: Identifiable {
    let id: Int
    let headline: String
    let description: String
    let icon: String
    let imageName: String
    let accent: Color
    let features: [(icon: String, label: String)]
    let tagline: String
}

struct OnboardingView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var currentPage = 0

    private let pages: [OnboardingPageData] = [
        OnboardingPageData(
            id: 0,
            headline: "Welcome to Your Garden",
            description: "Solavex Garden turns daily tasks, habits, and focus sessions into a living garden that grows with you.",
            icon: "leaf.fill",
            imageName: GardenArt.hero,
            accent: Color("AppAccent"),
            features: [
                ("leaf.fill", "Plant seeds"),
                ("drop.fill", "Water daily"),
                ("sun.max.fill", "Add sunlight")
            ],
            tagline: "Your garden reflects your real progress"
        ),
        OnboardingPageData(
            id: 1,
            headline: "Plant Seeds & Water",
            description: "Complete tasks to plant seeds. Check in on habits to water your plants and keep them healthy.",
            icon: "drop.fill",
            imageName: GardenArt.planting,
            accent: Color("AppPrimary"),
            features: [
                ("leaf.arrow.circlepath", "Seed bed"),
                ("calendar", "Due dates"),
                ("flame.fill", "Streaks")
            ],
            tagline: "Every action nurtures your garden"
        ),
        OnboardingPageData(
            id: 2,
            headline: "Grow with Sunlight",
            description: "Focus sessions bring sunlight to your garden. Watch it bloom from sprouts to a flourishing paradise.",
            icon: "sun.max.fill",
            imageName: GardenArt.sunlight,
            accent: Color("AppAccent"),
            features: [
                ("timer", "Sun sessions"),
                ("bell.fill", "Water alerts"),
                ("star.fill", "Species found")
            ],
            tagline: "Start tending your garden today"
        )
    ]

    var body: some View {
        ZStack {
            BackgroundPatternView()

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(pages) { page in
                        OnboardingPageView(
                            page: page,
                            step: page.id + 1,
                            totalSteps: pages.count,
                            isActive: currentPage == page.id,
                            showGardenPreview: page.id == 2
                        )
                        .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                footer
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(pages.indices, id: \.self) { index in
                    Capsule()
                        .fill(
                            index == currentPage
                                ? AnyShapeStyle(AppVisuals.primaryGradient)
                                : AnyShapeStyle(Color("AppTextSecondary").opacity(0.2))
                        )
                        .frame(width: index == currentPage ? 28 : 8, height: 8)
                        .shadow(
                            color: index == currentPage ? Color("AppPrimary").opacity(0.35) : .clear,
                            radius: 4,
                            y: 2
                        )
                        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentPage)
                }
            }

            Button(action: advance) {
                HStack(spacing: 8) {
                    Text(currentPage == pages.count - 1 ? "Enter My Garden" : "Continue")
                    Image(systemName: currentPage == pages.count - 1 ? "leaf.fill" : "chevron.right")
                        .font(.body.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 36)
        .background(
            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [Color("AppSurface").opacity(0.95), Color("AppBackground")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 1)
            }
            .ignoresSafeArea(edges: .bottom)
        )
        .shadow(color: .black.opacity(0.12), radius: 8, y: -4)
    }

    private func advance() {
        HapticManager.mediumTap()
        if currentPage < pages.count - 1 {
            withAnimation(.easeInOut(duration: 0.3)) { currentPage += 1 }
        } else {
            GardenNotificationService.requestAuthorization { granted in
                store.gardenRemindersEnabled = granted
            }
            store.hasSeenOnboarding = true
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPageData
    let step: Int
    let totalSteps: Int
    let isActive: Bool
    var showGardenPreview = false

    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                HStack {
                    TagPill(text: "Step \(step) of \(totalSteps)", icon: "leaf.fill", style: .accent)
                    Spacer()
                    IconCircle(icon: page.icon, size: 40, color: page.accent)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                if showGardenPreview {
                    GardenSceneView(state: previewGardenState)
                        .padding(.horizontal, 24)
                        .scaleEffect(appeared ? 1 : 0.92)
                        .opacity(appeared ? 1 : 0)
                } else {
                    OnboardingHeroBanner(page: page)
                        .padding(.horizontal, 24)
                        .scaleEffect(appeared ? 1 : 0.92)
                        .opacity(appeared ? 1 : 0)
                }

                featureRow
                    .padding(.horizontal, 24)
                    .offset(y: appeared ? 0 : 12)
                    .opacity(appeared ? 1 : 0)

                AppCard(accent: page.accent) {
                    VStack(spacing: 12) {
                        Text(page.headline)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        Text(page.description)
                            .font(.body)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 24)
                .offset(y: appeared ? 0 : 20)
                .opacity(appeared ? 1 : 0)
            }
            .padding(.bottom, 24)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { appeared = true }
        }
        .onChange(of: isActive) { active in
            if active {
                appeared = false
                withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { appeared = true }
            }
        }
    }

    private var previewGardenState: GardenState {
        GardenState(
            season: .spring,
            sunlightLevel: 0.7,
            waterLevel: 0.55,
            soilRichness: 0.45,
            vitality: 0.58,
            health: .healthy,
            missedCareDays: 0,
            beds: [
                GardenBed(id: 0, stage: .sprout, health: .healthy, speciesName: "Moonseed"),
                GardenBed(id: 1, stage: .sapling, health: .healthy, speciesName: nil),
                GardenBed(id: 2, stage: .bloom, health: .thriving, speciesName: "Sunflare Bloom"),
                GardenBed(id: 3, stage: .seed, health: .healthy, speciesName: nil),
                GardenBed(id: 4, stage: .empty, health: .healthy, speciesName: nil)
            ],
            seedsPlanted: 4,
            speciesDiscovered: 2,
            canWaterToday: true,
            hasSunlightToday: true,
            stageTitle: "Young Plant"
        )
    }

    private var featureRow: some View {
        HStack(spacing: 10) {
            ForEach(Array(page.features.enumerated()), id: \.offset) { _, feature in
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [page.accent.opacity(0.28), page.accent.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 44, height: 44)
                        Image(systemName: feature.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(page.accent)
                    }
                    Text(feature.label)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AppVisuals.insetWell)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(
                                    LinearGradient(
                                        colors: [page.accent.opacity(0.3), page.accent.opacity(0.06)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                )
            }
        }
    }
}

private struct OnboardingHeroBanner: View {
    let page: OnboardingPageData

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(page.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipped()

            LinearGradient(
                colors: [
                    page.accent.opacity(0.15),
                    Color("AppBackground").opacity(0.5),
                    Color("AppBackground").opacity(0.92)
                ],
                startPoint: .topLeading,
                endPoint: .bottom
            )

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(page.headline)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(page.tagline)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(AppVisuals.surfaceGradient)
                        .frame(width: 56, height: 56)
                        .overlay(
                            Circle()
                                .stroke(AppVisuals.edgeStroke, lineWidth: 1)
                        )
                        .shadow(color: page.accent.opacity(0.3), radius: 8, y: 4)
                    Image(systemName: page.icon)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(page.accent)
                }
            }
            .padding(16)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [page.accent.opacity(0.45), page.accent.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.22), radius: 10, y: 5)
    }
}
