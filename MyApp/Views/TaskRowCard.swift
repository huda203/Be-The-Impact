//
//  TaskRowCard.swift
//  Dotti
//
//  Created by Norah Bindokhi on 21/07/1448 AH.
//

import SwiftUI

struct TaskRowCard: View {
    let title: String
    let icon: String
    let progressText: String
    let progress: Double?

    var body: some View {
        HStack(spacing: 14) {
            // 1) الأيقونة
            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundStyle(Color(Color.appAccent))
                .frame(width: 48)

            // 2) النص في الوسط
            VStack(spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color(Color.appAccent))
                    .lineLimit(1)

                Text(progressText)
                    .font(.caption)
                    .foregroundStyle(Color(Color.appAccent).opacity(0.8))

                if let progress {
                    ProgressView(value: progress)
                        .tint(Color(Color.appAccent))
                }
            }
            .frame(maxWidth: .infinity)

            // 3) السهم
            Image(systemName: "chevron.forward")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color(Color.appAccent))
        }
        .padding(.horizontal, 16)
        .frame(height: 96)
        .background(Color(Color.appInk))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color(Color.appAccent),
                              style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
        )
    }
}

#Preview {
    VStack(spacing: 12) {
        TaskRowCard(title: "Clean my room",
                    icon: "hourglass",
                    progressText: "Session 2 of 4",
                    progress: 0.5)

        TaskRowCard(title: "Draw a sun",
                    icon: "list.clipboard",
                    progressText: "Step 1 of 5",
                    progress: 0.2)
    }
    .padding()
}
