//
//  NumbersAPIService.swift
//  number1
//
//  Created by andriy kruglyanko on 12.09.2025.
//

import Foundation

// MARK: - API Service
class NumbersAPIService: ObservableObject {
    static let shared = NumbersAPIService()

    private init() {}

    func getFactFor(number: Int) async throws -> NumberFact {
        let urlString = "http://numbersapi.com/\(number)"
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let factText = String(data: data, encoding: .utf8) ?? "Факт не знайдено"

        return NumberFact(number: number, text: factText)
    }

    func getRandomFact() async throws -> NumberFact {
        let urlString = "http://numbersapi.com/random/math"
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let factText = String(data: data, encoding: .utf8) ?? "Факт не знайдено"

        // Extract number from response (assuming format like "42 is...")
        let number = extractNumberFromFact(factText) ?? 0

        return NumberFact(number: number, text: factText)
    }

    private func extractNumberFromFact(_ fact: String) -> Int? {
        let components = fact.components(separatedBy: " ")
        return Int(components.first ?? "")
    }
}

enum APIError: Error {
    case invalidURL
    case noData

    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Невірний URL"
        case .noData:
            return "Дані не отримано"
        }
    }
}
