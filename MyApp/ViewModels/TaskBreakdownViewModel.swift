//
//  TaskBreakdownViewModel.swift
//  MyApp
//
//  Created by Huda Abdelkader on 12/07/1448 AH.
//

import Foundation
import Observation

@Observable
final class TaskBreakdownViewModel {
    
    var task:TaskItem
    
    init(task: TaskItem) {
        self.task = task
    }
    var steps: [TaskStep] {
        task.sortedSteps
    }
    
    var currentStep: TaskStep?{
        steps.first { $0.isDone == false}
    }
    var doneSteps: [TaskStep] {
        steps.filter { $0.isDone}
    }
    var upcomingSteps: [TaskStep] {
        Array(steps.filter { $0.isDone == false }.dropFirst())
    }
    var isAllDone: Bool {
        currentStep == nil
    }
    func goToNextStep() {
        currentStep?.isDone = true
        
        
        //if isAllDone {
          //  task.isDone = true
        //}
    }
    
    func goBack(to step: TaskStep) {
        for doneStep in doneSteps where doneStep.order >= step.order {
            doneStep.isDone = false
        }
    }
    
 }


