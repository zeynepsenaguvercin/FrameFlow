//
//  PracticeEntry.swift
//  FrameFlow
//

import Foundation
import SwiftData

/// Bir hareketin tek bir deneme kaydı (bir video + değerlendirme).
@Model
final class PracticeEntry {
    var id: UUID = UUID()
    var date: Date = Date.now
    /// 1–5 arası öz değerlendirme.
    var rating: Int = 3
    var note: String = ""

    /// Sadece dosya adı (örn. "3F2A….mov"). Tam yol asla saklanmaz,
    /// çünkü uygulamanın container yolu güncellemelerde değişebilir.
    var videoFileName: String = ""
    var thumbnailFileName: String?

    /// Süreler saniye cinsinden `Double`. AVFoundation'ın `CMTime` tipi
    /// SwiftData'da doğrudan saklanamaz; gerektiğinde `CMTime(seconds:…)` ile çeviririz.
    var duration: Double = 0
    /// Pozun tam oturduğu an. Karşılaştırmada iki video bu ana göre hizalanır.
    var keyMomentSeconds: Double?
    /// İsteğe bağlı kırpma aralığı. `nil` ise videonun başı / sonu kullanılır.
    var trimStart: Double?
    var trimEnd: Double?

    /// Ters ilişki: `Skill.entries` ile eşleşir.
    var skill: Skill?

    init(
        date: Date = .now,
        rating: Int = 3,
        note: String = "",
        videoFileName: String,
        thumbnailFileName: String? = nil,
        duration: Double,
        keyMomentSeconds: Double? = nil,
        trimStart: Double? = nil,
        trimEnd: Double? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.rating = rating
        self.note = note
        self.videoFileName = videoFileName
        self.thumbnailFileName = thumbnailFileName
        self.duration = duration
        self.keyMomentSeconds = keyMomentSeconds
        self.trimStart = trimStart
        self.trimEnd = trimEnd
    }

    /// Oynatılacak aralığın başı (kırpma yoksa 0).
    var effectiveStart: Double { trimStart ?? 0 }
    /// Oynatılacak aralığın sonu (kırpma yoksa videonun sonu).
    var effectiveEnd: Double { trimEnd ?? duration }
    /// Hizalama noktası (işaretlenmemişse kırpılan aralığın başı).
    var effectiveKeyMoment: Double { keyMomentSeconds ?? effectiveStart }

    /// Diskteki dosya adlarının, arka plan servisine güvenle verilebilen kopyası.
    var storedFiles: StoredVideoFiles {
        StoredVideoFiles(videoFileName: videoFileName, thumbnailFileName: thumbnailFileName)
    }
}
