//
//  ThumbnailView.swift
//  FrameFlow
//

import SwiftUI

/// Diskteki küçük resmi arka planda yükleyip gösterir; yoksa video ikonu gösterir.
struct ThumbnailView: View {
    let fileName: String?
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.quaternary)

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "video")
                    .foregroundStyle(.secondary)
            }
        }
        // `task(id:)`: view ekrana gelince çalışır, `fileName` değişince yeniden çalışır,
        // view ekrandan kalkınca otomatik iptal edilir.
        .task(id: fileName) {
            image = nil
            guard let fileName else { return }
            image = await VideoStorageService.shared.loadThumbnail(named: fileName)
        }
    }
}
