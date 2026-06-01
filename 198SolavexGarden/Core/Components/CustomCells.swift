import SwiftUI

// MARK: - Task Cell

struct TaskCell: View {
    let task: TaskItem
    let isPulsing: Bool
    var onComplete: (() -> Void)?
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            HapticManager.lightTap()
            onTap?()
        } label: {
            AppCard(accent: priorityColor) {
                HStack(alignment: .top, spacing: 12) {
                    Button {
                        onComplete?()
                    } label: {
                        ZStack {
                            Circle()
                                .stroke(task.isComplete ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.4), lineWidth: 2)
                                .frame(width: 26, height: 26)
                            if task.isComplete {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color("AppPrimary"))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(task.isComplete || onComplete == nil)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(task.title)
                                .font(.body.weight(.medium))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .strikethrough(task.isComplete)
                                .opacity(task.isComplete ? 0.55 : 1)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            if !task.subtasks.isEmpty {
                                ProgressRing(progress: task.subtaskProgress, lineWidth: 3, size: 32)
                                    .overlay(
                                        Text("\(task.subtasks.filter(\.isComplete).count)")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(Color("AppAccent"))
                                    )
                            }
                        }

                        HStack(spacing: 6) {
                            TagPill(text: task.category)
                            TagPill(text: task.priority.rawValue, style: priorityTagStyle)
                            if task.recurrence != .none {
                                TagPill(text: "Repeat", icon: "repeat", style: .accent)
                            }
                            if let label = task.dueDateLabel {
                                TagPill(
                                    text: label,
                                    icon: task.isOverdue ? "exclamationmark.circle" : "calendar",
                                    style: task.isOverdue ? .overdue : .accent
                                )
                            }
                        }

                        if !task.notes.isEmpty {
                            Text(task.notes)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                                .lineLimit(2)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .cardPulse(isPulsing)
    }

    private var priorityColor: Color {
        switch task.priority {
        case .low: return Color("AppTextSecondary")
        case .medium: return Color("AppAccent")
        case .high: return Color("AppPrimary")
        }
    }

    private var priorityTagStyle: TagPill.TagStyle {
        switch task.priority {
        case .low: return .neutral
        case .medium: return .accent
        case .high: return .primary
        }
    }
}

// MARK: - Habit Cell

struct HabitCell: View {
    let habit: Habit
    let isCompletedToday: Bool
    let streak: Int
    let isPulsing: Bool
    let onToggle: () -> Void

    var body: some View {
        AppCard(accent: isCompletedToday ? Color("AppPrimary") : Color("AppAccent")) {
            HStack(spacing: 14) {
                Button(action: onToggle) {
                    ZStack {
                        if habit.frequency == .weekly {
                            ProgressRing(
                                progress: habit.weeklyProgress,
                                lineWidth: 3,
                                size: 48,
                                color: Color("AppAccent")
                            )
                        } else {
                            Circle()
                                .stroke(Color("AppTextSecondary").opacity(0.3), lineWidth: 2)
                                .frame(width: 48, height: 48)
                        }
                        Image(systemName: isCompletedToday ? "checkmark" : habit.category.iconName)
                            .font(.system(size: isCompletedToday ? 18 : 16, weight: .semibold))
                            .foregroundStyle(isCompletedToday ? Color("AppPrimary") : Color("AppAccent"))
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 6) {
                    Text(habit.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))

                    HStack(spacing: 6) {
                        TagPill(text: habit.category.rawValue, icon: habit.category.iconName, style: .accent)
                        if habit.frequency == .weekly {
                            TagPill(
                                text: "\(habit.completionsThisWeek())/\(habit.weeklyTarget) week",
                                icon: "target",
                                style: .primary
                            )
                        } else {
                            TagPill(text: "\(streak)d streak", icon: "flame.fill", style: .primary)
                        }
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color("AppTextSecondary").opacity(0.5))
            }
        }
        .cardPulse(isPulsing)
    }
}

// MARK: - Focus Session Cell

struct FocusSessionCell: View {
    let session: FocusSession

    var body: some View {
        AppCard(accent: session.sessionType == .work ? Color("AppAccent") : Color("AppTextSecondary")) {
            HStack(spacing: 14) {
                IconCircle(
                    icon: session.sessionType == .work ? "brain.head.profile" : "cup.and.saucer.fill",
                    size: 44,
                    color: session.sessionType == .work ? Color("AppAccent") : Color("AppTextSecondary")
                )

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.sessionType.displayName)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(session.timestamp, style: .date)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                    if !session.note.isEmpty {
                        Text(session.note)
                            .font(.caption)
                            .foregroundStyle(Color("AppTextPrimary").opacity(0.8))
                            .italic()
                            .lineLimit(2)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatDuration(session.duration))
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(Color("AppAccent"))
                    Text("duration")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
    }

    private func formatDuration(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Settings Cell

struct SettingsCell: View {
    let title: String
    let icon: String
    var iconColor: Color = Color("AppPrimary")
    var isDestructive: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.lightTap()
            action()
        }) {
            HStack(spacing: 14) {
                IconCircle(icon: icon, size: 40, color: isDestructive ? Color("AppPrimary") : iconColor)
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(isDestructive ? Color("AppPrimary") : Color("AppTextPrimary"))
                Spacer()
                if !isDestructive {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppTextSecondary").opacity(0.5))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Achievement Cell

struct AchievementCell: View {
    let achievement: Achievement
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        isUnlocked
                            ? Color("AppPrimary").opacity(0.2)
                            : Color("AppBackground").opacity(0.6)
                    )
                    .frame(width: 60, height: 60)
                if isUnlocked {
                    Circle()
                        .stroke(Color("AppPrimary").opacity(0.4), lineWidth: 2)
                        .frame(width: 60, height: 60)
                }
                Image(systemName: achievement.iconName)
                    .font(.title2)
                    .foregroundStyle(isUnlocked ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.35))
            }

            Text(achievement.title)
                .font(.caption.weight(.bold))
                .foregroundStyle(isUnlocked ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(
            ZStack {
                ElevatedSurface(cornerRadius: 16)
                if isUnlocked {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [Color("AppPrimary").opacity(0.12), Color.clear],
                                center: .top,
                                startRadius: 0,
                                endRadius: 120
                            )
                        )
                }
            }
            .shadow(
                color: isUnlocked ? Color("AppPrimary").opacity(0.2) : AppVisuals.cardShadowColor,
                radius: isUnlocked ? 8 : AppVisuals.cardShadowRadius,
                y: AppVisuals.cardShadowY
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    isUnlocked
                        ? LinearGradient(
                            colors: [Color("AppPrimary").opacity(0.45), Color("AppPrimary").opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(
                            colors: [Color.white.opacity(0.06), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                    lineWidth: 1
                )
        )
        .opacity(isUnlocked ? 1 : 0.7)
    }
}

// MARK: - Template Cell

struct TemplateCell: View {
    let template: TaskTemplate

    var body: some View {
        AppCard(accent: Color("AppAccent")) {
            HStack(spacing: 14) {
                IconCircle(icon: "doc.text.fill", size: 44, color: Color("AppAccent"))
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(template.notes)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(2)
                    HStack(spacing: 6) {
                        TagPill(text: template.category)
                        TagPill(text: "\(template.subtaskTitles.count) steps", icon: "list.bullet", style: .accent)
                    }
                }
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color("AppPrimary"))
            }
        }
    }
}

// MARK: - Daily Plan Cell

struct DailyPlanCell: View {
    let task: TaskItem
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            AppCard(accent: isSelected ? Color("AppPrimary") : nil) {
                HStack(spacing: 12) {
                    Image(systemName: isSelected ? "star.fill" : "star")
                        .font(.title3)
                        .foregroundStyle(isSelected ? Color("AppPrimary") : Color("AppTextSecondary"))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(task.title)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color("AppTextPrimary"))
                        HStack(spacing: 6) {
                            TagPill(text: task.priority.rawValue, style: .primary)
                            if let label = task.dueDateLabel {
                                TagPill(text: label, icon: "calendar", style: .accent)
                            }
                        }
                    }
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.4))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Review Task Cell

struct ReviewTaskCell: View {
    let task: TaskItem
    var showMoveButton: Bool = false
    var onMove: (() -> Void)?

    var body: some View {
        AppCard(accent: task.isComplete ? Color("AppPrimary") : Color("AppAccent")) {
            HStack {
                Image(systemName: task.isComplete ? "checkmark.circle.fill" : "circle.dashed")
                    .foregroundStyle(task.isComplete ? Color("AppPrimary") : Color("AppTextSecondary"))
                Text(task.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .strikethrough(task.isComplete)
                Spacer()
                if showMoveButton, let onMove {
                    Button("Tomorrow") {
                        HapticManager.lightTap()
                        onMove()
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color("AppPrimary"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color("AppPrimary").opacity(0.15))
                    .clipShape(Capsule())
                }
            }
        }
    }
}

// MARK: - Preset Cell

struct FocusPresetCell: View {
    let preset: FocusPreset
    let isActive: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.lightTap()
            onSelect()
        }) {
            AppCard(accent: isActive ? Color("AppPrimary") : Color("AppAccent")) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(preset.name)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text("\(preset.workDurationSec / 60)m focus · \(preset.breakDurationSec / 60)m break")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer()
                    if isActive {
                        TagPill(text: "Active", style: .primary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Info Banner

struct InfoBanner: View {
    let icon: String
    let title: String
    let message: String
    var primaryAction: String?
    var secondaryAction: String?
    var onPrimary: (() -> Void)?
    var onSecondary: (() -> Void)?
    var onDismiss: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                IconCircle(icon: icon, size: 36, color: Color("AppPrimary"))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                Spacer()
                if let onDismiss {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(width: 28, height: 28)
                    }
                }
            }
            if primaryAction != nil || secondaryAction != nil {
                HStack(spacing: 10) {
                    if let secondaryAction, let onSecondary {
                        Button(secondaryAction, action: onSecondary)
                            .buttonStyle(SecondaryButtonStyle())
                            .frame(maxWidth: .infinity)
                    }
                    if let primaryAction, let onPrimary {
                        Button(primaryAction, action: onPrimary)
                            .buttonStyle(PrimaryButtonStyle())
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(14)
        .background(
            ZStack {
                ElevatedSurface(cornerRadius: 16)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary").opacity(0.08), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .shadow(color: Color("AppPrimary").opacity(0.15), radius: 6, y: 3)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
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
}
