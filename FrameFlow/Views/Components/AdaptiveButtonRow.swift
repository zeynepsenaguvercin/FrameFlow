import SwiftUI

/// Yan yana duran eylem düğmeleri; kullanıcı yazı boyutunu büyüttüyse alt alta dizilir.
///
/// `AnyLayout`, aynı içeriği koşula göre `HStackLayout` ya da `VStackLayout` ile yerleştirir.
/// `if/else` ile iki ayrı yığın kurmaktan farkı: düğmeler aynı kimlikle kalır, yerleşim
/// değişince durumları sıfırlanmaz ve geçiş animasyonla olur.
/// Varsayılan yazı boyutunda iPhone SE gibi dar ekranlarda metin tek satırda kalır,
/// sığmazsa en fazla %20 küçülür.
struct AdaptiveButtonRow<Content: View>: View {
    private let spacing: CGFloat
    private let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(spacing: CGFloat = 10, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        let layout = dynamicTypeSize > .large
            ? AnyLayout(VStackLayout(spacing: spacing))
            : AnyLayout(HStackLayout(spacing: spacing))

        layout { content }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }
}
