import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showDailyPlanning = false
    @State private var showEndOfDayReview = false

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                GardenJournalView()
            }
            .navigationTitle("Harvest Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showEndOfDayReview = true
                    } label: {
                        IconCircle(icon: "moon.stars.fill", size: 36, color: Color("AppAccent"))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showDailyPlanning = true
                    } label: {
                        IconCircle(icon: "leaf.fill", size: 36, color: Color("AppPrimary"))
                    }
                }
            }
            .sheet(isPresented: $showDailyPlanning) { DailyPlanningView() }
            .sheet(isPresented: $showEndOfDayReview) { EndOfDayReviewView() }
        }
    }
}

struct SummaryMetricView: View {
    let title: String
    let value: String

    var body: some View {
        MetricTile(icon: "circle.fill", value: value, label: title)
    }
}
