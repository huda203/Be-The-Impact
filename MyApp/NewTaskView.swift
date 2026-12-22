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
            
            DarkCard {
                VStack(alignment:.leading){
                    HStack(alignment:.top){
                        
                        Text("Pomodoro")
                            .font(.title3.bold())
                        Spacer()
                        Button { } label: {
                            Image(systemName: "info.circle")
                                .font(.title2)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "hourglass")
                        .font(.system(size: 80))
                        .frame(maxWidth: .infinity)
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        Image(systemName: "studentdesk")
                        Text("Works best with study tasks")
                            .font(.caption)
                    }
                }
                
                .foregroundStyle(Color.appAccent)
                .frame(height: 247)
            }
            
            .frame(width: 239)
            .frame(maxWidth: .infinity)
            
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
