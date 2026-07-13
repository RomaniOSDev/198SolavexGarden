import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showResetAlert = false
    @State private var showAbout = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                ScrollView {
                    VStack(spacing: 20) {
                        gardenHero

                        VStack(spacing: 0) {
                            SettingsCell(title: "About Solavex Garden", icon: "leaf.fill", iconColor: Color("AppAccent")) {
                                showAbout = true
                            }
                        }
                        .elevatedSurface()
                        .padding(.horizontal, 16)

                        VStack(spacing: 0) {
                            gardenReminderToggle
                            divider
                            SettingsCell(title: "Rate Us", icon: "star.fill", iconColor: Color("AppAccent")) {
                                rateApp()
                            }
                            divider
                            SettingsCell(title: "Privacy Policy", icon: "hand.raised.fill") {
                                openPrivacyPolicy()
                            }
                            divider
                            SettingsCell(title: "Terms", icon: "doc.text.fill") {
                                openTerms()
                            }
                            divider
                            SettingsCell(title: "Reset Garden", icon: "trash.fill", isDestructive: true) {
                                showResetAlert = true
                            }
                        }
                        .elevatedSurface()
                        .padding(.horizontal, 16)

                        Text("Version \(appVersion)")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .padding(.top, 4)
                    }
                    .padding(.vertical, 16)
                    .tabBarScrollPadding()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showAbout) { AboutGardenView() }
            .alert("Reset Garden", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) { store.resetAllData(); HapticManager.warning() }
            } message: {
                Text("This will permanently clear your garden, seeds, habits, sunlight sessions, and all progress.")
            }
        }
    }

    private var gardenHero: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(spacing: 14) {
                HStack {
                    Image(GardenArt.icon)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color("AppPrimary").opacity(0.35), lineWidth: 1))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.gardenState.stageTitle)
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text("\(Int(store.gardenState.vitality * 100))% garden vitality")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer()
                }
                MetricsRow(tiles: [
                    ("leaf.fill", "\(store.gardenState.seedsPlanted)", "Seeds", Color("AppPrimary")),
                    ("drop.fill", "\(store.habits.count)", "Habits", Color("AppAccent")),
                    ("sun.max.fill", "\(store.totalFocusSeconds / 60)m", "Sunlight", Color("AppPrimary"))
                ])
            }
        }
        .padding(.horizontal, 16)
    }

    private var gardenReminderToggle: some View {
        Toggle(isOn: Binding(
            get: { store.gardenRemindersEnabled },
            set: { enabled in
                if enabled {
                    GardenNotificationService.requestAuthorization { granted in
                        store.gardenRemindersEnabled = granted
                    }
                } else {
                    store.gardenRemindersEnabled = false
                }
            }
        )) {
            HStack(spacing: 14) {
                IconCircle(icon: "bell.fill", size: 40, color: Color("AppAccent"))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Water Reminders")
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("Daily alert to check in on habits")
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
        .tint(Color("AppPrimary"))
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color("AppBackground"))
            .frame(height: 1)
            .padding(.leading, 68)
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func openPrivacyPolicy() {
        if let url = AppLinks.privacyPolicy.url {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = AppLinks.termsOfService.url {
            UIApplication.shared.open(url)
        }
    }
}

struct AboutGardenView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()
                ScrollView {
                    VStack(spacing: 16) {
                        AppCard(accent: Color("AppAccent")) {
                            VStack(alignment: .leading, spacing: 14) {
                                Text("What Makes Solavex Garden Different")
                                    .font(.headline)
                                    .foregroundStyle(Color("AppTextPrimary"))

                                aboutRow(
                                    icon: "leaf.fill",
                                    title: "Living Garden",
                                    text: "Your home screen shows a garden that grows based on real activity — not a generic dashboard."
                                )
                                aboutRow(
                                    icon: "leaf.arrow.circlepath",
                                    title: "Seeds from Tasks",
                                    text: "Every completed task plants a seed. Your seed bed tracks what you've accomplished."
                                )
                                aboutRow(
                                    icon: "drop.fill",
                                    title: "Water with Habits",
                                    text: "Daily habit check-ins water your plants. Miss a day and vitality drops visibly."
                                )
                                aboutRow(
                                    icon: "sun.max.fill",
                                    title: "Sunlight Sessions",
                                    text: "Focus timers provide sunlight. More focused minutes mean a brighter, healthier garden."
                                )
                                aboutRow(
                                    icon: "star.fill",
                                    title: "Discover Species",
                                    text: "Unlock garden milestones as you grow — from first sprout to master gardener."
                                )
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color("AppPrimary"))
                }
            }
        }
    }

    private func aboutRow(icon: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconCircle(icon: icon, size: 36, color: Color("AppPrimary"))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(text)
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
