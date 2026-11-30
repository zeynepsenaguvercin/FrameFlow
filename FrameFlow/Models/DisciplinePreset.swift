//
//  DisciplinePreset.swift
//  FrameFlow
//

import Foundation

/// "Branş ekle" ekranında sunulan hazır branşlar.
/// Bu bir veritabanı modeli değil; seçildiğinde ondan bir `Discipline` oluşturulur.
nonisolated struct DisciplinePreset: Sendable, Identifiable {
    let name: String
    let symbolName: String
    /// Branş açıldığında "hazır hareketlerle başla" seçeneği sunulacak paket.
    let starterPack: StarterPack?

    var id: String { name }

    static let customSymbolName = "figure.mixed.cardio"

    static let all: [DisciplinePreset] = [
        DisciplinePreset(name: "Yoga", symbolName: "figure.yoga", starterPack: .yoga),
        DisciplinePreset(name: "Pilates", symbolName: "figure.pilates", starterPack: nil),
        DisciplinePreset(name: "Buz pateni", symbolName: "figure.ice.skating", starterPack: nil),
        DisciplinePreset(name: "Esneklik", symbolName: "figure.flexibility", starterPack: nil),
        DisciplinePreset(name: "Dans", symbolName: "figure.dance", starterPack: nil),
        DisciplinePreset(name: "Calisthenics", symbolName: "figure.strengthtraining.functional", starterPack: nil),
    ]

    /// Kullanıcının kendi yazdığı isimle bir branş.
    static func custom(named name: String) -> DisciplinePreset {
        DisciplinePreset(name: name, symbolName: customSymbolName, starterPack: nil)
    }

    /// İsmi eşleşen hazır branş (büyük/küçük harf duyarsız).
    static func matching(name: String) -> DisciplinePreset? {
        all.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }
}
