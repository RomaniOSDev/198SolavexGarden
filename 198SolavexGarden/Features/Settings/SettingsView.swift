import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showResetAlert = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                ScrollView {
                    VStack(spacing: 20) {
                        statsHero

                        VStack(spacing: 0) {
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
                            SettingsCell(title: "Reset All Data", icon: "trash.fill", isDestructive: true) {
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
            .alert("Reset All Data", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) { store.resetAllData(); HapticManager.warning() }
            } message: {
                Text("This will permanently delete all tasks, habits, focus sessions, and progress. This action cannot be undone.")
            }
        }
    }

    private var statsHero: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(spacing: 14) {
                HStack {
                    IconCircle(icon: "chart.bar.doc.horizontal.fill", size: 44, color: Color("AppAccent"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your Stats")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text("Overview of your activity")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer()
                }
                MetricsRow(tiles: [
                    ("tray.full.fill", "\(store.tasks.count + store.habits.count)", "Entries", Color("AppPrimary")),
                    ("clock.fill", "\(store.totalMinutesUsed)m", "Minutes", Color("AppAccent")),
                    ("flame.fill", "\(store.streakDays)d", "Streak", Color("AppPrimary"))
                ])
            }
        }
        .padding(.horizontal, 16)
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
