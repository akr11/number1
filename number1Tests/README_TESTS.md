# Testing Documentation for number1

This project uses **two complementary testing frameworks** to provide comprehensive test coverage:

## 🧪 Testing Frameworks

### 1. Swift Testing Framework (Modern)
- **Files**: `number1Tests.swift`, `MainViewModelTests.swift`, `UIComponentTests.swift`, `PerformanceTests.swift`
- **Features**: 
  - Modern Swift-native testing
  - Uses `@Test`, `@Suite`, `#expect()` macros
  - Better parameterized testing with `arguments:`
  - Cleaner async/await support
  - Better test organization

### 2. XCTest + SnapshotTesting (Visual)
- **File**: `SnapshotTests.swift`
- **Features**:
  - Visual regression testing
  - Screenshot comparison
  - UI snapshot validation
  - Multi-device testing

---

## 📁 Test File Structure

### `number1Tests.swift`
**Swift Testing Framework** - Core functionality tests
- ✅ `NumberFactTests` - Model validation
- ✅ `NumbersAPIServiceTests` - API service functionality
- ✅ `APIErrorTests` - Error handling
- ✅ `IntegrationTests` - End-to-end flows
- ✅ `DataValidationTests` - Edge cases with large/special numbers
- ✅ `DateHandlingTests` - Date encoding/decoding

### `MainViewModelTests.swift`
**Swift Testing Framework** - ViewModel testing
- ✅ `MainViewModelTests` - Basic initialization and state
- ✅ `ViewModelStateTests` - State management
- ✅ `ViewModelPersistenceTests` - Core Data integration
- ✅ `ViewModelConcurrencyTests` - Concurrent operations
- ✅ `ViewModelEdgeCaseTests` - Edge case handling

### `UIComponentTests.swift`
**Swift Testing Framework** - UI component testing
- ✅ `UIComponentTests` - View initialization
- ✅ `ViewDataBindingTests` - Data binding validation
- ✅ `ViewStateTests` - View state management
- ✅ `ViewIntegrationTests` - View integration
- ✅ `ViewRenderingTests` - Rendering with various data
- ✅ `ViewAccessibilityTests` - Accessibility support
- ✅ `ViewMemoryTests` - Memory management

### `PerformanceTests.swift`
**Swift Testing Framework** - Performance testing
- ✅ `PerformanceTests` - Creation and encoding performance
- ✅ `MemoryPerformanceTests` - Memory usage
- ✅ `ConcurrencyPerformanceTests` - Concurrent operations
- ✅ `DataStructurePerformanceTests` - Collections performance
- ✅ `StringProcessingTests` - String operations
- ✅ `DatePerformanceTests` - Date operations
- ✅ `AlgorithmPerformanceTests` - Search and filter operations

### `SnapshotTests.swift`
**XCTest + SnapshotTesting** - Visual regression testing
- ✅ View snapshot tests (ContentView, FactRowView, DetailView)
- ✅ Model dump tests
- ✅ Multi-device tests (iPhone SE, iPhone 13, iPhone 13 Pro, iPad Mini)
- ✅ Dark mode tests

---

## 🚀 Running Tests

### Run All Tests
```bash
# In Xcode
⌘ + U

# Command line
xcodebuild test -scheme number1 -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Run Specific Test Suite
```bash
# Swift Testing - Run specific suite
xcodebuild test -scheme number1 -only-testing:number1Tests/NumberFactTests

# XCTest - Run specific test
xcodebuild test -scheme number1 -only-testing:number1Tests/SnapshotTests/testContentViewSnapshot
```

### Run Tests in Xcode
1. Open Test Navigator (⌘ + 6)
2. Click diamond icon next to any test or suite
3. View results in Report Navigator (⌘ + 9)

---

## 📸 Snapshot Testing Guide

### First Run (Recording)
When you run snapshot tests for the first time, they will **record** reference images:

```swift
assertSnapshot(of: view, as: .image(on: .iPhone13))
// Creates: __Snapshots__/SnapshotTests/testName.png
```

Reference snapshots are saved in:
```
number1Tests/__Snapshots__/SnapshotTests/
```

### Subsequent Runs (Comparison)
- Tests compare new snapshots against recorded references
- ❌ **Fail** = Visual differences detected
- ✅ **Pass** = Images match

### Update Snapshots
If UI changes are intentional, update reference snapshots:

```swift
func testContentViewSnapshot() {
    isRecording = true  // ← Add this line
    let view = ContentView()
    assertSnapshot(of: hostingController, as: .image(on: .iPhone13))
}
```

Run the test once, then remove `isRecording = true`.

### Available Snapshot Strategies

```swift
// Image snapshots
.image                                    // Default device
.image(on: .iPhone13)                    // iPhone 13
.image(on: .iPhoneSe)                    // iPhone SE
.image(on: .iPhone13Pro)                 // iPhone 13 Pro
.image(on: .iPadMini)                    // iPad Mini
.image(on: .iPadMini(.landscape))        // Landscape

// Text snapshots
.dump                                     // Swift dump()
.recursiveDescription                     // UIKit description

// Data snapshots (for Codable types)
.json                                     // JSON representation
.plist                                    // Property list
```

---

## 🧪 Swift Testing Framework Features

### Test Organization
```swift
@Suite("My Test Suite")
struct MyTests {
    @Test("Test description")
    func testSomething() {
        #expect(condition)
    }
}
```

### Expectations
```swift
// Modern syntax
#expect(value == expected)
#expect(value != unwanted)
#expect(array.isEmpty)

