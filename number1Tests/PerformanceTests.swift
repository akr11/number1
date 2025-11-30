//
//  PerformanceTests.swift
//  number1Tests
//
//  Created by andriy kruglyanko on 27.11.2025.
//

import Testing
import Foundation
@testable import number1

// MARK: - Performance Tests
@Suite("Performance Tests")
struct PerformanceTests {
    
    @Test("NumberFact creation performance")
    func testFactCreationPerformance() {
        let iterations = 10_000
        let start = Date()
        
        for i in 0..<iterations {
            let _ = NumberFact(number: i, text: "Fact \(i)", date: Date())
        }
        
        let duration = Date().timeIntervalSince(start)
        
        // Should complete in reasonable time (less than 1 second for 10k objects)
        #expect(duration < 1.0)
    }
    
    @Test("JSON encoding performance")
    func testJSONEncodingPerformance() throws {
        let facts = (0..<1000).map { i in
            NumberFact(number: i, text: "Test fact \(i)", date: Date())
        }
        
        let encoder = JSONEncoder()
        let start = Date()
        
        for fact in facts {
            let _ = try? encoder.encode(fact)
        }
        
        let duration = Date().timeIntervalSince(start)
        
        // Should encode 1000 objects in less than 1 second
        #expect(duration < 1.0)
    }
    
    @Test("JSON decoding performance")
    func testJSONDecodingPerformance() throws {
        let fact = NumberFact(number: 42, text: "Test fact", date: Date())
        let encoder = JSONEncoder()
        let data = try encoder.encode(fact)
        
        let decoder = JSONDecoder()
        let iterations = 10_000
        let start = Date()
        
        for _ in 0..<iterations {
            let _ = try? decoder.decode(NumberFact.self, from: data)
        }
        
        let duration = Date().timeIntervalSince(start)
        
        // Should decode 10k times in less than 1 second
        #expect(duration < 1.0)
    }
}

// MARK: - Memory Performance Tests
@Suite("Memory Performance Tests")
struct MemoryPerformanceTests {
    
    @Test("Memory usage with many facts")
    func testManyFactsMemory() {
        let count = 100_000
        var facts: [NumberFact] = []
        
        for i in 0..<count {
            facts.append(NumberFact(number: i, text: "Fact \(i)", date: Date()))
        }
        
        #expect(facts.count == count)
        
        // Clear array
        facts.removeAll()
        #expect(facts.isEmpty)
    }
    
    @Test("UUID generation performance")
    func testUUIDGeneration() {
        let iterations = 100_000
        var ids: Set<UUID> = []
        let start = Date()
        
        for _ in 0..<iterations {
            let fact = NumberFact(number: 1, text: "Test", date: Date())
            ids.insert(fact.id)
        }
        
        let duration = Date().timeIntervalSince(start)
        
        // All IDs should be unique
        #expect(ids.count == iterations)
        // Should complete in reasonable time
        #expect(duration < 2.0)
    }
}

// MARK: - Concurrency Performance Tests
@Suite("Concurrency Performance Tests")
@MainActor
struct ConcurrencyPerformanceTests {
    
    @Test("Concurrent fact creation")
    func testConcurrentFactCreation() async throws {
        let taskCount = 100
        let start = Date()
        
        await withTaskGroup(of: NumberFact.self) { group in
            for i in 0..<taskCount {
                group.addTask {
                    NumberFact(number: i, text: "Concurrent fact \(i)", date: Date())
                }
            }
            
            var facts: [NumberFact] = []
            for await fact in group {
                facts.append(fact)
            }
            
            #expect(facts.count == taskCount)
        }
        
        let duration = Date().timeIntervalSince(start)
        #expect(duration < 1.0)
    }
    
    @Test("Concurrent JSON encoding")
    func testConcurrentJSONEncoding() async throws {
        let facts = (0..<100).map { i in
            NumberFact(number: i, text: "Fact \(i)", date: Date())
        }
        
        let start = Date()
        
        await withTaskGroup(of: Data?.self) { group in
            for fact in facts {
                group.addTask {
                    let encoder = JSONEncoder()
                    return try? encoder.encode(fact)
                }
            }
            
            var encodedCount = 0
            for await data in group {
                if data != nil {
                    encodedCount += 1
                }
            }
            
            #expect(encodedCount == facts.count)
        }
        
        let duration = Date().timeIntervalSince(start)
        #expect(duration < 1.0)
    }
}

