//
//  ContentView.swift
//  number1
//
//  Created by andriy kruglyanko on 10.09.2025.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @StateObject private var viewModel = MainViewModel()
    @State private var inputNumber = ""
    @State private var selectedFact: NumberFact?
    @State private var showingDetail = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Upper Part - Input and Buttons
                VStack(spacing: 16) {
                    Text("Цікаві факти про числа")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    HStack {
                        TextField("Введіть число", text: $inputNumber)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)

                        Button("Отримати факт") {
                            if let number = Int(inputNumber), number >= 0 {
                                Task {
                                    await viewModel.getFactFor(number: number)
                                }
                                inputNumber = ""
                                hideKeyboard()
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .disabled(inputNumber.isEmpty || Int(inputNumber) == nil)
                    }

                    Button("Отримати факт про випадкове число") {
                        Task {
                            await viewModel.getRandomFact()
                        }
                        hideKeyboard()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)

                // Lower Part - History
                VStack(alignment: .leading, spacing: 8) {
                    Text("Історія запитів")
                        .font(.headline)
                        .padding(.horizontal)

                    if viewModel.facts.isEmpty {
                        Text("Поки що немає жодних запитів")
                            .foregroundColor(.gray)
                            .padding()
                    } else {
                        List {
                            ForEach(viewModel.facts.reversed(), id: \.id) { fact in
                                FactRowView(fact: fact)
                                    .onTapGesture {
                                        selectedFact = fact
                                        showingDetail = true
                                    }
                            }
                        }
                        .listStyle(PlainListStyle())
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("")
            .navigationBarHidden(true)
            .onAppear {
                viewModel.loadFacts()
            }
            .alert("Помилка", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .sheet(item: $selectedFact) { fact in
                            DetailView(fact: fact)
                        }
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                       to: nil, from: nil, for: nil)
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

//#Preview {
//    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
//}
