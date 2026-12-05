//
//  SkillRowView.swift
//  FrameFlow
//

import SwiftUI

/// Listede tek bir hareket satırı.
///
/// İki görünümü var: denemesi olan harekette son denemenin küçük resmi, özet ve seviye
/// etiketi; henüz başlanmamış harekette sadece küçük branş ikonu ve ad. Böylece 15
/// hareketin 13'ü boşken ekran aynı gri kutularla dolmuyor.
struct SkillRowView: View {
    let skill: Skill

    private var lastEntry: PracticeEntry? { skill.sortedEntries.last }
    private var tint: Color { skill.discipline?.tint ?? .accentColor }

    var body: some View {
        if let lastEntry {
            startedRow(lastEntry: lastEntry)
        } else {
            notStartedRow
        }
    }

    private func startedRow(lastEntry: PracticeEntry) -> some View {
        HStack(spacing: 12) {
            ThumbnailView(fileName: lastEntry.thumbnailFileName)
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            // Etiket sağda dursaydı uzun hareket adlarını iki satıra sıkıştırırdı;
            // adın altında durunca satır tam genişliği kullanıyor.
            VStack(alignment: .leading, spacing: 4) {
                Text(skill.displayName)
                    .font(.headline)
                Text(summary(lastEntry: lastEntry))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                StatusChip(status: skill.status)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }

    private var notStartedRow: some View {
        HStack(spacing: 12) {
            DisciplineIcon(
                symbolName: skill.discipline?.symbolName ?? DisciplinePreset.customSymbolName,
                tint: tint,
                size: 32
            )
            Text(skill.displayName)
            Spacer(minLength: 8)
            // Kullanıcı denemeden önce seviyeyi elle değiştirdiyse onu da göster.
            if skill.status != .learning {
                StatusChip(status: skill.status)
            }
        }
        .padding(.vertical, 2)
    }

    private func summary(lastEntry: PracticeEntry) -> String {
        let date = lastEntry.date.formatted(.dateTime.day().month(.abbreviated))
        let attempts = String(localized: "\(skill.entries.count) deneme")
        let last = String(localized: "son \(date)")
        return "\(attempts) · \(last)"
    }
}
