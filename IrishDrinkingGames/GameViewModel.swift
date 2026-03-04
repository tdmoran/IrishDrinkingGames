import SwiftUI

@MainActor
final class GameViewModel: ObservableObject {
    // MARK: - Published State
    @Published var phase: GamePhase = .home
    @Published var players: [Player] = []
    @Published var selectedCategory: Category? = nil
    @Published var secretWord: String = ""
    @Published var currentPlayerIndex: Int = 0
    @Published var drinkingMode: Bool = true
    @Published var roundNumber: Int = 1
    @Published var penalties: [DrinkingPenalty] = []
    @Published var impostorCaught: Bool = false
    @Published var newPlayerName: String = ""

    let categories = Category.allCategories

    // MARK: - Computed Properties

    var currentPlayer: Player? {
        guard currentPlayerIndex >= 0 && currentPlayerIndex < players.count else { return nil }
        return players[currentPlayerIndex]
    }

    var impostorPlayer: Player? {
        players.first(where: { $0.isImpostor })
    }

    var allCluesSubmitted: Bool {
        players.allSatisfy { !$0.clue.isEmpty }
    }

    var allVotesSubmitted: Bool {
        players.allSatisfy { $0.votedForId != nil }
    }

    var mostVotedPlayer: Player? {
        guard allVotesSubmitted else { return nil }
        // Count votes for each player
        var voteCounts: [UUID: Int] = [:]
        for player in players {
            if let votedId = player.votedForId {
                voteCounts[votedId, default: 0] += 1
            }
        }
        // Find player with most votes
        guard let topId = voteCounts.max(by: { $0.value < $1.value })?.key else { return nil }
        return players.first(where: { $0.id == topId })
    }

    // MARK: - Navigation

    func goTo(_ phase: GamePhase) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            self.phase = phase
        }
    }

    func goBack() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            switch phase {
            case .home: break
            case .playerSetup: phase = .home
            case .categorySelection: phase = .playerSetup
            case .wordReveal: phase = .categorySelection
            case .clueInput: phase = .wordReveal
            case .voting: phase = .clueInput
            case .results: phase = .home
            }
        }
    }

    // MARK: - Player Management

    func addPlayer() {
        let trimmed = newPlayerName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, players.count < 10 else { return }
        // Prevent duplicate names
        guard !players.contains(where: { $0.name.lowercased() == trimmed.lowercased() }) else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            players.append(Player(name: trimmed))
        }
        newPlayerName = ""
    }

    func removePlayer(at index: Int) {
        guard index < players.count else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            players.remove(at: index)
        }
    }

    // MARK: - Game Setup

    func selectCategory(_ category: Category) {
        selectedCategory = category
    }

    func startWordAssignment() {
        guard let category = selectedCategory else { return }
        // Pick a random word
        secretWord = category.words.randomElement() ?? "Shamrock"

        // Reset all players
        for i in players.indices {
            players[i].isImpostor = false
            players[i].assignedWord = secretWord
            players[i].clue = ""
            players[i].votedForId = nil
            players[i].votesReceived = 0
        }

        // Randomly assign impostor
        let impostorIndex = Int.random(in: 0..<players.count)
        players[impostorIndex].isImpostor = true
        players[impostorIndex].assignedWord = ""

        // Shuffle player order for reveal
        players.shuffle()
        currentPlayerIndex = 0

        goTo(.wordReveal)
    }

    // MARK: - Clue Phase

    func submitClue(_ clue: String) {
        guard currentPlayerIndex < players.count else { return }
        let sanitized = clue.trimmingCharacters(in: .whitespaces)
            .components(separatedBy: .whitespaces).first ?? ""
        players[currentPlayerIndex].clue = sanitized

        if currentPlayerIndex < players.count - 1 {
            currentPlayerIndex += 1
        } else {
            // All clues submitted, move to voting
            currentPlayerIndex = 0
            goTo(.voting)
        }
    }

    func startCluePhase() {
        currentPlayerIndex = 0
        goTo(.clueInput)
    }

    // MARK: - Voting Phase

    func submitVote(votedForId: UUID) {
        guard currentPlayerIndex < players.count else { return }
        // Can't vote for yourself
        guard players[currentPlayerIndex].id != votedForId else { return }
        players[currentPlayerIndex].votedForId = votedForId

        if currentPlayerIndex < players.count - 1 {
            currentPlayerIndex += 1
        } else {
            // All votes in, calculate results
            calculateResults()
        }
    }

    func startVoting() {
        currentPlayerIndex = 0
        goTo(.voting)
    }

    // MARK: - Results

    private func calculateResults() {
        // Count votes
        for i in players.indices {
            players[i].votesReceived = players.filter { $0.votedForId == players[i].id }.count
        }

        // Check if impostor was caught
        if let most = mostVotedPlayer {
            impostorCaught = most.isImpostor
        }

        // Calculate scores
        for i in players.indices {
            if players[i].isImpostor {
                // Impostor scores if NOT caught
                players[i].score += impostorCaught ? 0 : 3
            } else {
                // Regular players score if they voted for the impostor
                if let impostor = impostorPlayer, players[i].votedForId == impostor.id {
                    players[i].score += 2
                }
            }
        }

        // Calculate drinking penalties
        penalties = []
        if drinkingMode {
            if impostorCaught {
                if let impostor = impostorPlayer {
                    penalties.append(DrinkingPenalty(
                        playerName: impostor.name,
                        sips: 4,
                        reason: "Caught as the Impostor"
                    ))
                }
            } else {
                for player in players where !player.isImpostor {
                    penalties.append(DrinkingPenalty(
                        playerName: player.name,
                        sips: 2,
                        reason: "Failed to catch the Impostor"
                    ))
                }
            }

            // Wrong voters drink
            if let impostor = impostorPlayer {
                for player in players where !player.isImpostor {
                    if player.votedForId != impostor.id {
                        penalties.append(DrinkingPenalty(
                            playerName: player.name,
                            sips: 1,
                            reason: "Voted for the wrong person"
                        ))
                    }
                }
            }
        }

        goTo(.results)
    }

    // MARK: - Reset

    func playAgain() {
        // Keep players and scores, reset round state
        for i in players.indices {
            players[i].isImpostor = false
            players[i].assignedWord = ""
            players[i].clue = ""
            players[i].votedForId = nil
            players[i].votesReceived = 0
        }
        selectedCategory = nil
        secretWord = ""
        currentPlayerIndex = 0
        penalties = []
        impostorCaught = false
        roundNumber += 1
        goTo(.categorySelection)
    }

    func resetGame() {
        players = []
        selectedCategory = nil
        secretWord = ""
        currentPlayerIndex = 0
        penalties = []
        impostorCaught = false
        roundNumber = 1
        newPlayerName = ""
        goTo(.home)
    }
}
