//
//  DistractionSheet.swift
//  Pomodoro feature
//
//  "What's pulling you away?" Opens from "I got distracted" during focus.
//  The user types the distraction or picks a quick chip, then "Save for later".
//  "Already saved" lists what they parked earlier in this session.
//  The timer keeps running behind it; the notes come back on the completion screen.
//

import SwiftUI

struct DistractionSheet: View {
    /// Notes saved earlier in this session, oldest first. Empty hides "Already saved".
    let alreadySaved: [String]
    /// Called with the note when the user taps "Save for later".
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    /// True while the keyboard is up for the text field. Set by tapping anywhere in the box.
    @FocusState private var isTyping: Bool
    
    /// Quick picks: tapping one fills in the note.
    private static let quickPicks = [String(localized: "Phone"), String(localized: "Snack"), String(localized: "Message"), String(localized: "Idea")]

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Close")
                        .padding(.trailing, -12)   // line the icon up with the edge of the text box
                    }

                    Text("What's pulling you away?")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .accessibilityAddTraits(.isHeader)
                    Text("Park it here and get back to focus.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.top, 4)

                    // "Text Sara back" is only an example, shown in gray.
                    VStack(alignment: .leading, spacing: 0) {
                        TextField("Text Sara back", text: $text)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color.appInk)
                            .focused($isTyping)
                            .submitLabel(.done)
                            .onSubmit(save)
                            .accessibilityLabel("Distraction")
                        Spacer(minLength: 12)
                        //Text("Type it or pick one below")
                            .font(.caption)
                            .foregroundStyle(Color.appGray)
                            .accessibilityHidden(true)
                    }
                    .padding(16)
                    .frame(minHeight: 96, alignment: .topLeading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    // The whole box opens the keyboard, not just the first line:
                    // in testing, people tapped the empty part of the box.
                    .contentShape(RoundedRectangle(cornerRadius: 14))
                    .onTapGesture { isTyping = true }
                    .padding(.top, 24)

                    // Side by side like the design; scrolls sideways if the text is very large.
                    ViewThatFits(in: .horizontal) {
                        chips
                        ScrollView(.horizontal, showsIndicators: false) { chips }
                    }
                    .padding(.top, 16)

                    if !alreadySaved.isEmpty {
                        Text("ALREADY SAVED")
                            .font(.caption.weight(.semibold))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.6))
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, 32)

                        VStack(spacing: 8) {
                            ForEach(Array(alreadySaved.enumerated()), id: \.offset) { _, note in
                                HStack(spacing: 12) {
                                    Image(systemName: "bookmark")
                                        .foregroundStyle(Color.appAccent)
                                        .accessibilityHidden(true)
                                    Text(note)
                                        .foregroundStyle(.white)
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(.white.opacity(0.5),
                                                      style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                )
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)

            PrimaryButton(title: String(localized: "Save for later"), action: save)                .disabled(!canSave)
                .opacity(canSave ? 1 : 0.4)
                .padding(.top, 16)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .presentationBackground(Color.appInk)
    }

    private var chips: some View {
        HStack(spacing: 8) {
            ForEach(Self.quickPicks, id: \.self) { pick in
                let isPicked = text == pick
                Button { text = pick } label: {
                    Text(pick)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(isPicked ? Color.appAccent : .clear, in: Capsule())
                        .overlay(Capsule().strokeBorder(isPicked ? .clear : .white.opacity(0.8), lineWidth: 1.5))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isPicked ? .isSelected : [])
                .accessibilityHint("Uses \(pick) as the distraction")
            }
        }
    }

    private func save() {
        guard canSave else { return }
        onSave(text)
        dismiss()
    }
}

#Preview("With a saved note") {
    Color.appBackground
        .sheet(isPresented: .constant(true)) {
            DistractionSheet(alreadySaved: ["Check my phone"]) { _ in }
        }
}

#Preview("First note") {
    Color.appBackground
        .sheet(isPresented: .constant(true)) {
            DistractionSheet(alreadySaved: []) { _ in }
        }
}
