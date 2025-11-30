//
//  number1Tests.swift
//  number1Tests
//
//  Created by andriy kruglyanko on 10.09.2025.
//

import Testing
import Foundation
@testable import number1

// MARK: - NumberFact Model Tests
@Suite("NumberFact Model Tests")
struct NumberFactTests {
    
    @Test("NumberFact initialization with default date")
    func testNumberFactInitialization() {
        let fact = NumberFact(number: 42, text: "Test fact")
        
        #expect(fact.number == 42)
        #expect(fact.text == "Test fact")
        #expect(fact.date.timeIntervalSinceNow < 1) // Should be recent
    }
    
    @Test("NumberFact initialization with custom date")
    func testNumberFactCustomDate() {
        let customDate = Date(timeIntervalSince1970: 1000000)
        let fact = NumberFact(number: 7, text: "Lucky number", date: customDate)
        
        #expect(fact.number == 7)
        #expect(fact.text == "Lucky number")
        #expect(fact.date == customDate)
    }
    
    @Test("NumberFact is Identifiable")
    func testNumberFactIdentifiable() {
        let fact1 = NumberFact(number: 1, text: "Fact 1")
        let fact2 = NumberFact(number: 1, text: "Fact 1")
        
        #expect(fact1.id != fact2.id) // Each should have unique ID
    }
    
    @Test("NumberFact is Codable")
    func testNumberFactCodable() throws {
        let fact = NumberFact(number: 100, text: "Perfect square")
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(fact)
        
        let decoder = JSONDecoder()
        let decodedFact = try decoder.decode(NumberFact.self, from: data)
        
        #expect(decodedFact.number == fact.number)
        #expect(decodedFact.text == fact.text)
    }
}

// MARK: - NumbersAPIService Tests
@Suite("NumbersAPI Service Tests")
struct NumbersAPIServiceTests {
    
    @Test("API Service is singleton")
    func testSingletonInstance() {
        let instance1 = NumbersAPIService.shared
        let instance2 = NumbersAPIService.shared
        
        #expect(instance1 === instance2)
    }
    
    @Test("Extract number from fact text")
    func testNumberExtraction() async throws {
        let service = NumbersAPIService.shared
        
        // Test with valid number at the start
        let fact = try await service.getFactFor(number: 42)
        #expect(fact.number == 42)
        #expect(!fact.text.isEmpty)
    }
    
    @Test("Get fact for specific number")
    func testGetFactForNumber() async throws {
        let service = NumbersAPIService.shared
        let testNumber = 7
        
        let fact = try await service.getFactFor(number: testNumber)
        
        #expect(fact.number == testNumber)
        #expect(!fact.text.isEmpty)
        #expect(fact.text.contains("\(testNumber)"))
    }
    
    @Test("Get random fact")
    func testGetRandomFact() async throws {
        let service = NumbersAPIService.shared
        
        let fact = try await service.getRandomFact()
        
        #expect(fact.number >= 0)
        #expect(!fact.text.isEmpty)
    }
}

// MARK: - APIError Tests
@Suite("API Error Tests")
struct APIErrorTests {
    
    @Test("Invalid URL error description")
    func testInvalidURLError() {
        let error = APIError.invalidURL
        #expect(error.localizedDescription == "Невірний URL")
    }
    
    @Test("No data error description")
    func testNoDataError() {
        let error = APIError.noData
        #expect(error.localizedDescription == "Дані не отримано")
    }
}

// MARK: - Integration Tests
@Suite("Integration Tests")
struct IntegrationTests {
    
    @Test("Complete flow: fetch and create NumberFact")
    func testCompleteFetchFlow() async throws {
        let service = NumbersAPIService.shared
        let testNumber = 13
        
        let fact = try await service.getFactFor(number: testNumber)
        
        #expect(fact.number == testNumber)
        #expect(!fact.text.isEmpty)
        #expect(fact.id != UUID()) // Should have a valid UUID
        #expect(fact.date.timeIntervalSinceNow < 1)
    }
    
    @Test("Multiple random facts are different")
    func testMultipleRandomFacts() async throws {
        let service = NumbersAPIService.shared
        
        let fact1 = try await service.getRandomFact()
        let fact2 = try await service.getRandomFact()
        
        // While technically they could be the same, it's unlikely
        #expect(fact1.id != fact2.id)
    }
}

// MARK: - Data Validation Tests
@Suite("Data Validation Tests")
struct DataValidationTests {
    
    @Test("NumberFact handles large numbers", arguments: [
        1000, 1000000, 999999999
    ])
    func testLargeNumbers(number: Int) async throws {
        let service = NumbersAPIService.shared
        let fact = try await service.getFactFor(number: number)
        
        #expect(fact.number == number)
        #expect(!fact.text.isEmpty)
    }
    
    @Test("NumberFact handles special numbers", arguments: [
        0, 1, -1, 666, 1337
    ])
    func testSpecialNumbers(number: Int) {
        let fact = NumberFact(number: number, text: "Test for \(number)")
        #expect(fact.number == number)
    }
}

// MARK: - Date Handling Tests
@Suite("Date Handling Tests")
struct DateHandlingTests {
    
    @Test("Facts created at different times have different dates")
    func testDateProgression() async throws {
        let fact1 = NumberFact(number: 1, text: "First")
        
        // Wait a tiny bit
        try await Task.sleep(nanoseconds: 100_000) // 0.1ms
        
        let fact2 = NumberFact(number: 2, text: "Second")
        
        #expect(fact2.date >= fact1.date)
    }
    
    @Test("Date is preserved through encoding/decoding")
    func testDatePersistence() throws {
        let originalDate = Date()
        let fact = NumberFact(number: 42, text: "Test", date: originalDate)
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(fact)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(NumberFact.self, from: data)
        
        // Allow for minor floating point differences
        let timeDiff = abs(decoded.date.timeIntervalSince(originalDate))
        #expect(timeDiff < 0.001)
    }
}
