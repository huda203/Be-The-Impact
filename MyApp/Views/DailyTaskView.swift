//
//  DailyTaskView.swift
//  MyApp
//
//  Created by Huda Abdelkader on 12/07/1448 AH.
//

import SwiftUI
import SwiftData

struct DailyTaskView: View {
    
    @State var viewModel: TaskBreakdownViewModel
    
        var body: some View {
        // The steps scroll, so a long list never pushes Next off screen.
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(viewModel.task.title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.appInk)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(viewModel.doneSteps) { step in
                    Button {
                        withAnimation { viewModel.goBack(to: step) }
                    } label: {
                        dashedRow(step.title)
                    }
                    .buttonStyle(.plain)
                }

                if let step = viewModel.currentStep {
                    DarkCard {
                        VStack(alignment: .leading, spacing: 8) {
                            if viewModel.doneSteps.isEmpty {
                                Text("Start with this")
                                    .font(.caption.bold())
                                    .foregroundStyle(Color.appInk)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.appAccent, in: Capsule())
                            }

                            Text(step.title)
                                .font(.title3.bold())
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity, minHeight: 60)
                        }
                    }
                }

                ForEach(viewModel.upcomingSteps) { step in
                    dashedRow(step.title)
                }
            }
            .padding()
        }
        // Next stays pinned at the bottom, 12 above the tab bar, like the other screens.
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: String(localized: "Next")) {
                withAnimation {
                    viewModel.goToNextStep()
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .background(Color.appBackground)
        }
        .background(Color.appBackground)
        .overlay {
            if viewModel.isAllDone {
                AllDoneView(viewModel: viewModel)
                    .transition(.opacity)
            }
        }
            
        .navigationBarBackButtonHidden(viewModel.isAllDone)
            
    }
    
    
    func dashedRow(_ title: String) -> some View {
        Text(title)
            .font(.body)
            .foregroundStyle(Color.appInk.opacity(0.6))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.appGray, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
            )
    }
}

#Preview {
    DailyTaskView(viewModel : TaskBreakdownViewModel(task: TaskItem.sampleBreakdown))
        .modelContainer(previewContainer)
}
