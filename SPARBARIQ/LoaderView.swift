import SwiftUI

struct LaunchLoadingView: View {
    
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                
                Image("sparbarLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220)
                    .opacity(isAnimating ? 1 : 0.6)
                    .scaleEffect(isAnimating ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isAnimating)
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.3)
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}
