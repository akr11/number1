//
//  FactRowView.swift
//  number1
//
//  Created by andriy kruglyanko on 11.09.2025.
//

import SwiftUI

struct FactRowView: View {
    let fact: NumberFact

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Число: \(fact.number)")
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(fact.text)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 4)
    }
}
