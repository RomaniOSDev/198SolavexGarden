import SwiftUI

// MARK: - Visual Tokens (static, no animation — GPU-friendly)

enum AppVisuals {
    static let cardRadius: CGFloat = 16
    static let cardShadowColor = Color.black.opacity(0.22)
    static let cardShadowRadius: CGFloat = 7
    static let cardShadowY: CGFloat = 4

    static var surfaceGradient: LinearGradient {
        LinearGradient(
            colors: [Color("AppSurface"), Color("AppBackground").opacity(0.88)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [Color("AppPrimary"), Color("AppPrimary").opacity(0.78)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [Color("AppAccent"), Color("AppAccent").opacity(0.72)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var softHighlight: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.11), Color.clear],
            startPoint: .top,
            endPoint: .center
        )
    }

    static var edgeStroke: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.14), Color.white.opacity(0.03)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var insetWell: LinearGradient {
        LinearGradient(
            colors: [Color("AppBackground").opacity(0.55), Color("AppBackground").opacity(0.28)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct ElevatedSurface: View {
    var cornerRadius: CGFloat = AppVisuals.cardRadius

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppVisuals.surfaceGradient)
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppVisuals.softHighlight)
        }
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(AppVisuals.edgeStroke, lineWidth: 1)
        )
    }
}

extension View {
    func elevatedSurface(cornerRadius: CGFloat = AppVisuals.cardRadius) -> some View {
        background(
            ElevatedSurface(cornerRadius: cornerRadius)
                .shadow(
                    color: AppVisuals.cardShadowColor,
                    radius: AppVisuals.cardShadowRadius,
                    y: AppVisuals.cardShadowY
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

// MARK: - Card & Layout

struct AppCard<Content: View>: View {
    var accent: Color?
    let content: Content

    init(accent: Color? = nil, @ViewBuilder content: () -> Content) {
        self.accent = accent
        self.content = content()
    }

    var body: some View {
        HStack(spacing: 0) {
            if let accent {
                RoundedRectangle(cornerRadius: 2)
                    .fill(
                        LinearGradient(
                            colors: [accent, accent.opacity(0.55)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 4)
                    .padding(.vertical, 8)
            }
            content
                .padding(14)
        }
        .elevatedSurface()
    }
}

struct SectionHeader: View {
    let title: String
    var action: String?
    var onAction: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Spacer()
                if let action, let onAction {
                    Button(action: onAction) {
                        Text(action)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.5), Color("AppAccent").opacity(0.15), Color.clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
        }
    }
}

// MARK: - Metrics

struct MetricTile: View {
    let icon: String
    let value: String
    let label: String
    var accent: Color = Color("AppAccent")

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.28), accent.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accent)
            }
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption2)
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
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
}

struct MetricsRow: View {
    let tiles: [(icon: String, value: String, label: String, accent: Color)]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(tiles.enumerated()), id: \.offset) { _, tile in
                MetricTile(icon: tile.icon, value: tile.value, label: tile.label, accent: tile.accent)
            }
        }
    }
}

// MARK: - Filters & Chips

struct FilterChip: View {
    let title: String
    var count: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.lightTap()
            action()
        }) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.caption.weight(.semibold))
                if let count, count > 0 {
                    Text("\(count)")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color("AppBackground").opacity(0.25) : Color("AppPrimary").opacity(0.2))
                        .clipShape(Capsule())
                }
            }
            .foregroundStyle(isSelected ? Color("AppBackground") : Color("AppTextSecondary"))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(
                        isSelected
                            ? AnyShapeStyle(AppVisuals.primaryGradient)
                            : AnyShapeStyle(AppVisuals.insetWell)
                    )
            )
            .overlay(
                Capsule()
                    .stroke(
                        isSelected ? Color.white.opacity(0.15) : Color("AppTextSecondary").opacity(0.15),
                        lineWidth: 1
                    )
            )
            .shadow(color: isSelected ? Color("AppPrimary").opacity(0.28) : .clear, radius: 6, y: 3)
        }
    }
}

