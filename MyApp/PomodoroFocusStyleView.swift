import SwiftUI

// Colors come from DesignSystem, so every screen uses the same ones.
private enum FocusScreenColors {
    static let background   = Color.appBackground
    static let periwinkle   = Color.appAccent
    static let ink          = Color.appInk
    static let plum         = Color("DarkPlum")
    static let lavenderGrey = Color.appGray
}

// The two ways to focus
enum FocusStyle: String, CaseIterable, Identifiable {
    case pomodoro
    case flexible

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pomodoro: return "Pomodoro"
        case .flexible: return "Flexible Pomodoro"
        }
    }

    var detail: String {
        switch self {
        case .pomodoro: return "Set rounds of focus with short breaks in between."
        case .flexible: return "Focus as long as it flows, then stop and earn a break."
        }
    }

    // If an icon doesn't show, change it to "hourglass"
    var symbol: String {
        switch self {
        case .pomodoro: return "hourglass"
        case .flexible: return "hourglass.badge.plus"
        }
    }
}

// MARK: - Screen 3
struct FocusStyleView: View {

    @State private var taskName = ""
    @State private var selected: FocusStyle = .pomodoro

    /// The name typed on the New task screen, so the user doesn't type it again.
    var initialTaskName = ""

    /// Set to false if your ContentView already has a tab bar
    var showsTabBar = true

    /// Called when the user taps Next
    var onNext: (String, FocusStyle) -> Void = { _, _ in }

    var body: some View {
        ZStack(alignment: .bottom) {
            FocusScreenColors.background
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                header
                taskField
                cards
                Spacer(minLength: 16)
                nextButton
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, showsTabBar ? 96 : 24)

          /*  if showsTabBar {
                FloatingTabBar()
                    .padding(.bottom, 8)
            }*/
        }
        .onAppear {
            if taskName.isEmpty { taskName = initialTaskName }
        }
    }

    // Title + subtitle
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("How do you want to focus?")
                .font(.title2.bold())
                .foregroundStyle(FocusScreenColors.ink)
                .accessibilityAddTraits(.isHeader)

            /*Text("Pick the style that suits you today.")
                .font(.subheadline)
                .foregroundStyle(FocusScreenColors.lavenderGrey)*/
        }
        .padding(.bottom, 24)
    }

    // Task name field
    private var taskField: some View {
        TextField("Math revision", text: $taskName)
            .font(.body)
            .submitLabel(.done)
            .accessibilityLabel("Task")
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )
            .padding(.bottom, 24)
    }

    // The two cards
    private var cards: some View {
        VStack(spacing: 20) {
            ForEach(FocusStyle.allCases) { style in
                FocusStyleCard(style: style, isSelected: selected == style) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selected = style
                    }
                }
            }
        }
    }

    // Next button
    private var nextButton: some View {
        PrimaryButton(title: "Next") {
            onNext(taskName, selected)
        }
    }
}

// MARK: - One card
struct FocusStyleCard: View {

    let style: FocusStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 16) {
                iconTile

                VStack(alignment: .leading, spacing: 4) {
                    Text(style.title)
                        .font(.title3.bold())
                        .foregroundStyle(FocusScreenColors.ink)

                    Text(style.detail)
                        .font(.subheadline)
                        .foregroundStyle(FocusScreenColors.lavenderGrey)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(
                        isSelected ? FocusScreenColors.periwinkle
                                   : FocusScreenColors.lavenderGrey.opacity(0.7),
                        lineWidth: isSelected ? 3 : 1
                    )
            )
            .overlay(alignment: .topTrailing) {
                selectionMark
                    .padding(14)
            }
        }
        .buttonStyle(.plain)
        // VoiceOver reads the card as one choice and says which one is picked.
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    // Dark square with the hourglass
    private var iconTile: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(FocusScreenColors.ink)
            .frame(width: 66, height: 92)
            .overlay(
                Image(systemName: style.symbol)
                    .font(.title.weight(.semibold))
                    .foregroundStyle(FocusScreenColors.periwinkle)
            )
            .accessibilityHidden(true)
    }

    // Check circle (top right)
    @ViewBuilder
    private var selectionMark: some View {
        if isSelected {
            Circle()
                .fill(FocusScreenColors.periwinkle)
                .frame(width: 30, height: 30)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(FocusScreenColors.ink)
                )
        } else {
            Circle()
                .stroke(FocusScreenColors.lavenderGrey.opacity(0.7), lineWidth: 2)
                .frame(width: 28, height: 28)
        }
    }
}

// MARK: - Floating tab bar (Home / Tasks / Badges)
/*struct FloatingTabBar: View {

    var selectedIndex = 0

    private let items: [(title: String, symbol: String)] = [
        ("Home", "house.fill"),
        ("Tasks", "list.clipboard"),
        ("Badges", "trophy")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { i in
                VStack(spacing: 4) {
                    Image(systemName: items[i].symbol)
                        .font(.system(size: 22))
                    Text(items[i].title)
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(i == selectedIndex ? FocusScreenColors.plum
                                                    : FocusScreenColors.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Capsule()
                        .fill(i == selectedIndex ? Color.gray.opacity(0.18) : Color.clear)
                )
            }
        }
        .padding(6)
        .frame(width: 350)
        .background(Capsule().fill(Color.white))
        .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
    }
}*/

#Preview {
    NavigationStack {
        FocusStyleView()
    }
}
