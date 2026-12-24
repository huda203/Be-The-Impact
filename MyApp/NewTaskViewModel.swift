//
//  Newtaskviewmodel.swift
//  MyApp
//
//  Created by Norah Bindokhi on 12/07/1448 AH.
//

import SwiftUI

@Observable
class NewTaskViewModel {
    var title: String = ""
    var selectedIndex: Int? = 0
    var canStart: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
