//
//  YouDidItView.swift
//  MyApp
//
//  Created by Huda Abdelkader on 13/07/1448 AH.
//

import SwiftUI
import SwiftData

struct YouDidItView: View {

    var viewModel: TaskBreakdownViewModel
    
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.appAccent)
                    .frame(width: 180, height: 180)

                Circle()
                    .fill(Color.appInk)
                    .frame(width: 128, height: 128)

                Image(systemName: "checkmark")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(Color.white)
            }

            Text("You did it!")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.appInk)

            Text("You finished all \(viewModel.steps.count) steps of \(viewModel.task.title)")
                .font(.subheadline)
                .foregroundStyle(Color.appInk.opacity(0.6))
                .multilineTextAlignment(.center)

            Spacer()

            PrimaryButton(title: "Done") {
                // بعدين: يرجع للـ Home
            }
        }
        .padding()
        .background { ConfettiView() }
        .background(Color.appBackground)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.5), trigger: appeared)
        .onAppear { appeared = true }
        
    }
}

#Preview {
    YouDidItView(viewModel: TaskBreakdownViewModel(task: TaskItem.sampleBreakdown))
        .modelContainer(previewContainer)
}
