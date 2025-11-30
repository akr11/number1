//
//  SnapshotTests.swift
//  number1Tests
//
//  Created by andriy kruglyanko on 27.11.2025.
//

import XCTest
import SnapshotTesting
import SwiftUI
@testable import number1

final class SnapshotTests: XCTestCase {
    
    // MARK: - View Snapshot Tests
    
    func testContentViewSnapshot() {
        let view = ContentView()
        let hostingController = UIHostingController(rootView: view)
        hostingController.view.frame = UIScreen.main.bounds
        
        // Test on iPhone 13
        assertSnapshot(of: hostingController, as: .image(on: .iPhone13))
    }
    
    func testFactRowViewSnapshot() {
        let fact = NumberFact(
            number: 42,
            text: "42 is the answer to the ultimate question of life, the universe, and everything",
            date: Date()
        )
        let view = FactRowView(fact: fact)
        let hostingController = UIHostingController(rootView: view)
        
        assertSnapshot(of: hostingController, as: .image)
    }
    
    func testDetailViewSnapshot() {
        let fact = NumberFact(
            number: 7,
            text: "7 is the number of days in a week",
            date: Date()
        )
        let view = DetailView(fact: fact)
        let hostingController = UIHostingController(rootView: view)
        
        assertSnapshot(of: hostingController, as: .image(on: .iPhone13))
    }
    
    // MARK: - Model Snapshot Tests
    
    func testNumberFactJSONSnapshot() {
        let fact = NumberFact(
            number: 100,
            text: "100 is a perfect square",
            date: Date()
        )
        
        assertSnapshot(of: fact, as: .dump)
    }
    
    // MARK: - Multiple Device Tests
    
    func testContentViewOnDifferentDevices() {
        let view = ContentView()
        let hostingController = UIHostingController(rootView: view)
        hostingController.view.frame = UIScreen.main.bounds
        
        // Test on different device sizes
        assertSnapshot(of: hostingController, as: .image(on: .iPhoneSe))
        assertSnapshot(of: hostingController, as: .image(on: .iPhone13))
        assertSnapshot(of: hostingController, as: .image(on: .iPhone13Pro))
        assertSnapshot(of: hostingController, as: .image(on: .iPadMini))
    }
    
    // MARK: - Dark Mode Tests
    
    func testContentViewDarkMode() {
        let view = ContentView()
        let hostingController = UIHostingController(rootView: view)
        hostingController.overrideUserInterfaceStyle = .dark
        hostingController.view.frame = UIScreen.main.bounds
        
        assertSnapshot(of: hostingController, as: .image(on: .iPhone13))
    }
}

