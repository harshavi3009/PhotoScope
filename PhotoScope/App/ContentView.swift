import SwiftUI

/// Placeholder first screen. Replaced by the real screens in Stage 1.
struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo.stack")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("PhotoScope")
                .font(.largeTitle.bold())
            Text("Private, on-device photo size analyser.\nNothing here yet.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
