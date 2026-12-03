//
//  SettingsView.swift
//  FrameFlow
//

import SwiftUI

/// Ayarlar sekmesi.
struct SettingsView: View {
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system
    @State private var viewModel = SettingsViewModel()
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // Uygulama içinde ayrı bir dil menüsü yerine iOS'un uygulama başına dil
                    // ayarını açıyoruz (Ayarlar → FrameFlow → Dil). Apple'ın önerdiği yol bu:
                    // dil değişince iOS uygulamayı o dille yeniden başlatır.
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        LabeledContent {
                            HStack(spacing: 4) {
                                Text(viewModel.languageName)
                                Image(systemName: "arrow.up.forward.app")
                                    .font(.footnote)
                            }
                        } label: {
                            Label("Dil", systemImage: "globe")
                        }
                    }
                    .tint(.primary)
                } footer: {
                    Text("Dili değiştirmek için iOS Ayarlar'da FrameFlow'un Dil seçeneğini kullan.")
                }

                Section("Görünüm") {
                    Picker("Görünüm", selection: $appearance) {
                        ForEach(AppAppearance.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section {
                    LabeledContent {
                        Text(viewModel.storageText)
                            .monospacedDigit()
                    } label: {
                        Label("Videolar", systemImage: "internaldrive")
                    }
                } header: {
                    Text("Depolama")
                } footer: {
                    Text("Videolar bu cihazda, uygulamanın kendi klasöründe saklanır. Bir denemeyi silmek videosunu da siler.")
                }

                Section("Hakkında") {
                    NavigationLink {
                        PrivacyInfoView()
                    } label: {
                        Label("Gizlilik", systemImage: "lock")
                    }

                    LabeledContent {
                        Text(viewModel.versionText)
                    } label: {
                        Label("Sürüm", systemImage: "info.circle")
                    }
                }
            }
            .navigationTitle("Ayarlar")
            // Sekmeye her geçişte yeniden çalışır: yeni eklenen videolar da sayılır.
            .task { await viewModel.loadStorageUsage() }
        }
    }
}

#Preview {
    SettingsView()
}
