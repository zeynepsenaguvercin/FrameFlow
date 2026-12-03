//
//  AppLanguageOption.swift
//  FrameFlow
//

import Foundation

/// Kullanıcının uygulama içinden seçtiği dil.
///
/// iOS, bir uygulamanın dilini `AppleLanguages` tercihine bakarak seçer. Bu anahtarı
/// uygulamanın kendi `UserDefaults`'una yazınca, uygulama bir sonraki açılışta o dille
/// başlar. iOS Ayarlar → FrameFlow → Dil seçeneği de arka planda aynı anahtarı kullanır.
enum AppLanguageOption: String, CaseIterable, Identifiable {
    case system
    case turkish = "tr"
    case english = "en"

    /// Seçimin kendisini sakladığımız anahtar (`AppleLanguages` sistem listesiyle
    /// birleştiği için ondan geri okuyamıyoruz).
    static let storageKey = "languageOverride"
    private static let appleLanguagesKey = "AppleLanguages"

    var id: String { rawValue }

    /// Dil adları her zaman kendi dilinde gösterilir ("English" Türkçe arayüzde de "English").
    /// "Sistem" ise arayüz diliyle çevrilir.
    var isSystem: Bool { self == .system }

    var nativeName: String {
        switch self {
        case .system: ""
        case .turkish: "Türkçe"
        case .english: "English"
        }
    }

    /// Seçimi iOS'un okuyacağı yere yazar. Etkisi bir sonraki açılışta görülür.
    func apply(to defaults: UserDefaults = .standard) {
        switch self {
        case .system:
            defaults.removeObject(forKey: Self.appleLanguagesKey)
        case .turkish, .english:
            defaults.set([rawValue], forKey: Self.appleLanguagesKey)
        }
    }
}
