import SwiftUI

struct GradientBackground: View {
    @EnvironmentObject var postureManager: PostureManager

    var body: some View {
        ZStack {
            // Base dark gradient
            LinearGradient(
                colors: [
                    Color.postureDarkBlue,
                    Color.postureMidBlue,
                    Color.postureLightBlue
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Subtle animated overlay when slouching
            if postureManager.isSlouching {
                RadialGradient(
                    colors: [
                        Color.red.opacity(0.15),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 400
                )
                .ignoresSafeArea()
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.5), value: postureManager.isSlouching)
            }

            // Decorative mesh gradients
            GeometryReader { geometry in
                Circle()
                    .fill(Color.postureAccent.opacity(0.08))
                    .frame(width: geometry.size.width * 0.8)
                    .blur(radius: 100)
                    .offset(x: -geometry.size.width * 0.3, y: -geometry.size.height * 0.4)

                Circle()
                    .fill(Color.postureAccentDim.opacity(0.06))
                    .frame(width: geometry.size.width * 0.6)
                    .blur(radius: 80)
                    .offset(x: geometry.size.width * 0.4, y: geometry.size.height * 0.3)
            }
            .allowsHitTesting(false)
        }
    }
}

// Preview
#Preview {
    GradientBackground()
        .environmentObject(PostureManager.shared)
}