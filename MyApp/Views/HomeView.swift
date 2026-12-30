import SwiftUI

// مهمة تجريبية، بس عشان نشوف الشكل.
// بعدين نبدلها بالمهام الحقيقية من TaskStore.
struct SampleTask: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let progressText: String
    let progress: Double
}

struct HomeView: View {
    @State private var tasks: [SampleTask] = [
        SampleTask(title: "Clean my room", icon: "hourglass",
                   progressText: "Session 2 of 4", progress: 0.5),
        SampleTask(title: "Draw a sun", icon: "list.clipboard",
                   progressText: "Step 1 of 5", progress: 0.2)
    ]

    var body: some View {
        if tasks.isEmpty {
            // أول مرة: ما فيه مهام، تطلع صفحتك
            NewTaskView { title, technique in
                print("Start \(title)")
            }
        } else {
            // فيه مهام ما خلصت
            ZStack(alignment: .bottomTrailing) {
                List {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Let's finish this")
                            .font(.title2.bold())
                        Text("Pick up where you left off.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 8)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    ForEach(tasks) { task in
                        Button {
                            print("Open \(task.title)")
                        } label: {
                            TaskRowCard(title: task.title,
                                        icon: task.icon,
                                        progressText: task.progressText,
                                        progress: task.progress)
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 22,
                                                  bottom: 6, trailing: 22))
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                withAnimation {
                                    tasks.removeAll { $0.id == task.id }
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .contentMargins(.bottom, 100, for: .scrollContent)

                AddTaskButton {
                    print("Plus tapped")
                }
                .padding(22)
            }
            .background(Color.appBackground.ignoresSafeArea())
        }
    }
}
#Preview {
    HomeView()
}
