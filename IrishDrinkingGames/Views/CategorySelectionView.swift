import SwiftUI

struct CategorySelectionView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var appeared = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 0) {
                // Header
                HStack {
                    BackButton { vm.goBack() }
                    Spacer()
                    Text("\(vm.players.count) players")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.creamSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Theme.cardBackgroundLight, in: Capsule())
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ScrollView {
                    VStack(spacing: 24) {
                        PhaseHeader(
                            icon: "square.grid.2x2.fill",
                            title: "Pick a Category",
                            subtitle: "Choose the topic for this round"
                        )
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)

                        // Category Grid
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(Array(vm.categories.enumerated()), id: \.element.id) { index, category in
                                CategoryCard(
                                    category: category,
                                    isSelected: vm.selectedCategory?.id == category.id
                                ) {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        vm.selectCategory(category)
                                    }
                                }
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 30)
                                .animation(
                                    .spring(response: 0.6, dampingFraction: 0.8)
                                    .delay(Double(index) * 0.06),
                                    value: appeared
                                )
                            }
                        }

                        // Random Button
                        SecondaryButton("Random Category", icon: "dice.fill") {
                            let random = vm.categories.randomElement()
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                if let random { vm.selectCategory(random) }
                            }
                        }
                        .opacity(appeared ? 1 : 0)

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .scrollIndicators(.hidden)

                // Bottom Button
                VStack {
                    PrimaryButton("Assign Words", icon: "eye.slash.fill") {
                        vm.startWordAssignment()
                    }
                    .opacity(vm.selectedCategory != nil ? 1 : 0.35)
                    .disabled(vm.selectedCategory == nil)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }
}

// MARK: - Category Card

private struct CategoryCard: View {
    let category: Category
    let isSelected: Bool
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Theme.gold.opacity(0.2) : Theme.cardBackgroundLight)
                        .frame(width: 52, height: 52)

                    Image(systemName: category.icon)
                        .font(.title2)
                        .foregroundStyle(isSelected ? Theme.gold : Theme.emerald)
                }

                Text(category.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(isSelected ? Theme.gold : Theme.cream)

                Text("\(category.words.count) words")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.creamSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(isSelected ? Theme.gold.opacity(0.1) : Theme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(
                        isSelected ? Theme.gold.opacity(0.5) : Color.white.opacity(0.06),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .scaleEffect(isSelected ? 1.03 : 1.0)
        }
        .buttonStyle(.plain)
    }
}
