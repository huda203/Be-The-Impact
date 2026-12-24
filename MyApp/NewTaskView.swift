//
//  Newtaskview.swift
//  MyApp
//
//  Created by Norah Bindokhi on 12/07/1448 AH.
//

import SwiftUI

struct NewTaskView: View {
    @State private var viewModel = NewTaskViewModel()

    /// Called when the user taps Next, with the task name and the chosen technique.
    var onNext: (String, Technique) -> Void = { _, _ in }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) { //spacing: 16
        Text("What do you want to start?")
                .font(.title2.bold())
                .padding(.bottom, 40) //56

            
            TextField("Clean my room", text: $viewModel.title)
                .padding()
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.appGray.opacity(0.4), lineWidth: 1)
                )
               // .padding(.top, 40) //56
            
            Spacer()
            
            ScrollView(.horizontal) {
                           HStack(spacing: 16) {
                               TechniqueCard(title: "Pomodoro",
                                             icon: "hourglass",
                                             hintIcon: "studentdesk",
                                             hint: "Works best with study tasks",
                                             steps: ["Focus for 25 minutes",
                                                     "Take a 5-minute break",
                                                     "After 4 rounds, take a longer break"],
                                             footer: "Short sprints make big tasks feel lighter.",
                               isSelected: viewModel.selectedIndex == 0)
                                   .id(0)

                               TechniqueCard(title: "Break-down tasks",
                                             icon: "list.clipboard",
                                             hintIcon: "clock",
                                             hint: "Works best with daily tasks",
                                             steps: ["Split your task into small steps",
                                                     "Start with the easiest one",
                                                     "Check off each step as you finish it"],
                                             footer: "Small steps make starting easier.",
                               isSelected: viewModel.selectedIndex == 1)
                                   .id(1)
                           }
                           .scrollTargetLayout()
                       }
                       .scrollTargetBehavior(.viewAligned)
                       .scrollPosition(id: $viewModel.selectedIndex)
                       .scrollIndicators(.hidden)
                       .scrollClipDisabled()
                       .contentMargins(.horizontal, 77, for: .scrollContent)
                       .padding(.horizontal, -16)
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

            PrimaryButton(title: "Next") {
                // Card 0 is Pomodoro, card 1 is Break-down.
                onNext(viewModel.title, viewModel.selectedIndex == 1 ? .breakdown : .pomodoro)
            }
            .disabled(!viewModel.canStart)
            .opacity(viewModel.canStart ? 1 : 0.5)
            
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
    let steps: [String]
    let footer: String
    let isSelected: Bool
    @State private var isFlipped = false

    var body: some View {
        ZStack {
            front
                .opacity(isFlipped ? 0 : 1)
            back
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.appAccent, lineWidth: isSelected ? 3 : 0)
        )
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0),
                          axis: (x: 0, y: 1, z: 0),
                          perspective: 0.4)
        .animation(.easeInOut(duration: 0.5), value: isFlipped)
       
        .scaleEffect(isSelected ? 1 : 0.9)
        .animation(.easeInOut(duration: 0.25), value: isSelected)
    }

    var front: some View {
        DarkCard {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    Text(title)
                        .font(.title3.bold())
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isFlipped = true
                        }
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.title2)
                    }
                }

                Spacer()

                HStack(spacing: 8) {
                    Image(systemName: hintIcon)
                    Text(hint)
                        .font(.caption)
                }
            }
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: 80))
            }
            .foregroundStyle(Color.appAccent)
            .frame(height: 247)
        }
        .frame(width: 239)
    }

    var back: some View {
        DarkCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("How it works")
                        .font(.title3.bold())
                    Spacer()
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isFlipped = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                    }
                }
                
                .foregroundStyle(Color.appAccent)

                ForEach(steps.indices, id: \.self) { index in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(Color.appInk)
                            .frame(width: 22, height: 22)
                            .background(Color.appAccent, in: Circle())
                        Text(steps[index])
                            .font(.subheadline)
                    }
                }

                Spacer()

                Text(footer)
                    .font(.caption)
                    .foregroundStyle(Color.appAccent)
                    .frame(maxWidth: .infinity)
            }
            .frame(height: 247)
        }
        .frame(width: 239)
    }
}

#Preview {
    NewTaskView()
}
