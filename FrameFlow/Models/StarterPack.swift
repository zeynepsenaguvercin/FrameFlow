//
//  StarterPack.swift
//  FrameFlow
//

import Foundation

/// Bir branşa tek dokunuşla eklenebilen hazır hareket listesi.
nonisolated struct StarterPack: Sendable {
    struct Move: Sendable {
        let name: String
        let targetNote: String
    }

    let moves: [Move]
}

// Uzantılar tipin `nonisolated` işaretini miras almaz; projede varsayılan MainActor
// olduğu için burada da açıkça belirtiyoruz.
nonisolated extension StarterPack {
    static let yoga = StarterPack(
        moves: [
            Move(name: "Aşağı Bakan Köpek", targetNote: "Sırt düz, topuklar yere doğru uzansın."),
            Move(name: "Savaşçı II", targetNote: "Ön diz bileğin üstünde, kollar yere paralel."),
            Move(name: "Üçgen Duruşu", targetNote: "İki bacak düz, gövde yana doğru uzasın."),
            Move(name: "Ağaç Duruşu", targetNote: "Kalçalar düz, denge ekseni sabit."),
            Move(name: "Karga Duruşu", targetNote: "Dizler üst kollara yaslı, bakış ileride."),
            Move(name: "Baş Duruşu", targetNote: "Ağırlık önkollarda, bel düz."),
            Move(name: "Tekerlek Duruşu", targetNote: "Kollar düz, göğüs açık."),
            Move(name: "Spagat", targetNote: "Kalça öne dönük, arka bacak düz."),
        ]
    )
}
