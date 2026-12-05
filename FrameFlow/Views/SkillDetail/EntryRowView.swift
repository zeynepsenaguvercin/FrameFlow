//
//  EntryRowView.swift
//  FrameFlow
//

import SwiftUI

/// Hareket detayında tek bir deneme satırı.
struct EntryRowView: View {
    let entry: PracticeEntry

    var body: some View {
        HStack(spacing: 12) {
            ThumbnailView(fileName: entry.thumbnailFileName)
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                // Aynı gün birden çok deneme olabilir; saat onları ayırt ettirir.
                Text(entry.date.formatted(.dateTime.day().month(.wide).year().hour().minute()))
                    .font(.headline)
                StarRatingView(rating: entry.rating, size: .caption)
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
