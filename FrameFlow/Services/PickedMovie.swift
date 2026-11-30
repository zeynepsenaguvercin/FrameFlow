//
//  PickedMovie.swift
//  FrameFlow
//

import CoreTransferable
import UniformTypeIdentifiers

/// PhotosPicker'dan seçilen videonun geçici kopyası.
///
/// `Transferable`, sistemin bir içeriği uygulamaya nasıl teslim edeceğini tanımlar.
/// Sistem videoyu bize geçici bir dosya olarak verir ve bu dosya `importing`
/// kapanışı bittiği anda silinebilir. Bu yüzden onu hemen kendi geçici klasörümüze
/// kopyalıyoruz; kalıcı klasöre taşıma işini sonra `VideoStorageService` yapar.
nonisolated struct PickedMovie: Transferable, Sendable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .movie) { received in
            let fileExtension = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let destination = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).\(fileExtension)")
            try FileManager.default.copyItem(at: received.file, to: destination)
            return PickedMovie(url: destination)
        }
    }
}
