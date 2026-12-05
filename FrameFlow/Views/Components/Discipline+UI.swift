//
//  Discipline+UI.swift
//  FrameFlow
//

import SwiftUI

/// Her hazır branşın kendi rengi. Kullanıcı hangi branşta olduğunu renkten tanır.
///
/// Renk bir veri değil arayüz kararı olduğu için modelde (veritabanında) değil, burada.
/// Anahtar `presetKey` üzerinden eşleşiyor; kullanıcının kendi branşı ana rengi (indigo) alır.
extension Discipline {
    var tint: Color {
        Self.tints[presetKey ?? ""] ?? .accentColor
    }

    private static let tints: [String: Color] = [
        "yoga": Color(red: 0.17, green: 0.65, blue: 0.56),        // yeşilimsi turkuaz
        "pilates": Color(red: 0.94, green: 0.48, blue: 0.42),     // mercan
        "iceSkating": Color(red: 0.18, green: 0.62, blue: 0.85),  // buz mavisi
        "flexibility": Color(red: 0.94, green: 0.54, blue: 0.14), // turuncu
        "dance": Color(red: 0.80, green: 0.30, blue: 0.62),       // böğürtlen
        "calisthenics": Color(red: 0.85, green: 0.56, blue: 0.02),// kehribar
        "gymnastics": Color(red: 0.25, green: 0.64, blue: 0.30),  // yeşil
        "poleAerial": Color(red: 0.62, green: 0.45, blue: 0.30),  // bronz
    ]
}

/// Branş ikonu: renkli yuvarlatılmış kare içinde SF Symbol.
struct DisciplineIcon: View {
    let symbolName: String
    let tint: Color
    var size: CGFloat = 48

    var body: some View {
        Image(systemName: symbolName)
            .font(.system(size: size * 0.46))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
    }
}
