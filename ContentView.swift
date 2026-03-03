import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        Group {
            if viewModel.showOnboarding {
                OnboardingView(viewModel: viewModel)
            } else {
                MainView(viewModel: viewModel)
            }
        }
    }
}

#Preview {
    ContentView()
}
