//
//  VideoStorageService.swift
//  FrameFlow
//

import AVFoundation
import UIKit

/// İçe aktarılan bir videonun diske yazıldıktan sonraki bilgileri.
nonisolated struct ImportedVideo: Sendable {
    let videoFileName: String
    let thumbnailFileName: String?
    let duration: Double
}

/// Bir denemenin diskteki dosya adları.
///
/// `@Model` nesneleri ana iş parçacığına bağlıdır ve iş parçacıkları arasında
/// güvenle taşınamaz. Silme gibi işler için sadece bu basit, `Sendable` kopyayı veririz.
nonisolated struct StoredVideoFiles: Sendable {
    let videoFileName: String
    let thumbnailFileName: String?
}

/// Uygulamanın videolar için kullandığı disk alanı.
nonisolated struct StorageUsage: Sendable {
    let bytes: Int64
    let videoCount: Int
}

nonisolated enum VideoStorageError: LocalizedError {
    case invalidDuration

    var errorDescription: String? {
        switch self {
        case .invalidDuration: String(localized: "Video süresi okunamadı.")
        }
    }
}

/// Video ve küçük resim dosyalarını `Documents/` altında yönetir.
///
/// Dosya düzeni:
/// - `Documents/Videos/<UUID>.mov`
/// - `Documents/Thumbnails/<UUID>.jpg`
///
/// Proje varsayılan olarak her şeyi ana iş parçacığında (MainActor) çalıştırır.
/// Bu servis `nonisolated` işaretli; ağır işler (kopyalama, kare çıkarma)
/// `@concurrent` ile arka planda çalışır ve arayüzü dondurmaz.
nonisolated struct VideoStorageService: Sendable {
    static let shared = VideoStorageService()

    private var fileManager: FileManager { .default }

    var videosDirectory: URL {
        URL.documentsDirectory.appending(path: "Videos", directoryHint: .isDirectory)
    }

    var thumbnailsDirectory: URL {
        URL.documentsDirectory.appending(path: "Thumbnails", directoryHint: .isDirectory)
    }

    // MARK: - URL oluşturma

    /// Saklanan dosya adından her seferinde güncel tam yolu üretir.
    func videoURL(for fileName: String) -> URL {
        videosDirectory.appending(path: fileName)
    }

    func thumbnailURL(for fileName: String) -> URL {
        thumbnailsDirectory.appending(path: fileName)
    }

    // MARK: - İçe aktarma

    /// Geçici konumdaki bir videoyu uygulamanın kalıcı klasörüne **taşır**,
    /// süresini okur ve bir küçük resim üretir.
    /// Taşıma (move) aynı disk üzerinde anında olur; büyük bir videoyu ikinci kez kopyalamayız.
    @concurrent
    func importVideo(movingFrom sourceURL: URL) async throws -> ImportedVideo {
        try createDirectoriesIfNeeded()

        let fileExtension = sourceURL.pathExtension.isEmpty ? "mov" : sourceURL.pathExtension
        let fileName = "\(UUID().uuidString).\(fileExtension.lowercased())"
        let destinationURL = videoURL(for: fileName)
        try fileManager.moveItem(at: sourceURL, to: destinationURL)

        do {
            let asset = AVURLAsset(url: destinationURL)
            let duration = try await asset.load(.duration).seconds
            guard duration.isFinite, duration > 0 else { throw VideoStorageError.invalidDuration }

            // Küçük resim üretilemezse içe aktarma yine de başarılı sayılır.
            let thumbnailFileName = try? await makeThumbnail(forVideo: fileName, at: min(1, duration / 2))

            return ImportedVideo(videoFileName: fileName, thumbnailFileName: thumbnailFileName, duration: duration)
        } catch {
            // Yarım kalan içe aktarmada diskte çöp dosya bırakma.
            try? fileManager.removeItem(at: destinationURL)
            throw error
        }
    }

    // MARK: - Küçük resim

    /// Videonun belirtilen anından bir JPEG küçük resim üretir ve dosya adını döner.
    /// Anahtar an değiştiğinde küçük resmi o andan yeniden üretmek için de kullanılır.
    @concurrent
    func makeThumbnail(forVideo videoFileName: String, at seconds: Double) async throws -> String {
        try createDirectoriesIfNeeded()

        let asset = AVURLAsset(url: videoURL(for: videoFileName))
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true   // Dikey çekilen videolar yan dönmesin.
        generator.maximumSize = CGSize(width: 400, height: 400)

        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        let (cgImage, _) = try await generator.image(at: time)

        guard let data = UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.7) else {
            throw CocoaError(.fileWriteUnknown)
        }
        let fileName = "\(UUID().uuidString).jpg"
        try data.write(to: thumbnailURL(for: fileName), options: .atomic)
        return fileName
    }

    /// Videonun ekranda göründüğü en/boy oranı (dönüş bilgisi dahil). Yatay > 1, dikey < 1.
    @concurrent
    func videoAspectRatio(forVideo fileName: String) async -> Double? {
        let asset = AVURLAsset(url: videoURL(for: fileName))
        guard let track = try? await asset.loadTracks(withMediaType: .video).first,
              let (size, transform) = try? await track.load(.naturalSize, .preferredTransform)
        else { return nil }
        // Telefonla dikey çekilen videolar yatay kaydedilip bir dönüş bilgisiyle saklanır.
        let displayed = size.applying(transform)
        let height = abs(displayed.height)
        guard height > 0 else { return nil }
        return abs(displayed.width) / height
    }

    /// Küçük resmi diskten arka planda okur.
    @concurrent
    func loadThumbnail(named fileName: String) async -> UIImage? {
        UIImage(contentsOfFile: thumbnailURL(for: fileName).path(percentEncoded: false))
    }

    // MARK: - Silme

    /// Bir denemeye ait video ve küçük resmi diskten siler.
    /// Dosya zaten yoksa sessizce geçer (silme işlemi tekrar çağrılabilir olmalı).
    func deleteFiles(videoFileName: String, thumbnailFileName: String?) {
        try? fileManager.removeItem(at: videoURL(for: videoFileName))
        if let thumbnailFileName {
            try? fileManager.removeItem(at: thumbnailURL(for: thumbnailFileName))
        }
    }

    /// Sadece küçük resmi siler (anahtar an değişip yenisi üretildiğinde).
    func deleteThumbnail(named fileName: String) {
        try? fileManager.removeItem(at: thumbnailURL(for: fileName))
    }

    /// Birden çok denemenin dosyalarını siler (hareket ya da branş silinirken).
    func deleteFiles(_ files: [StoredVideoFiles]) {
        for file in files {
            deleteFiles(videoFileName: file.videoFileName, thumbnailFileName: file.thumbnailFileName)
        }
    }

    // MARK: - Depolama

    /// Video ve küçük resim klasörlerinin toplam boyutu. Klasördeki dosyaları tek tek
    /// gezdiği için arka planda (`@concurrent`) çalışır.
    @concurrent
    func storageUsage() async -> StorageUsage {
        let videos = folderSize(videosDirectory)
        let thumbnails = folderSize(thumbnailsDirectory)
        return StorageUsage(bytes: videos.bytes + thumbnails.bytes, videoCount: videos.count)
    }

    private func folderSize(_ directory: URL) -> (bytes: Int64, count: Int) {
        guard let urls = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.fileSizeKey]
        ) else { return (0, 0) }

        let bytes = urls.reduce(Int64(0)) { total, url in
            total + Int64((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
        }
        return (bytes, urls.count)
    }

    // MARK: - Yardımcılar

    private func createDirectoriesIfNeeded() throws {
        try fileManager.createDirectory(at: videosDirectory, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: thumbnailsDirectory, withIntermediateDirectories: true)
    }
}
