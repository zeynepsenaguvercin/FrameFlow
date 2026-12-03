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
            Image(systemName: discipline.symbolName)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 48, height: 48)
                .background(.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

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
