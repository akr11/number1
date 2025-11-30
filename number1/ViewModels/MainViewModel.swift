//
//  MainViewModel.swift
//  number1
//
//  Created by andriy kruglyanko on 11.09.2025.
//

// MARK: - ViewModels/MainViewModel.swift
import Foundation
import CoreData
import SwiftUI

@MainActor
class MainViewModel: ObservableObject {
    @Published var facts: [NumberFact] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiService = NumbersAPIService.shared
    private let persistenceController = PersistenceController.shared

    func loadFacts() {
        let request: NSFetchRequest<NumberFactEntity> = NumberFactEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \NumberFactEntity.date, ascending: true)]

        do {
            let entities = try persistenceController.container.viewContext.fetch(request)
            self.facts = entities.compactMap { entity in
                guard let factText = entity.text,
                      let date = entity.date else { return nil }
                return NumberFact(number: Int(entity.number), text: factText, date: date)
            }
        } catch {
            self.errorMessage = "Помилка завантаження даних: \(error.localizedDescription)"
        }
    }


    func getFactFor(number: Int) {
        Task {
            await fetchFact(for: number)
        }
    }
    
    /// Async version that can be used with `async let` for concurrent fetches
    func fetchFact(for number: Int) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let fact = try await apiService.getFactFor(number: number)
            facts.append(fact)
            saveFact(fact)
        } catch {
            errorMessage = "Помилка отримання факту: \(error.localizedDescription)"
        }
    }

    func getRandomFact() {
        Task {
            isLoading = true
            defer { isLoading = false }

            do {
                let fact = try await apiService.getRandomFact()
                facts.append(fact)
                saveFact(fact)
            } catch {
                errorMessage = "Помилка отримання випадкового факту: \(error.localizedDescription)"
            }
        }
    }

    private func saveFact(_ fact: NumberFact) {
        let context = persistenceController.container.viewContext
        let entity = NumberFactEntity(context: context)
        entity.number = Int64(fact.number)
        entity.text = fact.text
        entity.date = fact.date
        entity.id = fact.id

        do {
            try context.save()
        } catch {
            errorMessage = "Помилка збереження: \(error.localizedDescription)"
        }
    }
}
