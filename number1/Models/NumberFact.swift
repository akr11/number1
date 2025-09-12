//
//  NumberFact.swift
//  number1
//
//  Created by andriy kruglyanko on 11.09.2025.
//

import Foundation

struct NumberFact: Codable, Identifiable {
    var id = UUID()
    let number: Int
    let text: String
    let date: Date

    init(number: Int, text: String, date: Date = Date()) {
        self.number = number
        self.text = text
        self.date = date
    }
}
