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
            
            Spacer()
            
            TechniqueCard(title: "Pomodoro",
                          icon: "hourglass",
                          hintIcon: "studentdesk",
                          hint: "Works best with study tasks")
            .frame(maxWidth: .infinity)
            
            Spacer()

            PrimaryButton(title: "Start") { }
                }
                .padding()
        
                .background(Color.appBackground)
    }
}

struct TechniqueCard: View {
    let title: String
    let icon: String
    let hintIcon: String
    let hint: String
    
    var body: some View {
        
        DarkCard{
            VStack(alignment:.leading){
                HStack(alignment:.top){
                    
                    Text(title)
                        .font(.title3.bold())
                    Spacer()
                    Button { } label: {
                        Image(systemName: "info.circle")
                            .font(.title2)
                    }
                }
                
                Spacer()
                
                Image(systemName: icon)
                    .font(.system(size: 80))
                    .frame(maxWidth: .infinity)
                
                Spacer()
                
                HStack(spacing: 8) {
                    Image(systemName: hintIcon)
                    Text(hint)
                        .font(.caption)
                }
            }
            
            .foregroundStyle(Color.appAccent)
            .frame(height: 247)
        }
        .frame(width: 239)

        
    }
}

#Preview {
    NewTaskView()
}
