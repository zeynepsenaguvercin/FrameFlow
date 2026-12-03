//
//  SkillStatus.swift
//  FrameFlow
//

import Foundation

/// Bir hareketin ilerleme seviyesi.
///
/// `String` ham değer (raw value) kullanıyoruz çünkü SwiftData'da bu enum'u
/// doğrudan değil, ham değeri üzerinden (`Skill.statusRaw`) saklıyoruz.
/// Ham değerler kalıcı veridir: bir kez yayınlandıktan sonra değiştirilmemeli,
/// yoksa eski kayıtlar okunamaz. Ekranda görünen metin ise `title`'dan gelir
/// ve istediğimiz zaman değişebilir.
nonisolated enum SkillStatus: String, CaseIterable, Identifiable, Sendable {
    case learning
    case improving
    case mastered

    var id: String { rawValue }

    var title: String {
        switch self {
        case .learning: String(localized: "Öğreniliyor")
        case .improving: String(localized: "Geliştiriliyor")
        case .mastered: String(localized: "Ustalaşıldı")
        }
    }

    var systemImage: String {
        switch self {
        case .learning: "leaf"
        case .improving: "chart.line.uptrend.xyaxis"
        case .mastered: "star.fill"
        }
    }
}
