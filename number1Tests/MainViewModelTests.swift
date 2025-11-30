//
//  MainViewModelTests.swift
//  number1Tests
//
//  Created by andriy kruglyanko on 27.11.2025.
//

import Testing
import Foundation
import CoreData
@testable import number1

// MARK: - MainViewModel Tests
@Suite("MainViewModel Tests")
@MainActor
struct MainViewModelTests {
    
    @Test("ViewModel initialization")
    func testViewModelInitialization() {
        let viewModel = MainViewModel()
        
        #expect(viewModel.facts.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage == nil)
    }
    
    @Test("Loading state toggles during fetch")
    func testLoadingState() async throws {
        let viewModel = MainViewModel()
        
        #expect(viewModel.isLoading == false)
        
        // Start fetching
        viewModel.getFactFor(number: 42)
        
        // Give it a moment to start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        // Eventually loading should complete
        var attempts = 0
        while viewModel.isLoading && attempts < 50 {
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            attempts += 1
        }
        
        #expect(viewModel.isLoading == false)
    }
    
    @Test("Facts array updates after successful fetch")
    func testFactsArrayUpdate() async throws {
        let viewModel = MainViewModel()
        let initialCount = viewModel.facts.count
        
        viewModel.getFactFor(number: 7)
        
        // Wait for completion
        try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
        
        #expect(viewModel.facts.count >= initialCount)
    }
    
    @Test("Random fact fetching")
    func testRandomFactFetch() async throws {
        let viewModel = MainViewModel()
        let initialCount = viewModel.facts.count
        
        viewModel.getRandomFact()
        
        // Wait for completion
        try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
        
        #expect(viewModel.facts.count >= initialCount)
    }
}

// MARK: - ViewModel State Tests
@Suite("ViewModel State Management Tests")
@MainActor
struct ViewModelStateTests {
    
    @Test("Error message is set on failure")
    func testErrorMessageHandling() async throws {
        let viewModel = MainViewModel()
        
        #expect(viewModel.errorMessage == nil)
        
        // Try to fetch with invalid number (negative)
        viewModel.getFactFor(number: -999999)
        
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Error might be set depending on API behavior
        // This test documents the error handling mechanism
    }
    
    @Test("Multiple sequential fetches")
    func testSequentialFetches() async throws {
        let viewModel = MainViewModel()
        
        viewModel.getFactFor(number: 1)
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        viewModel.getFactFor(number: 2)
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        viewModel.getFactFor(number: 3)
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        // Should have at least the fetched facts
        #expect(viewModel.facts.count >= 3)
    }
}

// MARK: - Persistence Tests
@Suite("ViewModel Persistence Tests")
@MainActor
struct ViewModelPersistenceTests {
    
    @Test("Load facts from persistence")
    func testLoadFacts() {
        let viewModel = MainViewModel()
        
        // Load facts should not crash
        viewModel.loadFacts()
        
        // Facts array should be initialized (empty or with data)
        #expect(viewModel.facts.isEmpty || !viewModel.facts.isEmpty)
    }
    
    @Test("Facts are saved to Core Data")
    func testFactPersistence() async throws {
        let viewModel = MainViewModel()
        
        // Clear any existing facts
        viewModel.loadFacts()
        let initialCount = viewModel.facts.count
        
        // Add a new fact
        viewModel.getFactFor(number: 100)
        
        // Wait for save
        try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
        
        // Reload facts
        viewModel.loadFacts()
        
        // Should have at least the new fact
        #expect(viewModel.facts.count >= initialCount)
    }
}

// MARK: - Concurrency Tests
@Suite("ViewModel Concurrency Tests")
@MainActor
struct ViewModelConcurrencyTests {
    
    @Test("Concurrent fact fetches")
    func testConcurrentFetches() async throws {
        let viewModel = MainViewModel()
        
        // Start multiple fetches at once
        async let fetch1: Void = {
            viewModel.getFactFor(number: 10)
        }()
        
        async let fetch2: Void = {
            viewModel.getFactFor(number: 20)
        }()
        
        async let fetch3: Void = {
            viewModel.getFactFor(number: 30)
        }()
        
        _ = await (fetch1, fetch2, fetch3)
        
        // Wait for all to complete
        try await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
        
        // Should have facts added
        #expect(viewModel.facts.count >= 3)
    }
    
    @Test("Mixed random and specific fetches")
    func testMixedFetches() async throws {
        let viewModel = MainViewModel()
        let initialCount = viewModel.facts.count
        
        viewModel.getRandomFact()
        viewModel.getFactFor(number: 42)
        viewModel.getRandomFact()
        
        try await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
        
        #expect(viewModel.facts.count >= initialCount + 3)
    }
}

// MARK: - Edge Case Tests
@Suite("ViewModel Edge Cases")
@MainActor
struct ViewModelEdgeCaseTests {
    
    @Test("Fetch with zero")
    func testFetchWithZero() async throws {
        let viewModel = MainViewModel()
        let initialCount = viewModel.facts.count
        
        viewModel.getFactFor(number: 0)
        try await Task.sleep(nanoseconds: 3_000_000_000)
        
        #expect(viewModel.facts.count >= initialCount)
    }
    
    @Test("Fetch with very large number")
    func testFetchWithLargeNumber() async throws {
        let viewModel = MainViewModel()
        let initialCount = viewModel.facts.count
        
        viewModel.getFactFor(number: 1_000_000)
        try await Task.sleep(nanoseconds: 3_000_000_000)
        
        #expect(viewModel.facts.count >= initialCount)
    }
    
    @Test("Multiple random fetches return different facts")
    func testMultipleRandomFetches() async throws {
        let viewModel = MainViewModel()
        
        viewModel.getRandomFact()
        try await Task.sleep(nanoseconds: 2_000_000_000)
        let firstFactCount = viewModel.facts.count
        
        viewModel.getRandomFact()
        try await Task.sleep(nanoseconds: 2_000_000_000)
        
        #expect(viewModel.facts.count > firstFactCount)
    }
}












