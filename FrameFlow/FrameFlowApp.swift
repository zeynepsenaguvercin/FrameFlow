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
            DisciplineListView()
        }
        // Veritabanını oluşturur ve tüm alt view'lara `modelContext` olarak dağıtır.
        // İlişkili modeller (Skill, PracticeEntry) otomatik dahil olur;
        // yine de açıkça yazmak okunabilirliği artırır.
        .modelContainer(for: [Discipline.self, Skill.self, PracticeEntry.self])
    }
}
