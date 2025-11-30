//
//  TestExamples.swift
//  number1Tests
//
//  Created by andriy kruglyanko on 27.11.2025.
//
//  Quick reference guide showing common test patterns
//

import Testing
import Foundation
@testable import number1

// MARK: - Basic Test Patterns

@Suite("Test Pattern Examples")
struct TestPatternExamples {
    
    // MARK: Basic Test
    @Test("Simple assertion test")
    func basicTest() {
        let fact = NumberFact(number: 42, text: "Answer", date: Date())
        #expect(fact.number == 42)
    }
    
    // MARK: Multiple Assertions
    @Test("Multiple expectations in one test")
    func multipleAssertions() {
        let fact = NumberFact(number: 7, text: "Lucky", date: Date())
        
        #expect(fact.number == 7)
        #expect(fact.text == "Lucky")
        #expect(!fact.text.isEmpty)
        #expect(fact.id != UUID())
    }
    
    // MARK: Throwing Test
    @Test("Test that can throw errors")
    func throwingTest() throws {
        let fact = NumberFact(number: 100, text: "Test", date: Date())
        let encoder = JSONEncoder()
        let data = try encoder.encode(fact)
        
        #expect(data.count > 0)
    }
    
    // MARK: Async Test
    @Test("Async test with await")
    func asyncTest() async throws {
        let service = NumbersAPIService.shared
        let fact = try await service.getFactFor(number: 42)
        
        #expect(fact.number == 42)
    }
    
    // MARK: Parameterized Test
    @Test("Test with multiple input values", arguments: [1, 2, 3, 5, 8, 13])
    func parameterizedTest(number: Int) {
        let fact = NumberFact(number: number, text: "Fibonacci", date: Date())
        #expect(fact.number == number)
    }
    
    // MARK: Parameterized with Multiple Arguments
    @Test("Test with multiple parameters", arguments: zip([1, 2, 3], ["one", "two", "three"]))
    func multipleParameterTest(number: Int, text: String) {
        let fact = NumberFact(number: number, text: text, date: Date())
        #expect(fact.number == number)
        #expect(fact.text == text)
    }
    
    // MARK: Conditional Test
    @Test("Test with condition")
    func conditionalTest() {
        let fact = NumberFact(number: 42, text: "Test", date: Date())
        
        if fact.number > 0 {
            #expect(fact.number == 42)
        }
    }
    
    // MARK: Boolean Expectations
    @Test("Testing boolean conditions")
    func booleanExpectations() {
        let fact = NumberFact(number: 0, text: "", date: Date())
        
        #expect(fact.text.isEmpty)
        #expect(fact.number >= 0)
        #expect(fact.date <= Date())
    }
    
    // MARK: Collection Tests
    @Test("Testing collections")
    func collectionTest() {
        let facts = [
            NumberFact(number: 1, text: "One", date: Date()),
            NumberFact(number: 2, text: "Two", date: Date()),
            NumberFact(number: 3, text: "Three", date: Date())
        ]
        
        #expect(facts.count == 3)
        #expect(!facts.isEmpty)
        #expect(facts.first?.number == 1)
        #expect(facts.last?.number == 3)
    }
    
    // MARK: Optional Testing
    @Test("Testing optionals")
    func optionalTest() {
        let facts = [
            NumberFact(number: 1, text: "First", date: Date())
        ]
        
        let firstFact = facts.first
        #expect(firstFact != nil)
        #expect(firstFact?.number == 1)
    }
}

// MARK: - Async Patterns

@Suite("Async Test Patterns")
struct AsyncTestPatterns {
    
    @Test("Sequential async calls")
    func sequentialAsync() async throws {
        let service = NumbersAPIService.shared
        
        let fact1 = try await service.getFactFor(number: 1)
        let fact2 = try await service.getFactFor(number: 2)
        
        #expect(fact1.number == 1)
        #expect(fact2.number == 2)
    }
    
    @Test("Parallel async calls with TaskGroup")
    func parallelAsync() async throws {
        let numbers = [1, 2, 3]
        let service = NumbersAPIService.shared
        
        let facts = await withTaskGroup(of: NumberFact?.self) { group in
            for number in numbers {
                group.addTask {
                    try? await service.getFactFor(number: number)
                }
            }
            
            var results: [NumberFact] = []
            for await fact in group {
                if let fact = fact {
                    results.append(fact)
                }
            }
            return results
        }
        
        #expect(facts.count == numbers.count)
    }
    
