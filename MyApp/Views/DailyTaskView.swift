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
        VStack(alignment: .leading, spacing: 16) {
            Text(viewModel.task.title)
                .font(.body)
                .foregroundStyle(Color.appInk.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
            
            ForEach(viewModel.doneSteps) { step in dashedRow(step.title)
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
            
            Spacer()
            
            PrimaryButton(title: "Next") {
                withAnimation {
                    viewModel.goToNextStep()
                }
            }
        }
        .padding()
        .background(Color.appBackground)
        .overlay {
            if viewModel.isAllDone {
                AllDoneView(viewModel: viewModel)
                    .transition(.opacity)
            }
        }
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
