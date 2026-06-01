import SwiftUI

enum HomeWidgetKind: String, CaseIterable, Identifiable {
    case focus
    case tasks
    case habits
    case plan
    case streak
    case quickActions

    var id: String { rawValue }
}

struct HomeWidgetLayout {
    static let defaultOrder: [HomeWidgetKind] = [
        .focus, .plan, .tasks, .habits, .streak, .quickActions
    ]
}

struct HomeWidgetCard<Content: View>: View {
    let title: String
    var subtitle: String?
    var imageName: String?
    var accent: Color = Color("AppAccent")
    let content: Content
    var onTap: (() -> Void)?

    init(
        title: String,
        subtitle: String? = nil,
        imageName: String? = nil,
        accent: Color = Color("AppAccent"),
        onTap: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.imageName = imageName
        self.accent = accent
        self.onTap = onTap
        self.content = content()
    }

    var body: some View {
        Group {
            if let onTap {
                Button {
                    HapticManager.lightTap()
                    onTap()
                } label: { cardBody }
                .buttonStyle(.plain)
            } else {
                cardBody
            }
        }
    }

    private var cardBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let imageName {
                ZStack(alignment: .bottomLeading) {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 110)
                        .clipped()

                    LinearGradient(
                        colors: [.clear, Color("AppSurface").opacity(0.95)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 110)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                        if let subtitle {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }
                    .padding(12)
                }
            } else {
                HStack {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(accent)
                        .frame(width: 4, height: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                        if let subtitle {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)
            }

            content
                .padding(14)
        }
        .background(
            ElevatedSurface(cornerRadius: 18)
                .shadow(color: AppVisuals.cardShadowColor, radius: 9, y: 5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [accent.opacity(0.35), accent.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

struct HomeHeroBanner: View {
    let greeting: String
    let dateText: String
    let streak: Int

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image("home_hero_banner")
                .resizable()
                .scaledToFill()
                .frame(height: 160)
                .clipped()

            LinearGradient(
                colors: [Color("AppBackground").opacity(0.1), Color("AppBackground").opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(greeting)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(dateText)
                        .font(.subheadline)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                Spacer()
                VStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundStyle(Color("AppPrimary"))
                    Text("\(streak)")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("day streak")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AppVisuals.surfaceGradient)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppVisuals.softHighlight)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(AppVisuals.edgeStroke, lineWidth: 1)
                        )
                )
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
            }
            .padding(16)
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.4), Color("AppAccent").opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
    }
}

struct HomeQuickActionGrid: View {
    let onAddTask: () -> Void
    let onStartFocus: () -> Void
    let onAddHabit: () -> Void
    let onDailyPlan: () -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            quickButton(icon: "plus.circle.fill", label: "Add Task", color: Color("AppPrimary"), action: onAddTask)
            quickButton(icon: "play.circle.fill", label: "Start Focus", color: Color("AppAccent"), action: onStartFocus)
            quickButton(icon: "leaf.circle.fill", label: "Add Habit", color: Color("AppAccent"), action: onAddHabit)
            quickButton(icon: "sun.max.fill", label: "Daily Plan", color: Color("AppPrimary"), action: onDailyPlan)
        }
    }

    private func quickButton(icon: String, label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            HapticManager.lightTap()
            action()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppVisuals.insetWell)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [color.opacity(0.35), color.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: color.opacity(0.12), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
    }
}

struct MiniBarChart: View {
    let values: [Int]
    var barColor: Color = Color("AppAccent")

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(values.indices, id: \.self) { i in
                let maxVal = max(values.max() ?? 1, 1)
                let height = max(4, CGFloat(values[i]) / CGFloat(maxVal) * 48)
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                barColor.opacity(i == values.count - 1 ? 1 : 0.55),
                                barColor.opacity(i == values.count - 1 ? 0.7 : 0.35)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
            }
        }
        .frame(height: 52)
    }
}
