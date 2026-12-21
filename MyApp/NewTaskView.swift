//
//  Newtaskview.swift
//  MyApp
//
//  Created by Norah Bindokhi on 12/07/1448 AH.
//

import SwiftUI

struct NewTaskView: View {
    @State private var viewModel = NewTaskViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
        Text("What do you want to start?")
                .font(.title2.bold())
            
            TextField("Brush my teeth", text: $viewModel.title)
                .padding()
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
            
            DarkCard {
                Text("Pomodoro")
                    .font(.title3.bold())
            }

            Spacer()

            PrimaryButton(title: "Start") { }
                }
                .padding()
        
                .background(Color.appBackground)
    }
}

#Preview {
    NewTaskView()
}
