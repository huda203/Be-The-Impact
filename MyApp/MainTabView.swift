//
//  MainTabView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 13/07/1448 AH.
//

import SwiftUI

struct MainTabNav: View {

    // أي أيقونة مختارة الحين (2 = الكأس)
    @State private var selected = 2

    var body: some View {
        ZStack(alignment: .bottom) {

            // الشاشة اللي تنعرض
            if selected == 0 {
                MyTasksView()
            } else if selected == 2 {
                BadgesView()
            } else {
                Text("Coming soon")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // الشريط
            HStack(spacing: 28) {
                tabButton(icon: "list.clipboard", index: 0)
                tabButton(icon: "house", index: 1)
                tabButton(icon: "trophy", index: 2)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.white, in: Capsule())
            .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
        }
    }

    // زر واحد في الشريط
    func tabButton(icon: String, index: Int) -> some View {
        Button {
            selected = index
        } label: {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color("DeepPlum"))
                .frame(width: 44, height: 44)
                .background(selected == index ? Color.blue.opacity(0.2) : Color.clear, in: Circle())
        }
    }
}

#Preview {
    MainTabNav()
}
