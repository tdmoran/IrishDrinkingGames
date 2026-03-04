import SwiftUI

@main
struct IrishDrinkingGamesApp: App {
    @StateObject private var gameVM = GameViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ZStack {
                    Theme.background.ignoresSafeArea()

                    switch gameVM.phase {
                    case .home:
                        HomeView()
                    case .playerSetup:
                        PlayerSetupView()
                    case .categorySelection:
                        CategorySelectionView()
                    case .wordReveal:
                        WordRevealView()
                    case .clueInput:
                        ClueInputView()
                    case .voting:
                        VotingView()
                    case .results:
                        ResultsView()
                    }
                }
                .animation(.easeInOut(duration: 0.4), value: gameVM.phase)
            }
            .environmentObject(gameVM)
            .preferredColorScheme(.dark)
        }
    }
}
