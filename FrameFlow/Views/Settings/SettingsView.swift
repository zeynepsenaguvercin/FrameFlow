//
//  SettingsView.swift
//  FrameFlow
//

import SwiftUI

/// Ayarlar sekmesi.
struct SettingsView: View {
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system
    @AppStorage(AppLanguageOption.storageKey) private var language: AppLanguageOption = .system
    @State private var viewModel = SettingsViewModel()
    @State private var isShowingRestartNote = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(selection: $language) {
                        ForEach(AppLanguageOption.allCases) { option in
                            if option.isSystem {
                                Text("Sistem").tag(option)
                            } else {
                                // Dil adları çevrilmez: "English" her arayüzde "English".
                                Text(verbatim: option.nativeName).tag(option)
                            }
                        }
                    } label: {
                        Label("Dil", systemImage: "globe")
                    }
                    .onChange(of: language) { _, newValue in
                        newValue.apply()
                        isShowingRestartNote = true
                    }
                } footer: {
                    Text("Yeni dil, uygulamayı kapatıp yeniden açınca geçerli olur.")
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
            // iOS çalışan bir uygulamanın dilini anında değiştirmez; kullanıcıya söylüyoruz.
            .alert("Uygulamayı yeniden aç", isPresented: $isShowingRestartNote) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text("Yeni dili görmek için uygulamayı kapatıp yeniden aç.")
            }
            // Sekmeye her geçişte yeniden çalışır: yeni eklenen videolar da sayılır.
            .task { await viewModel.loadStorageUsage() }
        }
    }
}

#Preview {
    SettingsView()
}
