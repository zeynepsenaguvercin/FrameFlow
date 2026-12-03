//
//  SettingsViewModel.swift
//  FrameFlow
//

import Foundation

/// Ayarlar ekranının verileri: depolama kullanımı ve sürüm.
@Observable
final class SettingsViewModel {
    private(set) var storageText = String(localized: "Hesaplanıyor…")

    private let storage: VideoStorageService

    init(storage: VideoStorageService = .shared) {
        self.storage = storage
    }

    /// Ekran her göründüğünde yeniden hesaplanır (denemeler eklenip silinmiş olabilir).
    func loadStorageUsage() async {
        let usage = await storage.storageUsage()
        let size = usage.bytes.formatted(.byteCount(style: .file))
        // Çoğul ekler dile göre değişir ("1 video" / "2 videos"): sayılı kısmı ayrı çeviriyoruz.
        let videos = String(localized: "\(usage.videoCount) video")
        storageText = "\(videos) · \(size)"
    }

    /// Uygulamanın o an kullandığı dilin kendi dilindeki adı, örn. "Türkçe" / "English".
    var languageName: String {
        let code = Bundle.main.preferredLocalizations.first ?? "tr"
        let locale = Locale(identifier: code)
        return locale.localizedString(forLanguageCode: code)?.capitalized(with: locale) ?? code
    }

    /// Info.plist'teki sürüm ve derleme numarası, örn. "1.0 (1)".
    var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
