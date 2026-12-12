//
//  EntryEditorViewModel.swift
//  FrameFlow
//

import Foundation
import PhotosUI
import SwiftData
import SwiftUI

/// Deneme düzenleyicinin neden açıldığı.
enum EntryEditorRequest: Identifiable {
    /// Galeriden yeni seçilen video ile yeni deneme.
    case new(skill: Skill, item: PhotosPickerItem)
    /// Mevcut denemenin anını / puanını / notunu düzenleme.
    case edit(PracticeEntry)

    var id: String {
        switch self {
        case .new(let skill, _): "new-\(skill.id.uuidString)"
        case .edit(let entry): "edit-\(entry.id.uuidString)"
        }
    }
}

/// Yeni deneme ekleme / düzenleme akışı: video hazırlama → anı seçme → puan ve not.
@Observable
final class EntryEditorViewModel {
    enum Step {
        case importing
        case failed(String)
        case marking
        case details
    }

    let request: EntryEditorRequest
    var step: Step

    private(set) var player: PlayerController?
    private(set) var videoFileName = ""
    private(set) var thumbnailFileName: String?
    private(set) var duration: Double = 0

    // İşaretler (saniye). Hepsi isteğe bağlı.
    private(set) var keyMoment: Double?
    private(set) var trimStart: Double?
    private(set) var trimEnd: Double?

    // Değerlendirme.
    var date = Date.now
    var rating = 3
    var note = ""

    private(set) var isSaving = false

    @ObservationIgnored private var originalKeyMoment: Double?
    @ObservationIgnored private var isCancelled = false
    @ObservationIgnored private var didSave = false
    @ObservationIgnored private let storage: VideoStorageService

    init(request: EntryEditorRequest, storage: VideoStorageService = .shared) {
        self.request = request
        self.storage = storage

        switch request {
        case .new:
            step = .importing
        case .edit(let entry):
            step = .marking
            videoFileName = entry.videoFileName
            thumbnailFileName = entry.thumbnailFileName
            duration = entry.duration
            keyMoment = entry.keyMomentSeconds
            originalKeyMoment = entry.keyMomentSeconds
            trimStart = entry.trimStart
            trimEnd = entry.trimEnd
            date = entry.date
            rating = entry.rating
            note = entry.note
        }
    }

    var isNew: Bool {
        if case .new = request { return true }
        return false
    }

    var isOnDetailsStep: Bool {
        if case .details = step { return true }
        return false
    }

    var title: String {
        switch step {
        case .importing, .failed: String(localized: "Yeni deneme")
        case .marking: String(localized: "Pozun anı")
        case .details: isNew ? String(localized: "Yeni deneme") : String(localized: "Denemeyi düzenle")
        }
    }

    // MARK: - Başlatma

    /// Ekran açılınca çağrılır: yeni denemede videoyu içe aktarır, düzenlemede oynatıcıyı kurar.
    func start() async {
        guard player == nil else { return }

        switch request {
        case .edit:
            makePlayer()

        case .new(_, let item):
            do {
                guard let movie = try await item.loadTransferable(type: PickedMovie.self) else {
                    step = .failed(String(localized: "Seçilen video okunamadı."))
                    return
                }
                let imported = try await storage.importVideo(movingFrom: movie.url)

                // Kullanıcı biz beklerken "Vazgeç"e bastıysa, diske yazılanları geri al.
                if isCancelled {
                    storage.deleteFiles(videoFileName: imported.videoFileName, thumbnailFileName: imported.thumbnailFileName)
                    return
                }

                videoFileName = imported.videoFileName
                thumbnailFileName = imported.thumbnailFileName
                duration = imported.duration
                makePlayer()
                step = .marking
            } catch {
                step = .failed(error.localizedDescription)
            }
        }
    }

    private func makePlayer() {
        let controller = PlayerController(url: storage.videoURL(for: videoFileName), duration: duration)
        player = controller
        // Düzenlemede doğrudan işaretli ana git.
        if let keyMoment {
            controller.seek(to: keyMoment)
        }
    }

    // MARK: - İşaretleme

    var hasMarks: Bool { keyMoment != nil || trimStart != nil || trimEnd != nil }

    /// Pozun anı, kırpma aralığının içinde olmalı; dışında kalırsa aralığı genişletiriz.
    func markKeyMoment() {
        guard let time = player?.currentTime else { return }
        keyMoment = time
        if let start = trimStart, time < start { trimStart = nil }
        if let end = trimEnd, time > end { trimEnd = nil }
    }

    func markTrimStart() {
        guard let time = player?.currentTime else { return }
        if let end = trimEnd, time >= end { trimEnd = nil }
        if let moment = keyMoment, moment < time { keyMoment = nil }
        trimStart = time
    }

    func markTrimEnd() {
        guard let time = player?.currentTime else { return }
        if let start = trimStart, time <= start { trimStart = nil }
        if let moment = keyMoment, moment > time { keyMoment = nil }
        trimEnd = time
    }

    func clearMarks() {
        keyMoment = nil
        trimStart = nil
        trimEnd = nil
    }

    func goToDetails() {
        player?.pause()
        step = .details
    }

    func goToMarking() {
        step = .marking
    }

    // MARK: - Kaydet / Vazgeç

    func save(in context: ModelContext) async {
        isSaving = true
        defer { isSaving = false }

        // Pozun anı değiştiyse, küçük resmi o andan yeniden üret: liste o pozu göstersin.
        var finalThumbnail = thumbnailFileName
        if keyMoment != originalKeyMoment, let keyMoment,
           let generated = try? await storage.makeThumbnail(forVideo: videoFileName, at: keyMoment) {
            if let old = thumbnailFileName {
                storage.deleteThumbnail(named: old)
            }
            finalThumbnail = generated
        }

        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        switch request {
        case .new(let skill, _):
            let entry = PracticeEntry(
                date: date,
                rating: rating,
                note: trimmedNote,
                videoFileName: videoFileName,
                thumbnailFileName: finalThumbnail,
                duration: duration,
                keyMomentSeconds: keyMoment,
                trimStart: trimStart,
                trimEnd: trimEnd
            )
            context.insert(entry)
            entry.skill = skill

        case .edit(let entry):
            entry.date = date
            entry.rating = rating
            entry.note = trimmedNote
            entry.thumbnailFileName = finalThumbnail
            entry.keyMomentSeconds = keyMoment
            entry.trimStart = trimStart
            entry.trimEnd = trimEnd
        }

        player?.teardown()

        // Autosave'i beklemeden diske yaz: kullanıcı hemen uygulamayı kapatsa da deneme kalır.
        guard context.saveNow("Deneme") else {
            // Kayıt olmadıysa yeni denemenin kopyalanan dosyaları sahipsiz kalmasın.
            if isNew {
                storage.deleteFiles(videoFileName: videoFileName, thumbnailFileName: finalThumbnail)
            }
            return
        }
        didSave = true
    }

    /// Yeni denemeden vazgeçilirse diske kopyalanan video ve küçük resim silinir.
    func cancel() {
        isCancelled = true
        player?.teardown()
        if isNew, !didSave, !videoFileName.isEmpty {
            storage.deleteFiles(videoFileName: videoFileName, thumbnailFileName: thumbnailFileName)
        }
    }
}
