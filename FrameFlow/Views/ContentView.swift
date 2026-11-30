//
//  ContentView.swift
//  FrameFlow
//
//  Created by Zeynep sena Güvercin on 29.11.2026.
//

import SwiftUI
import SwiftData

/// Geçici kök ekran. Faz 2'de "Hareketlerim" listesiyle değiştirilecek.
struct ContentView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Henüz hareket yok",
                systemImage: "figure.yoga",
                description: Text("Çalıştığın pozları ekleyip denemelerini kaydetmeye başla.")
            )
            .navigationTitle("Hareketlerim")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(SampleData.container)
}