struct CustomSegmentedControl: View {
    let options: [String]
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options.indices, id: \.self) { index in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selection = index
                    }
                    HapticManager.lightTap()
                } label: {
                    Text(options[index])
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selection == index ? Color("AppBackground") : Color("AppTextSecondary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(
                                    selection == index
                                        ? AnyShapeStyle(AppVisuals.primaryGradient)
                                        : AnyShapeStyle(Color.clear)
                                )
                        )
                        .shadow(
                            color: selection == index ? Color("AppPrimary").opacity(0.25) : .clear,
                            radius: 5,
                            y: 2
                        )
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppVisuals.insetWell)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
    }
}

// MARK: - Search & Empty

struct StyledSearchBar: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color("AppTextSecondary"))
            TextField(placeholder, text: $text)
                .foregroundStyle(Color("AppTextPrimary"))
            if !text.isEmpty {
                Button {
                    text = ""
                    HapticManager.lightTap()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppVisuals.insetWell)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(AppVisuals.edgeStroke, lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 3, y: 2)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    var subtitle: String?
    var buttonTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AppPrimary").opacity(0.18), Color("AppSurface")],
                            center: .center,
                            startRadius: 8,
                            endRadius: 52
                        )
                    )
                    .frame(width: 96, height: 96)
                    .overlay(
                        Circle()
                            .stroke(AppVisuals.edgeStroke, lineWidth: 1)
                    )
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppTextSecondary"), Color("AppTextSecondary").opacity(0.65)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color("AppTextPrimary"))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            if let buttonTitle, let action {
                Button(action: action) {
                    Text(buttonTitle)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 40)
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

// MARK: - Tags & Pills

struct TagPill: View {
    let text: String
    var icon: String?
    var style: TagStyle = .neutral

    enum TagStyle {
        case neutral, accent, primary, overdue

        var foreground: Color {
            switch self {
            case .neutral: return Color("AppTextSecondary")
            case .accent: return Color("AppAccent")
            case .primary: return Color("AppPrimary")
            case .overdue: return Color("AppPrimary")
            }
        }

        var background: Color {
            switch self {
            case .neutral: return Color("AppBackground")
            case .accent: return Color("AppAccent").opacity(0.15)
            case .primary: return Color("AppPrimary").opacity(0.15)
            case .overdue: return Color("AppPrimary").opacity(0.2)
            }
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .semibold))
            }
            Text(text)
                .font(.caption2.weight(.medium))
        }
        .foregroundStyle(style.foreground)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(
                    style == .primary || style == .accent
                        ? LinearGradient(
                            colors: [style.background, style.background.opacity(0.65)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(colors: [style.background, style.background], startPoint: .top, endPoint: .bottom)
                )
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(style == .neutral ? 0 : 0.08), lineWidth: 1)
        )
        .clipShape(Capsule())
    }
}

struct IconCircle: View {
    let icon: String
    var size: CGFloat = 44
    var color: Color = Color("AppPrimary")

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.28), color.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(color)
        }
    }
}

// MARK: - Progress Ring

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 5
    var size: CGFloat = 44
    var color: Color = Color("AppAccent")

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color("AppBackground").opacity(0.8), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, progress))
                .stroke(
                    LinearGradient(
                        colors: [color, color.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Screen chrome

struct ScreenHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }
}

struct FloatingAddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.mediumTap()
            action()
        }) {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color("AppBackground"))
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(AppVisuals.primaryGradient)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                        .shadow(color: Color("AppPrimary").opacity(0.45), radius: 10, y: 5)
                )
        }
    }
}

// MARK: - Modifiers

struct PulseHighlightBoolModifier: ViewModifier {
    let isPulsing: Bool

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("AppAccent").opacity(isPulsing ? 0.25 : 0))
            )
            .scaleEffect(isPulsing ? 1.02 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isPulsing)
    }
}

extension View {
    func cardPulse(_ isPulsing: Bool) -> some View {
        modifier(PulseHighlightBoolModifier(isPulsing: isPulsing))
    }
}

enum TabBarMetrics {
    static let insetSpacing: CGFloat = 8
    static let scrollBottomPadding: CGFloat = 28
    static let floatingButtonLift: CGFloat = 20
}

extension View {
    func tabBarScrollPadding() -> some View {
        padding(.bottom, TabBarMetrics.scrollBottomPadding)
    }

    func insetFieldBackground(cornerRadius: CGFloat = 14) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppVisuals.insetWell)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Color("AppPrimary"))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppVisuals.insetWell)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(AppVisuals.primaryGradient, lineWidth: 1.5)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { HapticManager.lightTap() }
            }
    }
}
