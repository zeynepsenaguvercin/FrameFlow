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
        view.backgroundColor = isTransparent ? .clear : Self.letterboxColor
        return view
    }

    /// Videonun kenar boşluğu rengi. Açık modda klasik siyah; koyu modda siyah ekranla
    /// birleşip kutunun sınırı kaybolmasın diye çok koyu gri. `UIColor` kapanışı,
    /// görünüm değişince (açık/koyu) rengi kendiliğinden yeniden hesaplar.
    private static let letterboxColor = UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0.13, alpha: 1) : .black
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