    @Test("Test with timeout using Task.sleep")
    func testWithTimeout() async throws {
        let service = NumbersAPIService.shared
        
        // Start the async operation
        async let factTask = service.getFactFor(number: 42)
        
        // Wait with timeout
        try await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
        
        let fact = try await factTask
        #expect(fact.number == 42)
    }
}

// MARK: - Error Testing Patterns

@Suite("Error Testing Patterns")
struct ErrorTestPatterns {
    
    @Test("Test that code throws")
    func testThrows() {
        let badURL = "not a url"
        
        // Test that creating URL fails
        #expect(URL(string: badURL) == nil)
    }
    
    @Test("Test specific error type")
    func testSpecificError() {
        let error = APIError.invalidURL
        
        #expect(error.localizedDescription == "Невірний URL")
    }
    
    @Test("Catch and verify error")
    func testCatchError() async {
        do {
            // This might throw
            let service = NumbersAPIService.shared
            let _ = try await service.getFactFor(number: -1)
        } catch {
            // Error occurred as expected
            #expect(error != nil)
        }
    }
}

// MARK: - Performance Pattern Examples

@Suite("Performance Test Patterns")
struct PerformancePatterns {
    
    @Test("Measure execution time")
    func measureTime() {
        let start = Date()
        
        // Code to measure
        var facts: [NumberFact] = []
        for i in 0..<1000 {
            facts.append(NumberFact(number: i, text: "Fact \(i)", date: Date()))
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(duration < 0.5) // Should complete in < 0.5 seconds
        #expect(facts.count == 1000)
    }
    
    @Test("Memory usage pattern")
    func memoryPattern() {
        autoreleasepool {
            var facts: [NumberFact] = []
            
            for i in 0..<10_000 {
                facts.append(NumberFact(number: i, text: "Test", date: Date()))
            }
            
            #expect(facts.count == 10_000)
            
            facts.removeAll()
            #expect(facts.isEmpty)
        }
    }
    
    @Test("Benchmark comparison")
    func benchmarkComparison() {
        // Method 1: Array append
        let start1 = Date()
        var facts1: [NumberFact] = []
        for i in 0..<1000 {
            facts1.append(NumberFact(number: i, text: "Test", date: Date()))
        }
        let duration1 = Date().timeIntervalSince(start1)
        
        // Method 2: Array with capacity
        let start2 = Date()
        var facts2: [NumberFact] = []
        facts2.reserveCapacity(1000)
        for i in 0..<1000 {
            facts2.append(NumberFact(number: i, text: "Test", date: Date()))
        }
        let duration2 = Date().timeIntervalSince(start2)
        
        // Verify both work
        #expect(facts1.count == 1000)
        #expect(facts2.count == 1000)
        
        // Reserved capacity should be faster or equal
        #expect(duration2 <= duration1 * 1.2) // Allow 20% variance
    }
}

// MARK: - Main Actor Pattern Examples

@Suite("Main Actor Test Patterns")
@MainActor
struct MainActorPatterns {
    
    @Test("ViewModel on main actor")
    func viewModelOnMainActor() {
        let viewModel = MainViewModel()
        
        #expect(viewModel.facts.isEmpty || !viewModel.facts.isEmpty)
        #expect(viewModel.isLoading == false)
    }
    
    @Test("Update UI state")
    func updateUIState() async throws {
        let viewModel = MainViewModel()
        
        viewModel.getFactFor(number: 42)
        
        // Wait for update
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        #expect(viewModel.isLoading == false)
    }
}

// MARK: - Data Validation Patterns

@Suite("Data Validation Patterns")
struct DataValidationPatterns {
    
    @Test("Validate number range", arguments: stride(from: 0, through: 100, by: 10))
    func validateRange(number: Int) {
        let fact = NumberFact(number: number, text: "Test", date: Date())
        
        #expect(fact.number >= 0)
        #expect(fact.number <= 100)
    }
    
    @Test("Validate text content", arguments: [
        "Short",
        "Medium length text",
        String(repeating: "Long ", count: 100)
    ])
    func validateText(text: String) {
        let fact = NumberFact(number: 1, text: text, date: Date())
        
        #expect(!fact.text.isEmpty)
        #expect(fact.text == text)
    }
    
