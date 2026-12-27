//
//  AllDoneView.swift
//  MyApp
//
//  Created by Huda Abdelkader on 13/07/1448 AH.
//

import SwiftUI
import SwiftData

struct AllDoneView: View {

    var viewModel: TaskBreakdownViewModel
    @State private var showYouDidIt = false
    @State private var visibleCount = 0
    @State private var checkedCount = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.task.title)
                .font(.body)
                .foregroundStyle(Color.appInk.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 12))

            ForEach(Array(viewModel.steps.enumerated()), id: \.element.id) { index, step in
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color.appAccent)
                        .opacity(index < checkedCount ? 1 : 0)
                        .scaleEffect(index < checkedCount ? 1 : 0.3)

                    Text(step.title)
                        .font(.body.bold())
                        .foregroundStyle(Color.appBackground)
                        .frame(maxWidth: .infinity)
                }
                .padding(14)
                .background(Color.appInk, in: RoundedRectangle(cornerRadius: 12))
                .opacity(index < visibleCount ? 1 : 0)
                .scaleEffect(index < visibleCount ? 1 : 0.8)
                
            }

            Spacer()
        }
        .padding()
        .background(Color.appBackground)
        .overlay {
            if showYouDidIt {
                YouDidItView(viewModel: viewModel)
                    .transition(.opacity)
            }
        }
        .task {
            for number in 1...viewModel.steps.count {
                try? await Task.sleep(for: .seconds(0.5))
                withAnimation(.spring) {
                    visibleCount = number
                }
                
                try? await Task.sleep(for: .seconds(0.4))
                withAnimation(.spring) {
                    checkedCount = number
                }
            }
            try? await Task.sleep(for: .seconds(2.0))
            withAnimation {
                showYouDidIt = true
            }
        }                                          }
}

#Preview {
    AllDoneView(viewModel: TaskBreakdownViewModel(task: TaskItem.sampleBreakdown))
        .modelContainer(previewContainer)
}
