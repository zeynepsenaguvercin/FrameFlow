//
//  PhotoPrivacyNote.swift
//  FrameFlow
//

import SwiftUI

/// Galeri izni istenmediğini açıklayan kısa not.
///
/// `PhotosPicker` sistemin ayrı bir sürecinde çalışır; uygulama galeriyi göremez,
/// yalnızca kullanıcının seçtiği videoyu alır. Bu yüzden izin istemiyoruz,
/// ama kullanıcı "izinsiz mi giriyor?" diye düşünmesin diye bunu açıkça söylüyoruz.
struct PhotoPrivacyNote: View {
    var body: some View {
        Label {
            Text("Sadece seçtiğin video uygulamaya kopyalanır; galerinin geri kalanına erişilmez.")
        } icon: {
            Image(systemName: "lock.fill")
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    PhotoPrivacyNote()
        .padding()
}
