//
//  PrivacyInfoView.swift
//  FrameFlow
//

import SwiftUI

/// Gizlilik açıklaması: uygulama hangi veriye nasıl erişiyor.
struct PrivacyInfoView: View {
    var body: some View {
        List {
            Section {
                privacyRow(
                    title: "Galerine erişmiyoruz",
                    detail: "Video seçerken Apple'ın kendi seçicisi açılır. FrameFlow galerini göremez; yalnızca seçtiğin videoyu alır. Bu yüzden izin istemiyoruz.",
                    systemImage: "photo.on.rectangle"
                )
                privacyRow(
                    title: "Videoların cihazında kalır",
                    detail: "Seçtiğin videolar uygulamanın bu cihazdaki klasörüne kopyalanır. Hiçbir sunucuya gönderilmez.",
                    systemImage: "iphone"
                )
                privacyRow(
                    title: "Silince gerçekten silinir",
                    detail: "Bir denemeyi, hareketi ya da branşı sildiğinde ilgili videolar da diskten kalıcı olarak silinir.",
                    systemImage: "trash"
                )
            }
        }
        .navigationTitle("Gizlilik")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func privacyRow(title: LocalizedStringKey, detail: LocalizedStringKey, systemImage: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(.tint)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack { PrivacyInfoView() }
}