// Throwing tests
@Test func testThrowing() throws {
    try somethingThatThrows()
}
```

### Parameterized Tests
```swift
@Test("Test with multiple values", arguments: [1, 2, 3, 4, 5])
func testWithArguments(number: Int) {
    #expect(number > 0)
}
```

### Async Tests
```swift
@Test func testAsync() async throws {
    let result = try await asyncFunction()
    #expect(result != nil)
}
```

### Main Actor Tests
```swift
@MainActor
@Test func testOnMainThread() {
    let viewModel = MainViewModel()
    #expect(viewModel.facts.isEmpty)
}
```

---

## 📊 Test Coverage

### Model Layer
- ✅ NumberFact creation, encoding, decoding
- ✅ Identifiable and Codable conformance
- ✅ Edge cases (large numbers, special values)

### Service Layer
- ✅ NumbersAPIService singleton
- ✅ API requests (specific number, random)
- ✅ Error handling (invalid URL, no data)
- ✅ Number extraction from responses

### ViewModel Layer
- ✅ MainViewModel initialization
- ✅ State management (loading, errors)
- ✅ Core Data persistence
- ✅ Concurrent operations
- ✅ Edge cases (zero, large numbers)

### View Layer
- ✅ View initialization (ContentView, FactRowView, DetailView)
- ✅ Data binding
- ✅ State management
- ✅ Rendering with various data
- ✅ Memory management
- ✅ Visual regression (snapshots)

### Performance
- ✅ Object creation speed
- ✅ JSON encoding/decoding
- ✅ Memory usage
- ✅ Concurrent operations
- ✅ Collection operations
- ✅ Algorithm efficiency

---

## 🎯 Best Practices

### 1. Test Naming
```swift
// ✅ Good - Descriptive
@Test("NumberFact encodes to JSON correctly")
func testNumberFactJSONEncoding() { }

// ❌ Bad - Vague
@Test func test1() { }
```

### 2. Arrange-Act-Assert Pattern
```swift
@Test func testExample() {
    // Arrange
    let fact = NumberFact(number: 42, text: "Test")
    
    // Act
    let encoded = try encoder.encode(fact)
    
    // Assert
    #expect(encoded != nil)
}
```

### 3. Async Testing
```swift
@Test func testAsync() async throws {
    let service = NumbersAPIService.shared
    
    let fact = try await service.getFactFor(number: 42)
    
    #expect(fact.number == 42)
}
```

### 4. Snapshot Testing
```swift
// Always use consistent device configurations
assertSnapshot(of: view, as: .image(on: .iPhone13))

// Test both light and dark modes
hostingController.overrideUserInterfaceStyle = .dark
assertSnapshot(of: hostingController, as: .image(on: .iPhone13))
```

### 5. Performance Testing
```swift
@Test func testPerformance() {
    let start = Date()
    
    // Code to test
    performExpensiveOperation()
    
    let duration = Date().timeIntervalSince(start)
    #expect(duration < 1.0) // Should complete in < 1 second
}
```

---

## 🐛 Debugging Tests

### View Test Results
1. Open Test Navigator (⌘ + 6)
2. Click on failed test
3. View failure details in editor

### Snapshot Diff Viewing
When snapshot tests fail:
1. Find diff in test results
2. Reference image: `__Snapshots__/SnapshotTests/testName.png`
3. Failed image: Attached to test results
4. Use external diff tool: Preview, Kaleidoscope, etc.

### Common Issues

#### Snapshot Tests Fail on Different Machines
- **Cause**: Different simulators or OS versions
- **Solution**: Run tests on same simulator configuration
- **Fix**: Use consistent device in `as: .image(on: .iPhone13)`

#### Async Tests Timeout
- **Cause**: Network delays or slow operations
- **Solution**: Increase sleep time or add better waits
```swift
try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
```

#### Core Data Tests Fail
- **Cause**: Persistence conflicts
- **Solution**: Use in-memory store for tests
- **Fix**: Create test-specific PersistenceController

---

## 📚 Resources

### Swift Testing
- [Swift Testing Documentation](https://developer.apple.com/documentation/testing)
- [WWDC 2024: Meet Swift Testing](https://developer.apple.com/videos/play/wwdc2024/10179/)

### SnapshotTesting
- [swift-snapshot-testing GitHub](https://github.com/pointfreeco/swift-snapshot-testing)
- [Point-Free Episode: Tour of Snapshot Testing](https://www.pointfree.co/episodes/ep41-a-tour-of-snapshot-testing)

### XCTest
- [XCTest Documentation](https://developer.apple.com/documentation/xctest)
- [Testing in Xcode](https://developer.apple.com/documentation/xcode/testing-your-apps-in-xcode)

---

## ✅ Test Checklist

- [x] Model tests (NumberFact)
- [x] Service tests (NumbersAPIService)
- [x] ViewModel tests (MainViewModel)
- [x] View initialization tests
- [x] Snapshot tests (visual regression)
- [x] Performance tests
- [x] Edge case tests
- [x] Error handling tests
- [x] Async/concurrency tests
- [x] Integration tests
- [x] Memory management tests

---

**Total Test Count**: 80+ tests across 5 files

**Frameworks Used**:
- ✅ Swift Testing (modern Swift-native testing)
- ✅ XCTest (snapshot and visual testing)
- ✅ SnapshotTesting (Point-Free library)

**Coverage**: Model, Service, ViewModel, View, Performance, Integration












