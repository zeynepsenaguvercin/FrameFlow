//
//  SkillDetailView.swift
//  FrameFlow
//

import SwiftUI

/// Ekran 2: Hareket detayı. Deneme listesi ve "Yeni deneme" Faz 3'te eklenecek.
struct SkillDetailView: View {
    let skill: Skill

    var body: some View {
        ContentUnavailableView {
            Label("Henüz deneme yok", systemImage: "video.badge.plus")
        } description: {
            Text(skill.targetNote.isEmpty ? "İlk denemeni ekleyerek başla." : skill.targetNote)
        }
        .navigationTitle(skill.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
