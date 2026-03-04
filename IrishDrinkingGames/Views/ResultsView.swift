import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var revealStage = 0 // 0: hidden, 1: votes, 2: impostor, 3: full
    @State private var confettiTrigger = false

    var body: some View {
        ZStack {
            AnimatedBackground()

            // Confetti-like particles on success
            if vm.impostorCaught && revealStage >= 2 {
                ForEach(0..<20, id: \.self) { i in
                    ConfettiPiece(index: i)
                }
            }

            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 24)

                    // MARK: - Stage 1: Vote Tally
                    if revealStage >= 1 {
                        VStack(spacing: 16) {
                            PhaseHeader(
                                icon: "chart.bar.fill",
                                title: "Vote Results",
                                subtitle: "Here's how everyone voted"
                            )

                            ForEach(vm.players.sorted(by: { $0.votesReceived > $1.votesReceived })) { player in
                                VoteTallyRow(player: player, maxVotes: vm.players.map(\.votesReceived).max() ?? 1)
                            }
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    // MARK: - Stage 2: Impostor Reveal
                    if revealStage >= 2 {
                        VStack(spacing: 16) {
                            Divider().overlay(Theme.cream.opacity(0.1)).padding(.vertical, 8)

                            if vm.impostorCaught {
                                // Caught!
                                VStack(spacing: 12) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 56))
                                        .foregroundStyle(Theme.emerald)
                                        .symbolEffect(.bounce, value: revealStage)

                                    Text("Impostor Caught!")
                                        .font(.system(size: 28, weight: .black, design: .rounded))
                                        .foregroundStyle(Theme.emerald)
                                }
                            } else {
                                // Escaped!
                                VStack(spacing: 12) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 56))
                                        .foregroundStyle(Theme.danger)
                                        .symbolEffect(.bounce, value: revealStage)

                                    Text("Impostor Escaped!")
                                        .font(.system(size: 28, weight: .black, design: .rounded))
                                        .foregroundStyle(Theme.danger)
                                }
                            }

                            // Impostor identity
                            if let impostor = vm.impostorPlayer {
                                GameCard {
                                    HStack(spacing: 14) {
                                        ZStack {
                                            Circle()
                                                .fill(Theme.danger.opacity(0.2))
                                                .frame(width: 50, height: 50)
                                            Image(systemName: "theatermasks.fill")
                                                .font(.title2)
                                                .foregroundStyle(Theme.danger)
                                        }

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("The Impostor was")
                                                .font(.caption)
                                                .foregroundStyle(Theme.creamSecondary)
                                            Text(impostor.name)
                                                .font(.title2.weight(.bold))
                                                .foregroundStyle(Theme.cream)
                                        }
                                        Spacer()
                                    }
                                }
                            }

                            // The word
                            GameCard {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(Theme.gold.opacity(0.2))
                                            .frame(width: 50, height: 50)
                                        Image(systemName: "textformat")
                                            .font(.title2)
                                            .foregroundStyle(Theme.gold)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("The secret word was")
                                            .font(.caption)
                                            .foregroundStyle(Theme.creamSecondary)
                                        Text(vm.secretWord)
                                            .font(.title2.weight(.bold))
                                            .foregroundStyle(Theme.gold)
                                    }
                                    Spacer()
                                }
                            }
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    // MARK: - Stage 3: Scores & Drinking
                    if revealStage >= 3 {
                        VStack(spacing: 16) {
                            Divider().overlay(Theme.cream.opacity(0.1)).padding(.vertical, 8)

                            // Scoreboard
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "trophy.fill")
                                        .foregroundStyle(Theme.gold)
                                    Text("Scoreboard")
                                        .font(.headline)
                                        .foregroundStyle(Theme.cream)
                                    Spacer()
                                    Text("Round \(vm.roundNumber)")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Theme.creamSecondary)
                                }

                                ForEach(vm.players.sorted(by: { $0.score > $1.score })) { player in
                                    ScoreRow(player: player)
                                }
                            }
                            .padding(20)
                            .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                            )

                            // Drinking Penalties
                            if vm.drinkingMode && !vm.penalties.isEmpty {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: "mug.fill")
                                            .foregroundStyle(Theme.amber)
                                        Text("Drink Up!")
                                            .font(.headline)
                                            .foregroundStyle(Theme.cream)
                                        Spacer()
                                    }

                                    ForEach(vm.penalties) { penalty in
                                        PenaltyRow(penalty: penalty)
                                    }
                                }
                                .padding(20)
                                .background(Theme.amber.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .strokeBorder(Theme.amber.opacity(0.2), lineWidth: 1)
                                )
                            }
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    // MARK: - Buttons
                    if revealStage >= 3 {
                        VStack(spacing: 12) {
                            PrimaryButton("Play Again", icon: "arrow.counterclockwise", gradient: Theme.emeraldGradient) {
                                vm.playAgain()
                            }

                            SecondaryButton("Back to Home", icon: "house.fill") {
                                vm.resetGame()
                            }
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.top, 8)
                    } else {
                        PrimaryButton(nextButtonTitle, icon: "arrow.right") {
                            advanceReveal()
                        }
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
            .scrollIndicators(.hidden)
        }
        .onAppear {
            revealStage = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                advanceReveal()
            }
        }
    }

    private var nextButtonTitle: String {
        switch revealStage {
        case 0: return "Show Votes"
        case 1: return "Reveal Impostor"
        case 2: return "Show Scores"
        default: return "Continue"
        }
    }

    private func advanceReveal() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            revealStage += 1
        }
    }
}

