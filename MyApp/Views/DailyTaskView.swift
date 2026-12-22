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
            .font(.title2.bold())
            ForEach(viewModel.doneSteps) { step in dashedRow(step.title)
            }
  //          ForEach(viewModel.upcomingSteps) { step in
         //       dashedRow(step.title)
          //  }
            
            if let step = viewModel.currentStep {
                Text(step.title)
                    .font(.title3.bold())
                    .foregroundStyle(Color.appBackground)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.appInk)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
                 ForEach(viewModel.upcomingSteps) { step in
                          dashedRow(step.title)
                      }

            Spacer()
            PrimaryButton(title: "Next") {
                viewModel.goToNextStep()
            }
    }
        .padding()
  }
    
    func dashedRow(_ title: String) -> some View {
        Text(title)
            .font(.body)
            .foregroundStyle(Color.appGray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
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