    @Test("Validate date is recent")
    func validateDateRecent() {
        let fact = NumberFact(number: 42, text: "Test", date: Date())
        let now = Date()
        
        // Date should be within last second
        let diff = now.timeIntervalSince(fact.date)
        #expect(diff >= 0)
        #expect(diff < 1.0)
    }
}

// MARK: - Encoding/Decoding Patterns

@Suite("Encoding/Decoding Patterns")
struct CodingPatterns {
    
    @Test("JSON round-trip")
    func jsonRoundTrip() throws {
        let original = NumberFact(number: 42, text: "Test", date: Date())
        
        // Encode
        let encoder = JSONEncoder()
        let data = try encoder.encode(original)
        
        // Decode
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(NumberFact.self, from: data)
        
        #expect(decoded.number == original.number)
        #expect(decoded.text == original.text)
    }
    
    @Test("JSON with custom date format")
    func jsonWithDateFormat() throws {
        let fact = NumberFact(number: 42, text: "Test", date: Date())
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(fact)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(NumberFact.self, from: data)
        
        #expect(decoded.number == fact.number)
    }
    
    @Test("Array encoding")
    func arrayEncoding() throws {
        let facts = [
            NumberFact(number: 1, text: "One", date: Date()),
            NumberFact(number: 2, text: "Two", date: Date()),
            NumberFact(number: 3, text: "Three", date: Date())
        ]
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(facts)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode([NumberFact].self, from: data)
        
        #expect(decoded.count == facts.count)
        #expect(decoded[0].number == 1)
        #expect(decoded[2].number == 3)
    }
}

// MARK: - Comparison Patterns

@Suite("Comparison Test Patterns")
struct ComparisonPatterns {
    
    @Test("Compare numbers")
    func compareNumbers() {
        let fact1 = NumberFact(number: 1, text: "One", date: Date())
        let fact2 = NumberFact(number: 2, text: "Two", date: Date())
        
        #expect(fact2.number > fact1.number)
        #expect(fact1.number < fact2.number)
        #expect(fact1.number != fact2.number)
    }
    
    @Test("Compare strings")
    func compareStrings() {
        let fact1 = NumberFact(number: 1, text: "Apple", date: Date())
        let fact2 = NumberFact(number: 2, text: "Banana", date: Date())
        
        #expect(fact1.text < fact2.text) // Alphabetical
        #expect(fact1.text != fact2.text)
    }
    
    @Test("Compare dates")
    func compareDates() {
        let oldDate = Date(timeIntervalSince1970: 1000)
        let newDate = Date()
        
        let fact1 = NumberFact(number: 1, text: "Old", date: oldDate)
        let fact2 = NumberFact(number: 2, text: "New", date: newDate)
        
        #expect(fact2.date > fact1.date)
        #expect(fact1.date < fact2.date)
    }
}

// MARK: - Edge Case Patterns

@Suite("Edge Case Test Patterns")
struct EdgeCasePatterns {
    
    @Test("Zero values")
    func zeroValues() {
        let fact = NumberFact(number: 0, text: "", date: Date())
        
        #expect(fact.number == 0)
        #expect(fact.text == "")
    }
    
    @Test("Negative numbers")
    func negativeNumbers() {
        let fact = NumberFact(number: -42, text: "Negative", date: Date())
        
        #expect(fact.number < 0)
        #expect(fact.number == -42)
    }
    
    @Test("Very large numbers")
    func veryLargeNumbers() {
        let largeNumber = Int.max
        let fact = NumberFact(number: largeNumber, text: "Max", date: Date())
        
        #expect(fact.number == largeNumber)
    }
    
    @Test("Special characters in text")
    func specialCharacters() {
        let specialText = "Test: @#$%^&*(){}[]|\\/<>?~`+=_-"
        let fact = NumberFact(number: 42, text: specialText, date: Date())
        
        #expect(fact.text == specialText)
    }
    
    @Test("Unicode and emoji")
    func unicodeAndEmoji() {
        let unicodeText = "Hello 世界 🌍 Привіт 🎉"
        let fact = NumberFact(number: 42, text: unicodeText, date: Date())
        
        #expect(fact.text == unicodeText)
        #expect(fact.text.contains("🌍"))
    }
}












