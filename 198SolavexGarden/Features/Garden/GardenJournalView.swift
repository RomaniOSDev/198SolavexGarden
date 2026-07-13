import SwiftUI

struct GardenJournalView: View {
    @EnvironmentObject private var store: AppDataStore

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GardenArtBanner(
                    imageName: GardenArt.species,
                    height: 140,
                    title: "Species Archive",
                    subtitle: "Discover plants as your garden matures"
                )
                .padding(.horizontal, 16)

                GardenSceneView(state: store.gardenState, compact: true)
                    .padding(.horizontal, 16)

                rulesCard
                    .padding(.horizontal, 16)

                SectionHeader(title: "Species Collection")
                    .padding(.horizontal, 16)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(GardenSpecies.catalog) { species in
                        SpeciesCell(
                            species: species,
                            isUnlocked: store.unlockedSpecies.contains(where: { $0.id == species.id })
                        )
                    }
                }
                .padding(.horizontal, 16)

                SectionHeader(title: "Growth Journal")
                    .padding(.horizontal, 16)

                if store.gardenJournal.isEmpty {
                    AppCard {
                        Text("Your garden journal is empty. Plant a seed, add sunlight, then water — every action is recorded here.")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .padding(.horizontal, 16)
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(store.gardenJournal.prefix(40)) { event in
                            JournalEventRow(event: event)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 16)
            .tabBarScrollPadding()
        }
    }

    private var rulesCard: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Unique Growth Loop")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("1. Plant seeds  ·  2. Add sunlight  ·  3. Water habits  ·  4. Avoid wilt")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                HStack(spacing: 8) {
                    TagPill(text: store.gardenState.season.title, icon: store.gardenState.season.icon, style: .accent)
                    TagPill(text: store.gardenState.health.title, style: store.gardenState.isWilted ? .overdue : .primary)
                    TagPill(text: "\(store.gardenState.speciesDiscovered) species", icon: "star.fill", style: .accent)
                }
            }
        }
    }
}

struct SpeciesCell: View {
    let species: GardenSpecies
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        isUnlocked
                            ? LinearGradient(colors: [Color("AppPrimary").opacity(0.25), Color("AppAccent").opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [Color("AppBackground").opacity(0.5), Color("AppBackground").opacity(0.3)], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 56, height: 56)
                Image(systemName: species.iconName)
                    .font(.title3)
                    .foregroundStyle(isUnlocked ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.35))
            }

            Text(isUnlocked ? species.name : "???")
                .font(.caption.weight(.bold))
                .foregroundStyle(isUnlocked ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(isUnlocked ? species.lore : species.unlockHint)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(ElevatedSurface(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isUnlocked ? Color("AppPrimary").opacity(0.35) : Color.white.opacity(0.05), lineWidth: 1)
        )
        .opacity(isUnlocked ? 1 : 0.75)
    }
}

struct JournalEventRow: View {
    let event: GardenJournalEvent

    var body: some View {
        AppCard(accent: accentColor) {
            HStack(alignment: .top, spacing: 12) {
                IconCircle(icon: event.kind.icon, size: 36, color: accentColor)
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(event.detail)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(event.date, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary").opacity(0.7))
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var accentColor: Color {
        switch event.kind {
        case .planted, .speciesUnlocked, .recovered: return Color("AppPrimary")
        case .sunlight, .seasonNote: return Color("AppAccent")
        case .watered: return Color("AppAccent")
        case .wateredBlocked, .wilted: return Color("AppPrimary")
        }
    }
}
