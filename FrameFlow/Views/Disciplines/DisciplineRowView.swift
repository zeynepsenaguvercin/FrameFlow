//
//  DisciplineRowView.swift
//  FrameFlow
//

import SwiftUI

/// Ana sayfada tek bir branş satırı.
struct DisciplineRowView: View {
    let discipline: Discipline
    let summary: String

    var body: some View {
        HStack(spacing: 14) {
            DisciplineIcon(symbolName: discipline.symbolName, tint: discipline.tint)

            VStack(alignment: .leading, spacing: 4) {
                Text(discipline.displayName)
                    .font(.headline)
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}
