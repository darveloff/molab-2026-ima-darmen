import SwiftUI

// The Renew mascot that gently floats up and down.
// Use it anywhere: MascotView() or MascotView(size: 80)
struct MascotView: View {
    var size: CGFloat = 120                 // how big it is (you can change it when you use it)
    
    @State private var isFloating = false   // flips to true to start the animation
    
    // True if the user turned on "Reduce Motion" in iPhone settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        Image("RenewMascot")                       // the image from Assets
            .resizable()
            .scaledToFit()                         // keep its shape, never stretch it
            .frame(width: size, height: size)
            .offset(y: isFloating ? -6 : 6)        // move up and down
            .scaleEffect(isFloating ? 1.03 : 0.97) // grow and shrink a tiny bit, like breathing
            .accessibilityLabel("Renew mascot")
            .onAppear {
                // Respect the accessibility setting: no animation if Reduce Motion is on
                if reduceMotion { return }
                
                // Slowly go back and forth, forever
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    isFloating = true
                }
            }
    }
}

#Preview {
    MascotView(size: 200)
        .padding()
        .background(Theme.background)
}
