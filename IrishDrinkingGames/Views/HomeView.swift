import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var titleScale: CGFloat = 0.8
    @State private var titleOpacity: Double = 0
    @State private var cardsAppeared = false
    @State private var shamrockRotation: Double = 0

    var body: some View {
        ZStack {
            AnimatedBackground()

            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 20)

                    // MARK: - Title
                    VStack(spacing: 12) {
                        Text("\u{2618}")
                            .font(.system(size: 56))
                            .rotationEffect(.degrees(shamrockRotation))
                            .onAppear {
                                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                                    shamrockRotation = 10
                                }
                            }

                        Text("Irish Drinking\nGames")
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Theme.gold, Theme.cream],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Pass & Play Party Games")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.creamSecondary)
                    }
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)
                    .onAppear {
                        withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                            titleScale = 1.0
                            titleOpacity = 1.0
                        }
                    }

                    // MARK: - Drinking Mode Toggle
                    GameCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 8) {
                                    Image(systemName: "mug.fill")
                                        .foregroundStyle(Theme.amber)
                                    Text("Drinking Mode")
                                        .font(.headline)
                                        .foregroundStyle(Theme.cream)
                                }
                                Text(vm.drinkingMode ? "Sip penalties are ON" : "Just for fun, no drinks")
                                    .font(.caption)
                                    .foregroundStyle(Theme.creamSecondary)
                            }
                            Spacer()
                            Toggle("", isOn: $vm.drinkingMode)
                                .tint(Theme.emerald)
                                .labelsHidden()
                        }
                    }
                    .offset(y: cardsAppeared ? 0 : 30)
                    .opacity(cardsAppeared ? 1 : 0)

                    // MARK: - Game Cards
                    VStack(spacing: 16) {
                        Text("GAMES")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(Theme.creamSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        // Irish Impostor Card
                        Button {
                            vm.goTo(.playerSetup)
                        } label: {
                            GameCard {
                                HStack(spacing: 16) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Theme.emerald.opacity(0.15))
                                            .frame(width: 56, height: 56)
                                        Image(systemName: "eye.slash.fill")
                                            .font(.title2)
                                            .foregroundStyle(Theme.emerald)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Irish Impostor")
                                            .font(.title3.weight(.bold))
                                            .foregroundStyle(Theme.cream)
                                        Text("Find the faker! One player doesn't know the secret word.")
                                            .font(.caption)
                                            .foregroundStyle(Theme.creamSecondary)
                                            .lineLimit(2)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(Theme.gold)
                                        .font(.body.weight(.semibold))
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        // Coming Soon Cards
                        ForEach(comingSoonGames, id: \.name) { game in
                            GameCard {
                                HStack(spacing: 16) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.white.opacity(0.05))
                                            .frame(width: 56, height: 56)
                                        Image(systemName: game.icon)
                                            .font(.title2)
                                            .foregroundStyle(Theme.creamSecondary)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 8) {
                                            Text(game.name)
                                                .font(.title3.weight(.bold))
                                                .foregroundStyle(Theme.cream.opacity(0.4))
                                            Text("SOON")
                                                .font(.system(size: 9, weight: .bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Theme.gold.opacity(0.2), in: Capsule())
                                                .foregroundStyle(Theme.gold)
                                        }
                                        Text(game.desc)
                                            .font(.caption)
                                            .foregroundStyle(Theme.creamSecondary.opacity(0.5))
                                            .lineLimit(1)
                                    }

                                    Spacer()
                                }
                            }
                            .opacity(0.6)
                        }
                    }
                    .offset(y: cardsAppeared ? 0 : 40)
                    .opacity(cardsAppeared ? 1 : 0)

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
            .scrollIndicators(.hidden)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3)) {
                cardsAppeared = true
            }
        }
    }

    private var comingSoonGames: [(name: String, icon: String, desc: String)] {
        [
            ("Ring of Fire", "circle.grid.3x3.fill", "Classic card-based drinking game"),
            ("Never Have I", "hand.raised.fill", "Confess your secrets or drink up"),
        ]
    }
}
