//
//  SkillStatus+UI.swift
//  FrameFlow
//

import SwiftUI

/// Renk bir arayüz kararıdır; modeli SwiftUI'dan bağımsız tutmak için ayrı uzantıda.
extension SkillStatus {
    /// Seviye renkleri ana renkten (indigo) bağımsız ve kendi aralarında net ayrışıyor:
    /// başlangıç turuncu, ilerleme mavi, ustalık yeşil.
    var tint: Color {
        switch self {
        case .learning: .orange
        case .improving: .blue
        case .mastered: .green
        }
    }
}

/// Seviyeyi gösteren küçük renkli etiket ("Geliştiriliyor").
struct StatusChip: View {
    let status: SkillStatus

    var body: some View {
        Text(status.title)
            .font(.caption.weight(.medium))
            .foregroundStyle(status.tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(status.tint.opacity(0.15), in: Capsule())
            .fixedSize()
    }
}
