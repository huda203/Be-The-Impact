import SwiftUI

// Colors come from DesignSystem, so every screen uses the same ones.
private enum FocusScreenColors {
    static let background   = Color.appBackground
    static let periwinkle   = Color.appAccent
    static let ink          = Color.appInk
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

    @State private var selected: FocusStyle = .pomodoro

    /// The name typed on the New task screen. Shown read-only here.
    var initialTaskName = ""

    /// Kept for when the floating tab bar comes back; it's commented out for now,
    /// so the screen doesn't reserve space for it.
    var showsTabBar = false

    /// Called when the user taps Next
    var onNext: (String, FocusStyle) -> Void = { _, _ in }

    var body: some View {
        // Scrolls at large text sizes instead of cutting off the cards.
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                taskField
                cards
            }
            .padding(.horizontal)
            .padding(.top, 8)          // same top spacing as every screen in the flow
            .padding(.bottom)
        }
        // Inside a tab, 12 above the tab bar. That lines it up with the session's buttons, which sit
        // 60 above the screen bottom because the session covers the tab bar.
        .safeAreaInset(edge: .bottom) {
            nextButton
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .background(FocusScreenColors.background)
        }
        .background(FocusScreenColors.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    // Title
    private var header: some View {
        Text("How do you want to focus?")
            .font(.title2.bold())
            .foregroundStyle(FocusScreenColors.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.bottom, 24)
    }

    // The task's name from New task, shown read-only (the same row as on the setup screens).
    private var taskField: some View {
        TaskNameRow(title: initialTaskName)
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
        PrimaryButton(title: String(localized: "Next")) {            onNext(initialTaskName, selected)
        }
    }
}

// MARK: - One card
struct FocusStyleCard: View {

    let style: FocusStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        // Same corners, white and border as the other light cards (PomodoroRowCard, LightCard).
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        Button(action: action) {
            HStack(alignment: .center, spacing: 16) {
                iconTile

                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey(style.title))
                        .font(.title3.bold())
                        .foregroundStyle(FocusScreenColors.ink)

                    Text(LocalizedStringKey(style.detail))
                        .font(.subheadline)
                        .foregroundStyle(FocusScreenColors.lavenderGrey)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(Color(.systemBackground), in: shape)
            .overlay(
                shape.strokeBorder(
                    isSelected ? FocusScreenColors.periwinkle
                               : FocusScreenColors.lavenderGrey.opacity(0.2),
                    lineWidth: isSelected ? 2.5 : 1   // same selected outline as the duration cards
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

// The floating tab bar was removed: the app's real tab bar is MainTabView in DesignSystem.

#Preview {
    NavigationStack {
        FocusStyleView(initialTaskName: "Math revision")
    }
}
