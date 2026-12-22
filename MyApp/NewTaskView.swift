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
            
            TabView (selection: $viewModel.selectedIndex) {
                TechniqueCard(title: "Pomodoro",
                              icon: "hourglass",
                              hintIcon: "studentdesk",
                              hint: "Works best with study tasks")
                .tag(0)

                TechniqueCard(title: "Break-down tasks",
                              icon: "list.clipboard",
                              hintIcon: "clock",
                              hint: "Works best with daily tasks")
                .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 300)
            
            HStack(spacing: 8) {
                ForEach(0..<2) { index in
                    Circle()
                        .fill(index == viewModel.selectedIndex ? Color.appInk : Color.appGray)
                        .frame(width: 8, height: 8)
                }
            }
            .frame(maxWidth: .infinity)
            
            Spacer()

            PrimaryButton(title: "Next") { }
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
