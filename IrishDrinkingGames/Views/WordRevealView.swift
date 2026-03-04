import SwiftUI

struct WordRevealView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var isRevealed = false
    @State private var appeared = false
    @State private var cardFlipped = false

    private var player: Player? { vm.currentPlayer }
    private var isLastPlayer: Bool { vm.currentPlayerIndex >= vm.players.count - 1 }

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 0) {
                // Header
                HStack {
                    BackButton { vm.goBack() }
                    Spacer()
                    ProgressIndicator(
                        current: vm.currentPlayerIndex + 1,
                        total: vm.players.count
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Spacer()

                if let player {
                    VStack(spacing: 28) {
                        // Player Name
                        VStack(spacing: 8) {
                            Text("Pass to")
                                .font(.subheadline)
                                .foregroundStyle(Theme.creamSecondary)
                            Text(player.name)
                                .font(.system(size: 32, weight: .black, design: .rounded))
                                .foregroundStyle(Theme.cream)
                        }
                        .opacity(appeared ? 1 : 0)

                        // Card
                        ZStack {
                            // Hidden State
                            VStack(spacing: 16) {
                                Image(systemName: "eye.slash.fill")
                                    .font(.system(size: 44))
                                    .foregroundStyle(Theme.gold)

                                Text("Tap to Reveal")
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(Theme.cream)

                                Text("Make sure only you can see!")
                                    .font(.caption)
                                    .foregroundStyle(Theme.creamSecondary)
                            }
                            .opacity(isRevealed ? 0 : 1)
                            .scaleEffect(isRevealed ? 0.8 : 1)
                            .rotation3DEffect(.degrees(isRevealed ? 90 : 0), axis: (x: 0, y: 1, z: 0))

                            // Revealed State
                            VStack(spacing: 16) {
                                if player.isImpostor {
                                    // Impostor Card
                                    Image(systemName: "theatermasks.fill")
                                        .font(.system(size: 50))
                                        .foregroundStyle(Theme.danger)
                                        .symbolEffect(.bounce, value: isRevealed)

                                    Text("IMPOSTOR")
                                        .font(.system(size: 28, weight: .black, design: .rounded))
                                        .foregroundStyle(Theme.danger)

                                    Text("You don't know the word!\nBluff your way through.")
                                        .font(.subheadline)
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(Theme.creamSecondary)
                                } else {
                                    // Normal Player Card
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 44))
                                        .foregroundStyle(Theme.emerald)
                                        .symbolEffect(.bounce, value: isRevealed)

                                    Text("Your word is")
                                        .font(.subheadline)
                                        .foregroundStyle(Theme.creamSecondary)

                                    Text(player.assignedWord)
                                        .font(.system(size: 34, weight: .black, design: .rounded))
                                        .foregroundStyle(Theme.gold)

                                    Text("Category: \(vm.selectedCategory?.name ?? "")")
                                        .font(.caption)
                                        .foregroundStyle(Theme.creamSecondary)
                                }
                            }
                            .opacity(isRevealed ? 1 : 0)
                            .scaleEffect(isRevealed ? 1 : 0.8)
                            .rotation3DEffect(.degrees(isRevealed ? 0 : -90), axis: (x: 0, y: 1, z: 0))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 260)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Theme.cardBackground)
                                .shadow(color: (player.isImpostor && isRevealed) ? Theme.danger.opacity(0.3) : Theme.gold.opacity(0.1), radius: 20)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(
                                    (player.isImpostor && isRevealed) ? Theme.danger.opacity(0.4) : Theme.gold.opacity(0.15),
                                    lineWidth: 1.5
                                )
                        )
                        .onTapGesture {
                            if !isRevealed {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                    isRevealed = true
                                }
                            }
                        }
                        .opacity(appeared ? 1 : 0)
                        .scaleEffect(appeared ? 1 : 0.9)
                    }
                    .padding(.horizontal, 20)
                }

                Spacer()

                // Bottom Button
                VStack(spacing: 12) {
                    if isRevealed {
                        if isLastPlayer {
                            PrimaryButton("Start Clue Round", icon: "text.bubble.fill", gradient: Theme.emeraldGradient) {
                                advanceToNext()
                            }
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        } else {
                            PrimaryButton("Got It \u{2014} Next Player", icon: "arrow.right") {
                                advanceToNext()
                            }
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }

                        Text("Hide the screen before passing!")
                            .font(.caption)
                            .foregroundStyle(Theme.creamSecondary)
                    }
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isRevealed)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            isRevealed = false
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }

    private func advanceToNext() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isRevealed = false
            appeared = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if vm.currentPlayerIndex < vm.players.count - 1 {
                vm.currentPlayerIndex += 1
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    appeared = true
                }
            } else {
                vm.startCluePhase()
            }
        }
    }
}

// MARK: - Progress Indicator

struct ProgressIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            Text("\(current)/\(total)")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.gold)

            // Dots
            HStack(spacing: 4) {
                ForEach(0..<total, id: \.self) { i in
                    Circle()
                        .fill(i < current ? Theme.gold : Theme.cream.opacity(0.15))
                        .frame(width: 6, height: 6)
                        .scaleEffect(i == current - 1 ? 1.3 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: current)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.cardBackground, in: Capsule())
    }
}