// MARK: - Vote Tally Row

private struct VoteTallyRow: View {
    let player: Player
    let maxVotes: Int

    var body: some View {
        HStack(spacing: 12) {
            Text(player.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.cream)
                .frame(width: 80, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Theme.cardBackgroundLight)
                        .frame(height: 28)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(player.isImpostor ? Theme.dangerGradient : Theme.emeraldGradient)
                        .frame(
                            width: maxVotes > 0 ? geo.size.width * CGFloat(player.votesReceived) / CGFloat(maxVotes) : 0,
                            height: 28
                        )
                }
            }
            .frame(height: 28)

            Text("\(player.votesReceived)")
                .font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundStyle(Theme.cream)
                .frame(width: 24)
        }
    }
}

// MARK: - Score Row

private struct ScoreRow: View {
    let player: Player

    var body: some View {
        HStack(spacing: 12) {
            if player.isImpostor {
                Image(systemName: "theatermasks.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.danger)
                    .frame(width: 20)
            } else {
                Text("")
                    .frame(width: 20)
            }

            Text(player.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.cream)

            Spacer()

            Text("\(player.score) pts")
                .font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundStyle(Theme.gold)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Penalty Row

private struct PenaltyRow: View {
    let penalty: DrinkingPenalty

    var body: some View {
        HStack(spacing: 12) {
            Text(penalty.playerName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.cream)

            Spacer()

            Text(penalty.reason)
                .font(.caption)
                .foregroundStyle(Theme.creamSecondary)
                .lineLimit(1)

            Text("\(penalty.sips) sip\(penalty.sips == 1 ? "" : "s")")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Theme.amber)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Theme.amber.opacity(0.15), in: Capsule())
        }
    }
}

// MARK: - Confetti Piece

private struct ConfettiPiece: View {
    let index: Int
    @State private var animate = false

    private let colors: [Color] = [.green, .orange, .white, .yellow, .mint]

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(colors[index % colors.count])
            .frame(width: .random(in: 6...10), height: .random(in: 10...18))
            .rotationEffect(.degrees(animate ? .random(in: 0...360) : 0))
            .offset(
                x: animate ? .random(in: -180...180) : 0,
                y: animate ? .random(in: 200...600) : -.random(in: 100...300)
            )
            .opacity(animate ? 0 : 1)
            .onAppear {
                withAnimation(
                    .easeOut(duration: .random(in: 1.5...3.0))
                    .delay(Double(index) * 0.05)
                ) {
                    animate = true
                }
            }
    }
}
