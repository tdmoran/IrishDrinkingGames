import SwiftUI

struct PlayerSetupView: View {
    @EnvironmentObject var vm: GameViewModel
    @FocusState private var nameFieldFocused: Bool
    @State private var appeared = false
    @State private var shakeInvalid = false

    private var canContinue: Bool { vm.players.count >= 3 }

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 0) {
                // Header
                HStack {
                    BackButton { vm.goBack() }
                    Spacer()
                    Text("Round \(vm.roundNumber)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.gold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Theme.gold.opacity(0.15), in: Capsule())
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ScrollView {
                    VStack(spacing: 24) {
                        PhaseHeader(
                            icon: "person.3.fill",
                            title: "Players",
                            subtitle: "Add 3\u{2013}10 players to get started"
                        )
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                        // Add Player Input
                        GameCard {
                            HStack(spacing: 12) {
                                Image(systemName: "person.badge.plus")
                                    .foregroundStyle(Theme.gold)
                                    .font(.title3)

                                TextField("Player name", text: $vm.newPlayerName)
                                    .font(.body)
                                    .foregroundStyle(Theme.cream)
                                    .tint(Theme.gold)
                                    .focused($nameFieldFocused)
                                    .submitLabel(.done)
                                    .onSubmit { vm.addPlayer() }

                                Button {
                                    if vm.newPlayerName.trimmingCharacters(in: .whitespaces).isEmpty {
                                        withAnimation(.spring(response: 0.2, dampingFraction: 0.3)) {
                                            shakeInvalid = true
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                            shakeInvalid = false
                                        }
                                    } else {
                                        vm.addPlayer()
                                        nameFieldFocused = true
                                    }
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundStyle(Theme.emerald)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .offset(x: shakeInvalid ? -8 : 0)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                        // Player Count
                        HStack {
                            Text("\(vm.players.count) player\(vm.players.count == 1 ? "" : "s")")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Theme.creamSecondary)
                            Spacer()
                            if !canContinue {
                                Text("Need \(3 - vm.players.count) more")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.amber)
                            } else {
                                Text("Ready!")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.emerald)
                            }
                        }
                        .padding(.horizontal, 4)
                        .opacity(appeared ? 1 : 0)

                        // Player List
                        LazyVStack(spacing: 10) {
                            ForEach(Array(vm.players.enumerated()), id: \.element.id) { index, player in
                                PlayerRow(player: player, index: index) {
                                    vm.removePlayer(at: index)
                                }
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.8).combined(with: .opacity),
                                    removal: .scale(scale: 0.6).combined(with: .opacity).combined(with: .move(edge: .trailing))
                                ))
                            }
                        }
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                        // Quick Add Buttons
                        if vm.players.isEmpty {
                            VStack(spacing: 12) {
                                Text("QUICK START")
                                    .font(.caption.weight(.bold))
                                    .tracking(1.5)
                                    .foregroundStyle(Theme.creamSecondary)

                                HStack(spacing: 12) {
                                    ForEach([3, 4, 6], id: \.self) { count in
                                        Button {
                                            for i in 1...count {
                                                vm.newPlayerName = "Player \(i)"
                                                vm.addPlayer()
                                            }
                                        } label: {
                                            Text("\(count) Players")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(Theme.cream)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 10)
                                                .background(Theme.cardBackgroundLight, in: Capsule())
                                                .overlay(
                                                    Capsule().strokeBorder(Theme.cream.opacity(0.1), lineWidth: 1)
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            .opacity(appeared ? 1 : 0)
                        }

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)

                // Bottom Button
                VStack {
                    PrimaryButton("Choose Category", icon: "arrow.right", gradient: canContinue ? Theme.goldGradient : Theme.goldGradient) {
                        nameFieldFocused = false
                        vm.goTo(.categorySelection)
                    }
                    .opacity(canContinue ? 1 : 0.35)
                    .disabled(!canContinue)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }
                .background(
                    LinearGradient(
                        colors: [Theme.background, Theme.background.opacity(0)],
                        startPoint: .bottom, endPoint: .top
                    )
                    .frame(height: 80)
                    .allowsHitTesting(false),
                    alignment: .bottom
                )
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                nameFieldFocused = true
            }
        }
    }
}

// MARK: - Player Row

private struct PlayerRow: View {
    let player: Player
    let index: Int
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            // Avatar
            ZStack {
                Circle()
                    .fill(avatarColor.opacity(0.2))
                    .frame(width: 42, height: 42)
                Text(player.name.prefix(1).uppercased())
                    .font(.headline.weight(.bold))
                    .foregroundStyle(avatarColor)
            }

            Text(player.name)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.cream)

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.cream.opacity(0.3))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.white.opacity(0.05), lineWidth: 1)
        )
    }

    private var avatarColor: Color {
        let colors: [Color] = [Theme.emerald, Theme.gold, Theme.amber, .purple, .cyan, .pink, .orange, .mint, .indigo, .teal]
        return colors[index % colors.count]
    }
}
