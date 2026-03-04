import SwiftUI

enum Theme {
    // MARK: - Colors
    static let background = Color(red: 0.05, green: 0.10, blue: 0.06)
    static let cardBackground = Color(red: 0.10, green: 0.18, blue: 0.11)
    static let cardBackgroundLight = Color(red: 0.14, green: 0.24, blue: 0.15)
    static let gold = Color(red: 0.83, green: 0.66, blue: 0.26)
    static let emerald = Color(red: 0.18, green: 0.80, blue: 0.44)
    static let cream = Color(red: 0.96, green: 0.94, blue: 0.88)
    static let creamSecondary = Color(red: 0.96, green: 0.94, blue: 0.88).opacity(0.6)
    static let danger = Color(red: 0.91, green: 0.30, blue: 0.24)
    static let amber = Color(red: 0.95, green: 0.65, blue: 0.14)

    // MARK: - Gradients
    static let goldGradient = LinearGradient(
        colors: [gold, Color(red: 0.90, green: 0.75, blue: 0.35)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let emeraldGradient = LinearGradient(
        colors: [emerald, Color(red: 0.15, green: 0.65, blue: 0.38)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let dangerGradient = LinearGradient(
        colors: [danger, Color(red: 0.78, green: 0.22, blue: 0.18)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let backgroundGradient = LinearGradient(
        colors: [background, Color(red: 0.07, green: 0.14, blue: 0.08)],
        startPoint: .top, endPoint: .bottom
    )

    // MARK: - Card Style
    static func cardStyle(selected: Bool = false) -> some ShapeStyle {
        selected ? AnyShapeStyle(gold.opacity(0.15)) : AnyShapeStyle(cardBackground)
    }
}

// MARK: - Reusable Components

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let gradient: LinearGradient
    let action: () -> Void

    init(_ title: String, icon: String? = nil, gradient: LinearGradient = Theme.goldGradient, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.gradient = gradient
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                }
                Text(title)
                    .font(.title3.weight(.bold))
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(gradient, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

struct SecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .foregroundStyle(Theme.cream)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.cardBackgroundLight, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Theme.cream.opacity(0.15), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct GameCard<Content: View>: View {
    let selected: Bool
    @ViewBuilder let content: () -> Content

    init(selected: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.selected = selected
        self.content = content
    }

    var body: some View {
        content()
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(selected ? Theme.gold.opacity(0.12) : Theme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(
                        selected ? Theme.gold.opacity(0.5) : Color.white.opacity(0.06),
                        lineWidth: selected ? 1.5 : 1
                    )
            )
    }
}

struct PhaseHeader: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundStyle(Theme.gold)
                .symbolEffect(.pulse, options: .repeating)

            Text(title)
                .font(.title.weight(.bold))
                .foregroundStyle(Theme.cream)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(Theme.creamSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 8)
    }
}

struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                Text("Back")
            }
            .font(.body.weight(.medium))
            .foregroundStyle(Theme.gold)
        }
        .buttonStyle(.plain)
    }
}

struct FloatingParticle: View {
    let delay: Double
    @State private var animate = false

    var body: some View {
        Circle()
            .fill(Theme.gold.opacity(0.08))
            .frame(width: .random(in: 4...12), height: .random(in: 4...12))
            .offset(
                x: animate ? .random(in: -100...100) : .random(in: -100...100),
                y: animate ? .random(in: -300...(-50)) : .random(in: 50...300)
            )
            .opacity(animate ? 0 : 0.6)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: .random(in: 4...8))
                    .repeatForever(autoreverses: false)
                    .delay(delay)
                ) {
                    animate = true
                }
            }
    }
}

struct AnimatedBackground: View {
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            ForEach(0..<12, id: \.self) { i in
                FloatingParticle(delay: Double(i) * 0.4)
            }
        }
    }
}
