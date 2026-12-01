//
//  OneRepMaxCalculator.swift
//  1RM 估算（Epley / Brzycki），追踪力量增长
//

import Foundation

enum OneRepMaxCalculator {

    /// Epley：1RM = 重量 × (1 + 次数 ÷ 30)
    static func epley(weightKg: Double, reps: Int) -> Double {
        weightKg * (1 + Double(reps) / 30)
    }

    /// Brzycki：1RM = 重量 × 36 ÷ (37 − 次数)，次数 < 37 时有效
    static func brzycki(weightKg: Double, reps: Int) -> Double {
        guard reps > 0, reps < 37 else { return weightKg }
        return weightKg * 36 / Double(37 - reps)
    }
}
