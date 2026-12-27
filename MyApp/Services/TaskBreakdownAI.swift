//
//  TaskBreakdownAI.swift
//  MyApp
//
//  Created by Huda Abdelkader on 14/07/1448 AH.
//

import Foundation
import FoundationModels

@Generable
struct TimeEstimate {
    @Guide(description: "Realistic minutes for a teenager. Examples: text a friend = 2, clean a room = 40, study for a test = 30")
    var minutes: Int
}

@Generable
struct StepList {
    @Guide(description: "Small steps in the order a person would do them")
    var steps: [String]
}

@Generable
struct StepOrder {
    @Guide(description: "For each step: 1 = put things away, 2 = make the bed, 3 = wipe surfaces, 4 = sweep the floor, 5 = mop the floor", .element(.range(1...5)))
    var numbers: [Int]
}

final class TaskBreakdownAI {
    var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }
    
    private let instructions = """
    You help teenagers with ADHD break a task into small steps.
    Do not repeat a step.
    Stay inside the place or thing the task is about.
    Split big actions into smaller ones.
    Each step should take 5 minutes or less.
    Put the steps in a logical order.
    For cleaning, always use this order:
    1. Put things back in their place.
    2. Make the bed.
    3. Wipe the surfaces.
    4. Sweep the floor.
    5. Mop the floor.
   Do not add steps about finding or opening things.
    Do not add two steps that do the same thing.
   The first step must be very easy and
   take less than 2 minutes.
    Use general steps that fit almost anyone.
    Do not mention things that not everyone has.
    Every step must be directly about doing the task.
    Each step is short and starts with a verb.
    Example of a small task, "Text my friend":
    Open the chat.
    Write your message.
    Press send.
    Example of a big task, "Do the laundry":
    Collect the dirty clothes.
    Sort light and dark clothes.
    Put one pile in the washer.
    Add soap and start it.
    Move the clothes to dry.
    Fold the dry clothes.
    Put them away.
   """
    
    func breakDown(_ taskTitle: String) async throws -> [String] {
        let session = LanguageModelSession(instructions: instructions)
        let estimate = try await session.respond(
        to: "How many minutes does this task usually take? Task: \(taskTitle)", generating: TimeEstimate.self,
        options: GenerationOptions(samplingMode: .greedy)
        )
        let count = min(max(estimate.content.minutes / 5, 3), 8)
        let response = try await session.respond(to: "Task: \(taskTitle). Give exactly \(count) steps.",
        generating: StepList.self,
            options: GenerationOptions(samplingMode: .greedy)
        )
        
        let steps = response.content.steps
        let list = steps.joined(separator: "\n")

        let order = try await LanguageModelSession().respond(
            to: "For each step, answer 1, 2, 3, 4, or 5:\n\(list)",
            generating: StepOrder.self,
            options: GenerationOptions(samplingMode: .greedy)
        )
        
        let numbers = order.content.numbers
        var ranked: [(step: String, number: Int)] = []
        for i in 0..<steps.count {
            let number = i < numbers.count ? numbers[i] : 2
            ranked.append((steps[i], number))
        }
        return ranked.sorted { $0.number < $1.number }.map { $0.step }
        
    }

}
