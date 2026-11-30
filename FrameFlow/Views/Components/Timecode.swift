//
//  Timecode.swift
//  FrameFlow
//

import Foundation

extension Double {
    /// Saniyeyi "0:04.25" biçiminde gösterir (dakika:saniye.salise).
    var timecode: String {
        let total = isFinite ? Swift.max(0, self) : 0
        let minutes = Int(total) / 60
        let seconds = total - Double(minutes * 60)
        return String(format: "%d:%05.2f", minutes, seconds)
    }
}
