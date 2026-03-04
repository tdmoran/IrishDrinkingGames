import SwiftUI

struct ClueInputView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var clueText = ""
    @State private var appeared = false
    @State private var shakeInvalid = false
    @FocusState private var isFieldFocused: Bool

    private var player: Player? { vm.currentPlayer }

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

                ScrollView {
                    VStack(spacing: 28) {
                        Spacer().frame(height: 16)

                        // Player turn indicator
                        if let player {
                            VStack(spacing: 8) {
                                Text("Pass to")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.creamSecondary)
                                Text(player.name)
                                    .font(.system(size: 30, weight: .black, design: .rounded))
                                    .foregroundStyle(Theme.cream)
                            }
                            .opacity(appeared ? 1 : 0)
                        }

                        PhaseHeader(
                            icon: "text.bubble.fill",
                            title: "Give a Clue",
                            subtitle: "Enter ONE word that relates to the secret word.\nDon't make it too obvious!"
                        )
                        .opacity(appeared ? 1 : 0)

                        // Clue Input Card
                        GameCard {
                            VStack(spacing: 16) {
                                HStack {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundStyle(Theme.amber)
                                    Text("Your one-word clue")
                                        .font(.subheadline)
                                        .foregroundStyle(Theme.creamSecondary)
                                    Spacer()
                                }

                                TextField("Type a clue...", text: $clueText)
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundStyle(Theme.cream)
                                    .tint(Theme.gold)
                                    .multilineTextAlignment(.center)
                                    .focused($isFieldFocused)
                                    .submitLabel(.done)
                                    .onSubmit { submitClue() }
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Theme.background.opacity(0.6))
                                    )

                                // Rules
                                VStack(spacing: 6) {
                                    ruleRow(icon: "1.circle.fill", text: "One word only")
                                    ruleRow(icon: "xmark.circle.fill", text: "Can't be the secret word itself")
                                    ruleRow(icon: "eye.fill", text: "Everyone will see all clues")
                                }
                            }
                        }
                        .offset(x: shakeInvalid ? -10 : 0)
                        .opacity(appeared ? 1 : 0)
                        .scaleEffect(appeared ? 1 : 0.95)

                        // Previous clues (hidden)
                        if vm.currentPlayerIndex > 0 {
                            GameCard {
                                VStack(spacing: 8) {
                                    HStack {
                                        Image(systemName: "lock.fill")
                                            .foregroundStyle(Theme.creamSecondary)
                                        Text("\(vm.currentPlayerIndex) clue\(vm.currentPlayerIndex == 1 ? "" : "s") submitted")
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(Theme.creamSecondary)
                                        Spacer()
                                    }
                                    Text("Clues are hidden until voting")
                                        .font(.caption)
                                        .foregroundStyle(Theme.creamSecondary.opacity(0.6))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .opacity(appeared ? 1 : 0)
                        }

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)

                // Submit Button
                VStack {
                    PrimaryButton("Submit Clue", icon: "paperplane.fill", gradient: Theme.emeraldGradient) {
                        submitClue()
                    }
                    .opacity(clueText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.35 : 1)
                    .disabled(clueText.trimmingCharacters(in: .whitespaces).isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }
            }
        }
        .onAppear {
            clueText = ""
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isFieldFocused = true
            }
        }
        .onChange(of: vm.currentPlayerIndex) { _ in
            clueText = ""
            appeared = false
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                isFieldFocused = true
            }
        }
    }

    private func submitClue() {
        let trimmed = clueText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.3)) {
                shakeInvalid = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                shakeInvalid = false
            }
            return
        }

        isFieldFocused = false
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            appeared = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            vm.submitClue(trimmed)
        }
    }

    private func ruleRow(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Theme.creamSecondary)
            Text(text)
                .font(.caption)
                .foregroundStyle(Theme.creamSecondary)
            Spacer()
        }
    }
}
