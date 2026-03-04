import SwiftUI

struct VotingView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var appeared = false
    @State private var selectedVoteId: UUID? = nil
    @State private var showClues = true

    private var player: Player? { vm.currentPlayer }

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 0) {
                // Header
                HStack {
                    if vm.currentPlayerIndex == 0 {
                        BackButton { vm.goBack() }
                    }
                    Spacer()
                    ProgressIndicator(
                        current: vm.currentPlayerIndex + 1,
                        total: vm.players.count
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ScrollView {
                    VStack(spacing: 24) {
                        // Player Turn
                        if let player {
                            VStack(spacing: 4) {
                                Text("Pass to")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.creamSecondary)
                                Text(player.name)
                                    .font(.system(size: 28, weight: .black, design: .rounded))
                                    .foregroundStyle(Theme.cream)
                            }
                            .opacity(appeared ? 1 : 0)
                        }

                        PhaseHeader(
                            icon: "hand.raised.fill",
                            title: "Vote",
                            subtitle: "Who do you think is the Impostor?"
                        )
                        .opacity(appeared ? 1 : 0)

                        // All Clues
                        if showClues {
                            GameCard {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: "text.bubble.fill")
                                            .foregroundStyle(Theme.gold)
                                        Text("All Clues")
                                            .font(.headline)
                                            .foregroundStyle(Theme.cream)
                                        Spacer()
                                        Button {
                                            withAnimation { showClues.toggle() }
                                        } label: {
                                            Image(systemName: "chevron.up")
                                                .foregroundStyle(Theme.creamSecondary)
                                        }
                                        .buttonStyle(.plain)
                                    }

                                    Divider().overlay(Theme.cream.opacity(0.1))

                                    ForEach(vm.players) { p in
                                        HStack(spacing: 12) {
                                            Text(p.name)
                                                .font(.subheadline)
                                                .foregroundStyle(Theme.creamSecondary)
                                                .frame(width: 80, alignment: .leading)

                                            Text("\"\(p.clue)\"")
                                                .font(.subheadline.weight(.semibold).italic())
                                                .foregroundStyle(Theme.cream)

                                            Spacer()
                                        }
                                        .padding(.vertical, 2)
                                    }
                                }
                            }
                            .opacity(appeared ? 1 : 0)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        } else {
                            Button {
                                withAnimation { showClues = true }
                            } label: {
                                HStack {
                                    Image(systemName: "text.bubble.fill")
                                        .foregroundStyle(Theme.gold)
                                    Text("Show Clues")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(Theme.cream)
                                }
                                .padding(.vertical, 10)
                                .padding(.horizontal, 20)
                                .background(Theme.cardBackground, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        // Voting Options
                        VStack(spacing: 10) {
                            Text("CAST YOUR VOTE")
                                .font(.caption.weight(.bold))
                                .tracking(1.5)
                                .foregroundStyle(Theme.creamSecondary)

                            ForEach(Array(vm.players.enumerated()), id: \.element.id) { index, voteTarget in
                                if let player, voteTarget.id != player.id {
                                    VoteCard(
                                        player: voteTarget,
                                        index: index,
                                        isSelected: selectedVoteId == voteTarget.id
                                    ) {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedVoteId = voteTarget.id
                                        }
                                    }
                                    .opacity(appeared ? 1 : 0)
                                    .offset(y: appeared ? 0 : 20)
                                    .animation(
                                        .spring(response: 0.5, dampingFraction: 0.8)
                                        .delay(Double(index) * 0.05),
                                        value: appeared
                                    )
                                }
                            }
                        }

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
                .scrollIndicators(.hidden)

                // Submit Vote
                VStack {
                    PrimaryButton("Lock In Vote", icon: "checkmark.seal.fill", gradient: Theme.dangerGradient) {
                        submitVote()
                    }
                    .opacity(selectedVoteId != nil ? 1 : 0.35)
                    .disabled(selectedVoteId == nil)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }
            }
        }
        .onAppear {
            selectedVoteId = nil
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
        .onChange(of: vm.currentPlayerIndex) { _ in
            selectedVoteId = nil
            appeared = false
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15)) {
                appeared = true
            }
        }
    }

    private func submitVote() {
        guard let voteId = selectedVoteId else { return }

        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            appeared = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            vm.submitVote(votedForId: voteId)
        }
    }
}

// MARK: - Vote Card

private struct VoteCard: View {
    let player: Player
    let index: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(avatarColor.opacity(isSelected ? 0.3 : 0.15))
                        .frame(width: 44, height: 44)
                    Text(player.name.prefix(1).uppercased())
                        .font(.headline.weight(.bold))
                        .foregroundStyle(avatarColor)
                }

                Text(player.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.cream)

                Spacer()

                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? Theme.danger : Theme.cream.opacity(0.2), lineWidth: 2)
                        .frame(width: 26, height: 26)

                    if isSelected {
                        Circle()
                            .fill(Theme.danger)
                            .frame(width: 16, height: 16)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(isSelected ? Theme.danger.opacity(0.08) : Theme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        isSelected ? Theme.danger.opacity(0.4) : Color.white.opacity(0.06),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }

    private var avatarColor: Color {
        let colors: [Color] = [Theme.emerald, Theme.gold, Theme.amber, .purple, .cyan, .pink, .orange, .mint, .indigo, .teal]
        return colors[index % colors.count]
    }
}
