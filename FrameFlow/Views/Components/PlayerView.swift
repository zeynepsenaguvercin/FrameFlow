//
//  PlayerView.swift
//  FrameFlow
//

import AVFoundation
import SwiftUI

/// `AVPlayer`'ı kontrolsüz, saf görüntü olarak gösterir.
///
/// SwiftUI'ın hazır `VideoPlayer`'ı kendi düğmelerini getirir ve üst üste bindirme
/// (Ghost modu) için uygun değildir. Bu yüzden UIKit'in `AVPlayerLayer`'ını
/// `UIViewRepresentable` ile SwiftUI'a taşıyoruz; kontrolleri kendimiz çiziyoruz.
struct PlayerView: UIViewRepresentable {
    let player: AVPlayer
    /// Ghost modunda üstteki katmanın siyah kenar boşlukları alttakini örtmesin diye şeffaf.
    var isTransparent = false

    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        view.backgroundColor = isTransparent ? .clear : .black
        return view
    }

    func updateUIView(_ uiView: PlayerUIView, context: Context) {
        if uiView.playerLayer.player !== player {
            uiView.playerLayer.player = player
        }
    }
}

/// Katmanı doğrudan `AVPlayerLayer` olan bir UIView; boyutu değişince video da uyum sağlar.
final class PlayerUIView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }

    var playerLayer: AVPlayerLayer {
        // `layerClass` sayesinde bu dönüşüm her zaman başarılıdır.
        layer as! AVPlayerLayer
    }
}
