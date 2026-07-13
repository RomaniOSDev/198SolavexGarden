import SwiftUI

struct AchievementBannerView: View {
    let achievement: Achievement
    @State private var appeared = false

    var body: some View {
        HStack(spacing: 14) {
            IconCircle(icon: achievement.iconName, size: 44, color: Color("AppPrimary"))

            VStack(alignment: .leading, spacing: 3) {
                Text("Species Unlocked")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color("AppTextSecondary"))
                Text(GardenSpecies.species(forAchievementID: achievement.id)?.name ?? achievement.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
            }

            Spacer()

            Image(systemName: "star.fill")
                .foregroundStyle(Color("AppAccent"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            ZStack {
                ElevatedSurface(cornerRadius: 16)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary").opacity(0.1), Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .shadow(color: Color("AppPrimary").opacity(0.25), radius: 10, y: 5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary").opacity(0.5), Color("AppAccent").opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 16)
        .offset(y: appeared ? 0 : -100)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { appeared = true }
        }
    }
}
