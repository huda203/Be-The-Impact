import SwiftUI

// MARK: - Colors
// Same names as in your code, now pointing at your colour set
extension Color {
    static let taskBackground = Color("WhiteC")
    static let taskCard = Color("DarkPlum")
    static let taskLavender = Color("PurpleC")
}

// MARK: - Data
struct FocusTechnique: Identifiable {
    let id: Int
    let title: String
    let icon: String
    let tagIcon: String
    let tag: String
    let steps: [String]
    let footer: String

    static let all = [
        FocusTechnique(id: 0, title: "Break-down tasks", icon: "list.clipboard",
                  tagIcon: "clock", tag: "Works best with daily tasks",
                  steps: ["Split your task into small steps",
                          "Start with the easiest one",
                          "Check off each step as you finish it"],
                  footer: "Small steps make starting easier."),
        FocusTechnique(id: 1, title: "Pomodoro", icon: "hourglass",
                  tagIcon: "studentdesk", tag: "Works best with study tasks",
                  steps: ["Focus for 25 minutes",
                          "Take a 5-minute break",
                          "After 4 rounds, take a longer break"],
                  footer: "Short sprints make big tasks feel lighter.")
    ]
}

// MARK: - Tab bar
struct TaskTabView: View {
    var body: some View {
        TabView {
            NavigationStack { NewTaskView() }
                .tabItem { Label("Home", systemImage: "house") }
            Text("Tasks")
                .tabItem { Label("Tasks", systemImage: "list.clipboard") }
            Text("Badges")
                .tabItem { Label("Badges", systemImage: "trophy") }
        }
        .tint(Color("DeepPlum"))
    }
}

// MARK: - New task screen
struct NewTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var visibleID: Int? = 0
    @State private var selectedID: Int?
    @State private var taskName = ""

    /// Called when the user taps Next, with the task name and the chosen technique.
    var onNext: (String, Technique) -> Void = { _, _ in }

    private var isTaskEmpty: Bool {
        taskName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("What do you want to start?")
                    .font(.title2.bold())
                    .foregroundStyle(Color("BlackC"))
                    .padding(.top, selectedID == nil ? 110 : 60)

                // Sliding cards
                ScrollView(.horizontal) {
                    HStack(spacing: 16) {
                        ForEach(FocusTechnique.all) { technique in
                            TaskFlipCard(technique: technique,
                                     isSelected: selectedID == technique.id) {
                                withAnimation { selectedID = technique.id }
                            }
                            .id(technique.id)
                            // The card in view is bigger than its neighbour
                            .scrollTransition(.interactive, axis: .horizontal) { card, phase in
                                card.scaleEffect(1 - min(abs(phase.value), 1) * 0.15)
                            }
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, 48, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $visibleID)
                .scrollIndicators(.hidden)
                // Lets the flip animation draw outside the scroll area
                .scrollClipDisabled()

                if selectedID == 1 {
                    VStack(spacing: 16) {
                        TextField("Write your task", text: $taskName)
                            .padding()
                            .foregroundStyle(Color("BlackC"))
                            .background(Color("WhiteC"), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(Color("GreyC").opacity(0.4)))
                    }
                    .padding(.horizontal, 16)
                } else if selectedID == nil {
                    // Page dots
                    HStack(spacing: 8) {
                        ForEach(FocusTechnique.all) { technique in
                            Circle()
                                .fill(visibleID == technique.id ? Color("BlackC") : Color("GreyC").opacity(0.5))
                                .frame(width: 7, height: 7)
                        }
                    }
                }
            }
            .padding(.bottom)
        }
        // Next stays at the bottom, like on the focus screen
        .safeAreaInset(edge: .bottom) {
            if let selectedID {
                Button {
                    // Break-down needs no text; Pomodoro sends the task name
                    if selectedID == 0 {
                        onNext("", .breakdown)
                    } else {
                        onNext(taskName.trimmingCharacters(in: .whitespaces), .pomodoro)
                    }
                } label: {
                    Text("Next")
                        .font(.headline)
                        .foregroundStyle(Color("DarkPlum"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("PurpleC"),
                                    in: RoundedRectangle(cornerRadius: 12))
                }
                .disabled(selectedID == 1 && isTaskEmpty)
                .opacity(selectedID == 1 && isTaskEmpty ? 0.5 : 1)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .background(Color("WhiteC"))
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Back", systemImage: "chevron.backward") { dismiss() }
            }
        }
        // Swiping away from the chosen card clears the choice
        .onChange(of: visibleID) { _, newValue in
            if newValue != selectedID {
                withAnimation { selectedID = nil }
            }
        }
    }
}

// MARK: - Flip card
struct TaskFlipCard: View {
    let technique: FocusTechnique
    let isSelected: Bool
    let onSelect: () -> Void
    @State private var isFlipped = false

    var body: some View {
        ZStack {
            front
                .opacity(isFlipped ? 0 : 1)
                .allowsHitTesting(!isFlipped)
            back
                // Counter-rotate so the text isn't mirrored
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(isFlipped ? 1 : 0)
                .allowsHitTesting(isFlipped)
        }
        .padding(22)
        .frame(width: 280, height: 330)
        .background(Color("DarkPlum"), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18)
            .stroke(isSelected ? Color("PurpleC") : Color("GreyC").opacity(0.25),
                    lineWidth: isSelected ? 3 : 1))
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .onTapGesture(perform: onSelect)
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
    }

    private func flip() {
        withAnimation(.easeInOut(duration: 0.5)) { isFlipped.toggle() }
    }

    private var front: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .top) {
                Text(LocalizedStringKey(technique.title)).font(.title.bold())
                Spacer()
                Button(action: flip) {
                    Image(systemName: "info.circle").font(.title2)
                }
                .accessibilityLabel("How it works")
            }
            Spacer()
            Label(LocalizedStringKey(technique.tag), systemImage: technique.tagIcon)                .font(.footnote)
        }
        // Centered on the card, so the title length doesn't move it
        .overlay {
            Image(systemName: technique.icon)
                .font(.system(size: 100))
        }
        .foregroundStyle(Color.taskLavender)
    }

    private var back: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("How it works").font(.title2.bold())
                Spacer()
                Button(action: flip) {
                    Image(systemName: "xmark").font(.title3)
                }
                .accessibilityLabel("Close")
            }
            .foregroundStyle(Color("PurpleC"))

            ForEach(Array(technique.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.footnote.bold())
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Color("PurpleC"), in: Circle())
                    Text(LocalizedStringKey(step))
                        .font(.callout)
                        .foregroundStyle(.white)
                }
            }
            Spacer()
            Text(LocalizedStringKey(technique.footer))                .font(.caption)
                .foregroundStyle(Color("PurpleC"))
                .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    TaskTabView()
}
