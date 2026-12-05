//
//  AnimatedGradientHeader.swift
//  FrameFlow
//

import SwiftUI

/// Ekranın üst kısmında yavaşça süzülen, birbirine karışan renk bulutları.
///
/// Nasıl çalışıyor?
/// - `TimelineView(.animation)`: SwiftUI'a "her karede beni yeniden çiz" der ve o anın
///   zamanını verir. Bulutların konumu ve boyutu bu zamandan `sin`/`cos` ile hesaplanır;
///   böylece `@State` ya da zamanlayıcı tutmadan pürüzsüz, sonsuz bir hareket elde ederiz.
/// - Bulutlar `.blendMode(.screen)` ile koyu modda ışık gibi birbirinin içinde parlar,
///   açık modda `.multiply` ile pastel kalır. `.drawingGroup()` hepsini tek bir Metal
///   katmanında birleştirir: karışım doğru çalışır ve çizim hızlanır.
/// - "Hareketi Azalt" açıksa animasyon durur, renkler sabit kalır.
struct AnimatedGradientHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Blob {
        let color: Color
        let size: CGFloat
        /// Ekrana göre merkez (0–1).
        let anchor: UnitPoint
        /// Merkez etrafında ne kadar dolaşacağı (pt).
        let travel: CGSize
        /// Dönüş hızı (radyan / saniye) ve başlangıç açısı.
        let speed: Double
        let phase: Double
    }

    private var isDark: Bool { colorScheme == .dark }

    private var blobs: [Blob] {
        let violet = isDark ? Color(red: 0.69, green: 0.42, blue: 1.0) : Color(red: 0.78, green: 0.42, blue: 0.98)
        let teal = isDark ? Color(red: 0.10, green: 0.76, blue: 0.63) : Color(red: 0.17, green: 0.65, blue: 0.56)
        let coral = isDark ? Color(red: 1.0, green: 0.48, blue: 0.40) : Color(red: 0.93, green: 0.42, blue: 0.34)
        return [
            Blob(color: .accentColor, size: 300, anchor: UnitPoint(x: 0.15, y: 0.1), travel: CGSize(width: 60, height: 35), speed: 0.39, phase: 0),
            Blob(color: violet, size: 280, anchor: UnitPoint(x: 0.78, y: 0.0), travel: CGSize(width: 70, height: 40), speed: 0.30, phase: 2.1),
            Blob(color: teal, size: 240, anchor: UnitPoint(x: 0.35, y: 0.65), travel: CGSize(width: 80, height: 30), speed: 0.35, phase: 4.0),
            Blob(color: coral, size: 230, anchor: UnitPoint(x: 0.85, y: 0.55), travel: CGSize(width: 60, height: 40), speed: 0.26, phase: 1.2),
        ]
    }

    var body: some View {
        // Saniyede 30 kare yeterli: bulutlar yavaş hareket ediyor, pil tasarrufu sağlıyor.
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { context in
            let time = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            GeometryReader { proxy in
                ZStack {
                    clouds(time: time, in: proxy.size)
                    sheen(time: time, size: proxy.size)
                }
            }
        }
        .opacity(isDark ? 0.9 : 0.55)
        // Alta doğru yumuşakça kaybolsun: içerikle arasında sert bir çizgi olmasın.
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0),
                    .init(color: .black, location: 0.45),
                    .init(color: .clear, location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func clouds(time: Double, in size: CGSize) -> some View {
        ZStack {
            ForEach(blobs.indices, id: \.self) { index in
                let blob = blobs[index]
                let angle = time * blob.speed + blob.phase
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [blob.color, blob.color.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: blob.size / 2
                        )
                    )
                    .frame(width: blob.size, height: blob.size)
                    .scaleEffect(1 + 0.12 * sin(angle * 1.4))
                    .position(
                        x: size.width * blob.anchor.x + blob.travel.width * cos(angle),
                        y: size.height * blob.anchor.y + blob.travel.height * sin(angle * 1.3)
                    )
                    .blendMode(isDark ? .screen : .multiply)
            }
        }
        .frame(width: size.width, height: size.height)
        .drawingGroup()
        .blur(radius: 30)
    }

    /// Bulutların üstünden 9 saniyede bir geçen ince, çapraz parlama.
    ///
    /// Şerit döndürülünce dikdörtgenin üst/alt kenarları köşegen sert çizgiler olarak
    /// görünüyordu. Çözüm: şeridi ekrandan çok daha uzun yapıp uçlarını görüş alanı
    /// dışına itmek, kalan kenarları da `blur` ile yumuşatmak.
    private func sheen(time: Double, size: CGSize) -> some View {
        let cycle = 9.0
        let progress = (time.truncatingRemainder(dividingBy: cycle)) / cycle   // 0 → 1
        let x = -size.width + progress * size.width * 3
        return LinearGradient(
            colors: [.clear, .white.opacity(isDark ? 0.14 : 0.5), .clear],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: size.width * 0.6, height: max(size.height, size.width) * 3)
        .rotationEffect(.degrees(25))
        .blur(radius: 24)
        .offset(x: x)
        .frame(width: size.width, height: size.height)
        .blendMode(.plusLighter)
    }
}

#Preview {
    VStack {
        AnimatedGradientHeader().frame(height: 260)
        Spacer()
    }
    .background(Color(.systemGroupedBackground))
}
