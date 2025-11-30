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

        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Validate HTTP response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }
        
        // Validate and decode data
        guard let factText = String(data: data, encoding: .utf8), !factText.isEmpty else {
            throw APIError.noData
        }

        return NumberFact(number: number, text: factText)
    }

    func getRandomFact() async throws -> NumberFact {
        let urlString = "http://numbersapi.com/random/math"
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Validate HTTP response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }
        
        // Validate and decode data
        guard let factText = String(data: data, encoding: .utf8), !factText.isEmpty else {
            throw APIError.noData
        }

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
    case invalidResponse
    case serverError(statusCode: Int)

    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Невірний URL"
        case .noData:
            return "Дані не отримано"
        case .invalidResponse:
            return "Невірна відповідь сервера"
        case .serverError(let statusCode):
            return "Помилка сервера (код: \(statusCode))"
        }
    }
}
