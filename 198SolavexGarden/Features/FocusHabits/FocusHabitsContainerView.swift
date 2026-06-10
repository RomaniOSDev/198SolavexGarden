import SwiftUI

struct FocusHabitsContainerView: View {
    @State private var selectedSegment = 0

    var body: some View {
        VStack(spacing: 0) {
            CustomSegmentedControl(
                options: ["Sun Sessions", "Watering"],
                selection: $selectedSegment
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                LinearGradient(
                    colors: [Color("AppBackground"), Color("AppSurface").opacity(0.4)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            if selectedSegment == 0 {
                FocusView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HabitsView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
