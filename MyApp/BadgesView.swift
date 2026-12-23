//
//  BadgesView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 13/07/1448 AH.
//
import SwiftUI

struct BadgesView: View {

    // الدماغ اللي يحسب البادجز
    @StateObject private var viewModel = BadgesViewModel()

    // 3 أعمدة
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            // العنوان
            Text("Badges")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Color("DeepPlum"))

            // الشبكة
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.badges) { badge in

                    VStack(spacing: 12) {
                        Image(systemName: viewModel.isUnlocked(badge) ? "star.fill" : "lock.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(viewModel.isUnlocked(badge) ? Color.yellow : Color.gray.opacity(0.3), in: Circle())

                        Text(badge.name)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color("DeepPlum"))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
                    .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
                }
            }

            // زر تجربة مؤقت (نحذفه بعدين)
            Button("+1 task (تجربة)") {
                viewModel.taskCompleted()
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }
}

#Preview {
    BadgesView()
}
