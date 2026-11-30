//
//  FrameFlowApp.swift
//  FrameFlow
//
//  Created by Zeynep sena Güvercin on 29.11.2026.
//

import SwiftUI
import SwiftData

@main
struct FrameFlowApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Veritabanını oluşturur ve tüm alt view'lara `modelContext` olarak dağıtır.
        // PracticeEntry, Skill ile ilişkili olduğu için otomatik dahil olur;
        // yine de açıkça yazmak okunabilirliği artırır.
        .modelContainer(for: [Skill.self, PracticeEntry.self])
    }
}
