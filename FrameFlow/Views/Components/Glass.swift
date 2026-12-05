//
//  Glass.swift
//  FrameFlow
//

import SwiftUI

/// Liquid Glass yüzeyleri: iOS 26+ Apple'ın gerçek cam efekti, daha eski sürümlerde
/// en yakın karşılığı (buzlu cam malzemesi + ince kenar ışığı).
///
/// `if #available` neden burada? Projenin minimum sürümü iOS 17; `.glassEffect()` ise
/// iOS 26 ile geldi. Kontrolü tek bir yerde toplayınca ekranlar sürüm farkını hiç bilmiyor.
extension View {
    /// Kartı cam bir yüzeye çevirir; arkasındaki gradyan içinden görünür.
    func glassCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }

    /// Düğmeyi cam stile çevirir. `prominent`: ana eylem (renkli cam).
    func glassButton(prominent: Bool) -> some View {
        modifier(GlassButtonModifier(prominent: prominent))
    }

    /// Kaydırılan içeriğin üst ve alt kenarda kademeli olarak bulanıklaşması
    /// (progressive blur). Bir `ScrollView`'a uygulanır.
    func progressiveEdgeBlur() -> some View {
        modifier(ProgressiveEdgeBlurModifier())
    }
}

private struct ProgressiveEdgeBlurModifier: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // Sistemin kendi kenar efekti: gezinme çubuğunun ve sekme çubuğunun altına
            // kayan içerik, kenara yaklaştıkça artan bir bulanıklıkla kaybolur.
            content.scrollEdgeEffectStyle(.soft, for: [.top, .bottom])
        } else {
            // Eski sürümlerde taklit: buzlu cam katmanı, kenarda tam, içeriğe doğru
            // sıfıra inen bir maskeyle. Dokunuşları engellemesin diye hit testing kapalı.
            content
                .overlay(alignment: .top) { EdgeBlur(edge: .top).frame(height: 110) }
                .overlay(alignment: .bottom) { EdgeBlur(edge: .bottom).frame(height: 90) }
        }
    }
}

private struct EdgeBlur: View {
    let edge: VerticalEdge

    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .mask(
                LinearGradient(
                    colors: [.black, .black.opacity(0.6), .clear],
                    startPoint: edge == .top ? .top : .bottom,
                    endPoint: edge == .top ? .bottom : .top
                )
            )
            .ignoresSafeArea(edges: edge == .top ? .top : .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

private struct GlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                // Üst kenardaki ince ışık: camın kalınlığı hissini veriyor.
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.45), .white.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.75
                    )
                )
        }
    }
}

private struct GlassButtonModifier: ViewModifier {
    let prominent: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            if prominent {
                content.buttonStyle(.glassProminent)
            } else {
                content.buttonStyle(.glass)
            }
        } else {
            if prominent {
                content.buttonStyle(.borderedProminent)
            } else {
                content.buttonStyle(.bordered)
            }
        }
    }
}
