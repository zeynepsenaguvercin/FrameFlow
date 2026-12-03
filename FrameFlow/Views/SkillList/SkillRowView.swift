//
//  SkillRowView.swift
//  FrameFlow
//

import SwiftUI

/// Listede tek bir hareket satırı: son denemenin küçük resmi, ad, özet ve seviye.
struct SkillRowView: View {
    let skill: Skill

    private var lastEntry: PracticeEntry? { skill.sortedEntries.last }

    var body: some View {
        HStack(spacing: 12) {
            ThumbnailView(fileName: lastEntry?.thumbnailFileName)
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(skill.displayName)
                    .font(.headline)
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Image(systemName: skill.status.systemImage)
                .foregroundStyle(skill.status.tint)
                .accessibilityLabel(skill.status.title)
        }
        .padding(.vertical, 4)
    }

    private var summary: String {
        guard let lastEntry else { return String(localized: "Henüz deneme yok") }
        let date = lastEntry.date.formatted(.dateTime.day().month(.abbreviated))
        let attempts = String(localized: "\(skill.entries.count) deneme")
        let last = String(localized: "son \(date)")
        return "\(attempts) · \(last)"
    }
}
