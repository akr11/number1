//
//  DetailView.swift
//  number1
//
//  Created by andriy kruglyanko on 11.09.2025.
//

import SwiftUI

struct DetailView: View {
    let fact: NumberFact
    @Environment(\.presentationMode) var presentationMode

        var body: some View {
            NavigationView {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .center, spacing: 10) {
                            Text("Число")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            Text("\(fact.number)")
                                .font(.system(size: 60, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Цікавий факт")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Text(fact.text)
                                .font(.body)
                                .foregroundColor(.primary)
                                .lineSpacing(4)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)

                        HStack {
                            Text("Дата запиту:")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Text(fact.date, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Text(fact.date, style: .time)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)

                        Spacer()
                    }
                    .padding()
                }
                .navigationTitle("Деталі факту")
                .navigationBarTitleDisplayMode(.large)
                .navigationBarItems(
                    leading: Button("Закрити") {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
}
