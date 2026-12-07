//
//  DisciplineCardView.swift
//  FrameFlow
//

import SwiftUI

/// "Branşlarım"daki büyük branş kartı: başlık satırı + son denemelerin küçük resimleri.
///
/// Ekranın üstünde gradyan yok; rengi her branş kendi taşıyor (ikon ve kartın köşesindeki
/// hafif parıltı). Böylece renkler birbiriyle yarışmıyor ve göz yorulmuyor.
struct DisciplineCardView: View {
    let discipline: Discipline
    let summary: DisciplineCardSummary

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if summary.recentEntries.isEmpty {
                Text("İlk hareketini seç ve bir deneme ekle.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                thumbnails
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .topLeading) { glow }
        // Parıltı kartın dışına taşmasın: önce kart şekline kırp, sonra camı arkaya koy.
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .glassCard(cornerRadius: 24)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var header: some View {
        HStack(spacing: 12) {
            DisciplineIcon(symbolName: discipline.symbolName, tint: discipline.tint, size: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(discipline.displayName)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                Text(summary.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)

            Spacer(minLength: 8)

            if let last = summary.lastPracticeText {
                Text(last)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private var thumbnails: some View {
        HStack(spacing: 6) {
            ForEach(summary.recentEntries) { entry in
                ThumbnailView(fileName: entry.thumbnailFileName)
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            if summary.hiddenEntryCount > 0 {
                Text(verbatim: "+\(summary.hiddenEntryCount)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 52, height: 52)
                    .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(summary.entryCount) deneme"))
    }

    /// Kartın sol üstünde branş renginde yumuşak bir ışık: kartı renklendirir ama bağırmaz.
    private var glow: some View {
        RadialGradient(
            colors: [discipline.tint.opacity(colorScheme == .dark ? 0.35 : 0.22), .clear],
            center: .center,
            startRadius: 0,
            endRadius: 130
        )
        .frame(width: 260, height: 220)
        .offset(x: -70, y: -90)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
