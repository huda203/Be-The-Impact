//
//  DesignSystem.swift
//  Shared colors, buttons, cards and tab bar.
//  Everyone uses these. Do not restyle them inside your own screen.
//

import SwiftUI
import SwiftData

// MARK: - Colors
// Temporary system colors. When the team picks the final colors,
// change them HERE only and every screen updates.

extension Color {
    static let appBackground = Color("WhiteC")
    static let appInk        = Color("DarkPlum")
    static let appAccent     = Color("PurpleC")
    static let appGray       = Color("GreyC")
}

// MARK: - Buttons

/// Blue main button: "Start", "Start focusing", "Save for later", "Next", "Done"
struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.appInk)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.appAccent,
                            in: RoundedRectangle(cornerRadius: 14, style: .circular))
        }
        .buttonStyle(.plain)
    }
}

/// Outlined button: "I got distracted"
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.appInk)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color(.systemBackground),
                            in: RoundedRectangle(cornerRadius: 14, style: .circular))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .circular)
                        .strokeBorder(Color.appInk, lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Cards

/// Black card: technique cards (Pomodoro, Break-down) and the current step
struct DarkCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.appBackground)
            .background(Color.appInk,
                        in: RoundedRectangle(cornerRadius: 24, style: .circular))
    }
}


/// White card: list rows, style options, saved distractions, badges
struct LightCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.appInk)
            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Tab bar
// Uses the system TabView, so it gets Liquid Glass automatically.
// Each tab shows a placeholder until its owner's screen is ready.

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                // Each tab has its own NavigationStack, so screens open inside the tab
                // and the tab bar stays underneath (Apple's HIG).
               
                NavigationStack {
                    HomeView()
                }
            }
            Tab("Tasks", systemImage: "list.clipboard") {
                NavigationStack {
                    MyTasksView()
                        .addTaskButton()
                }
            }
            Tab("Badges", systemImage: "trophy") {
                NavigationStack {
                    BadgesView()
                        .addTaskButton()
                }
            }
            
        }
        .tint(Color.appInk)
    }
}

// MARK: - Preview: see every component at once

#Preview("Components") {
    ScrollView {
        VStack(spacing: 16) {
            PrimaryButton(title: "Start focusing") { }
            SecondaryButton(title: "I got distracted") { }

            DarkCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pomodoro").font(.title3.bold())
                    Text("Works best with study").font(.footnote)
                }
            }

            LightCard {
                Label("Check my phone", systemImage: "bookmark")
            }
        }
        .padding()
    }
    .background(Color.appBackground)
}

#Preview("Tab bar") {
    MainTabView()
        .modelContainer(previewContainer)   // the Home tab's flow saves a task
}
