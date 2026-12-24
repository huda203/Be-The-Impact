//
//  BadgesView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 13/07/1448 AH.
//
import SwiftUI

struct BadgesView: View {

    // النسخة المشتركة من الـ ViewModel
    @EnvironmentObject var viewModel: BadgesViewModel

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
                .font(.largeTitle.bold())
                .foregroundStyle(Color.appInk)

            // الشبكة
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.badges) { badge in
                    let isOpen = viewModel.isUnlocked(badge)

                    // كرت أبيض من الـ DesignSystem
                    LightCard {
                        VStack(spacing: 12) {
                            Image(systemName: isOpen ? "star.fill" : "lock.fill")
                                .font(.title)
                                .foregroundStyle(isOpen ? Color.appInk : Color.white)
                                .frame(width: 64, height: 64)
                                .background(isOpen ? Color.appAccent : Color.appGray, in: Circle())

                            Text(badge.name)
                                .font(.footnote.weight(.semibold))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }

            // زر تجربة مؤقت (نحذفه بعدين)
            PrimaryButton(title: "+1 task (test)") {
                viewModel.taskCompleted()
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
    }
}

#Preview {
    BadgesView()
        .environmentObject(BadgesViewModel())
}
