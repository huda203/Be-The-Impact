//
//  BadgesView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 13/07/1448 AH.
//
import SwiftUI
import SwiftData

struct BadgesView: View {

    // نقرأ البادجز والمهام من SwiftData
    @Query private var badges: [Badge]
    @Query private var tasks: [TaskItem]
    @Environment(\.modelContext) private var context

    let viewModel = BadgesViewModel()

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    // عدد المهام المنتهية
    var doneCount: Int {
        tasks.filter { $0.isDone }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            Text("Badges")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.appInk)

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.sorted(badges)) { badge in

                    LightCard {
                        VStack(spacing: 12) {
                            Image(systemName: badge.isUnlocked ? badge.iconName : "lock.fill")
                                .font(.title)
                                .foregroundStyle(badge.isUnlocked ? Color.appInk : Color.white)
                                .frame(width: 64, height: 64)
                                .background(badge.isUnlocked ? Color.appAccent : Color.appGray, in: Circle())

                            Text(LocalizedStringKey(badge.title))
                                .font(.footnote.weight(.semibold))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }

            // زر تجربة مؤقت (احذفيه قبل الـ PR)
            PrimaryButton(title: "Test: finish a Pomodoro task") {
                let task = TaskItem(title: "Test", technique: .pomodoro)
                task.isDone = true
                context.insert(task)
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
        // أول ما تنفتح الشاشة
        .onAppear {
            viewModel.addDefaultsIfNeeded(badges: badges, context: context)
            viewModel.update(badges: badges, tasks: tasks)
        }
        // كل ما يتغير عدد المهام المنتهية
        .onChange(of: doneCount) {
            viewModel.update(badges: badges, tasks: tasks)
        }
    }
}

#Preview {
    BadgesView()
        .modelContainer(previewContainer)
}
