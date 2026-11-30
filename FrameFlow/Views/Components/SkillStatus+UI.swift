//
//  SkillStatus+UI.swift
//  FrameFlow
//

import SwiftUI

/// Renk bir arayüz kararıdır; modeli SwiftUI'dan bağımsız tutmak için ayrı uzantıda.
extension SkillStatus {
    var tint: Color {
        switch self {
        case .learning: .teal
        case .improving: .blue
        case .mastered: .orange
        }
    }
}