// MARK: - Data Structure Performance Tests
@Suite("Data Structure Performance Tests")
struct DataStructurePerformanceTests {
    
    @Test("Array operations performance")
    func testArrayOperations() {
        var facts: [NumberFact] = []
        let start = Date()
        
        // Append
        for i in 0..<10_000 {
            facts.append(NumberFact(number: i, text: "Fact \(i)", date: Date()))
        }
        
        // Filter
        let evenFacts = facts.filter { $0.number % 2 == 0 }
        
        // Map
        let numbers = facts.map { $0.number }
        
        // Sort
        let sortedFacts = facts.sorted { $0.number < $1.number }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(facts.count == 10_000)
        #expect(evenFacts.count == 5_000)
        #expect(numbers.count == 10_000)
        #expect(sortedFacts.count == 10_000)
        #expect(duration < 2.0)
    }
    
    @Test("Dictionary operations with facts")
    func testDictionaryOperations() {
        var factDict: [Int: NumberFact] = [:]
        let start = Date()
        
        // Insert
        for i in 0..<10_000 {
            let fact = NumberFact(number: i, text: "Fact \(i)", date: Date())
            factDict[i] = fact
        }
        
        // Lookup
        for i in 0..<10_000 {
            let _ = factDict[i]
        }
        
        // Remove
        for i in 0..<5_000 {
            factDict.removeValue(forKey: i)
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(factDict.count == 5_000)
        #expect(duration < 1.0)
    }
}

// MARK: - String Processing Performance Tests
@Suite("String Processing Performance Tests")
struct StringProcessingTests {
    
    @Test("Long text handling")
    func testLongTextHandling() {
        let longText = String(repeating: "This is a long fact. ", count: 1000)
        let iterations = 1_000
        let start = Date()
        
        for i in 0..<iterations {
            let _ = NumberFact(number: i, text: longText, date: Date())
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(duration < 2.0)
    }
    
    @Test("String operations on fact text")
    func testStringOperations() {
        let fact = NumberFact(number: 42, text: "42 is the answer to everything", date: Date())
        let iterations = 100_000
        let start = Date()
        
        for _ in 0..<iterations {
            let _ = fact.text.uppercased()
            let _ = fact.text.lowercased()
            let _ = fact.text.contains("42")
            let _ = fact.text.count
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(duration < 1.0)
    }
}

// MARK: - Date Performance Tests
@Suite("Date Performance Tests")
struct DatePerformanceTests {
    
    @Test("Date creation performance")
    func testDateCreation() {
        let iterations = 100_000
        var dates: [Date] = []
        let start = Date()
        
        for _ in 0..<iterations {
            dates.append(Date())
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(dates.count == iterations)
        #expect(duration < 1.0)
    }
    
    @Test("Date comparison performance")
    func testDateComparison() {
        let facts = (0..<10_000).map { i in
            NumberFact(number: i, text: "Fact \(i)", date: Date())
        }
        
        let start = Date()
        
        let sortedByDate = facts.sorted { $0.date < $1.date }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(sortedByDate.count == facts.count)
        #expect(duration < 1.0)
    }
}

// MARK: - Algorithm Performance Tests
@Suite("Algorithm Performance Tests")
struct AlgorithmPerformanceTests {
    
    @Test("Binary search on sorted facts")
    func testBinarySearch() {
        let facts = (0..<10_000).map { i in
            NumberFact(number: i, text: "Fact \(i)", date: Date())
        }
        
        let start = Date()
        
        for targetNumber in stride(from: 0, to: 10_000, by: 100) {
            let _ = facts.first { $0.number == targetNumber }
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(duration < 1.0)
    }
    
    @Test("Unique fact filtering")
    func testUniqueFactFiltering() {
        // Create facts with duplicate numbers
        var facts: [NumberFact] = []
        for i in 0..<1_000 {
            facts.append(NumberFact(number: i % 100, text: "Fact \(i)", date: Date()))
        }
        
        let start = Date()
        
        var seenNumbers = Set<Int>()
        let uniqueFacts = facts.filter { fact in
            if seenNumbers.contains(fact.number) {
                return false
            } else {
                seenNumbers.insert(fact.number)
                return true
            }
        }
        
        let duration = Date().timeIntervalSince(start)
        
        #expect(uniqueFacts.count == 100)
        #expect(duration < 0.5)
    }
}












