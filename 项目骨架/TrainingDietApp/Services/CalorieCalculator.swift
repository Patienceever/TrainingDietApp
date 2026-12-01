//
//  CalorieCalculator.swift
//  BMR / TDEE / 目标热量 / 宏量分配（Mifflin-St Jeor）
//  纯静态函数，便于单元测试
//

import Foundation

enum Sex: String, CaseIterable {
    case male, female

    var label: String {
        self == .male ? "男" : "女"
    }
}

enum ActivityLevel: Double, CaseIterable {
    case sedentary  = 1.2
    case light      = 1.375
    case moderate   = 1.55
    case active     = 1.725
    case veryActive = 1.9

    var label: String {
        switch self {
        case .sedentary:  return "久坐（几乎不运动）"
        case .light:      return "轻度（每周 1-3 次）"
        case .moderate:   return "中度（每周 3-5 次）"
        case .active:     return "高强度（每周 6-7 次）"
        case .veryActive: return "极高（体力劳动/每天高强度）"
        }
    }
}

enum BodyGoal: String, CaseIterable {
    case cut, maintain, bulk

    var label: String {
        switch self {
        case .cut:      return "减脂"
        case .maintain: return "维持"
        case .bulk:     return "增肌"
        }
    }
}

struct MacroTarget: Equatable {
    var proteinGrams: Double
    var carbsGrams: Double
    var fatGrams: Double
}

enum CalorieCalculator {

    /// 基础代谢 BMR —— Mifflin-St Jeor
    static func bmr(sex: Sex, weightKg: Double, heightCm: Double, age: Int) -> Double {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age)
        return sex == .male ? base + 5 : base - 161
    }

    /// 每日总消耗 TDEE = BMR × 活动系数
    static func tdee(bmr: Double, activity: ActivityLevel) -> Double {
        bmr * activity.rawValue
    }

    /// 按目标调整后的每日摄入热量
    static func targetCalories(tdee: Double, goal: BodyGoal) -> Double {
        switch goal {
        case .cut:      return tdee * 0.80
        case .maintain: return tdee
        case .bulk:     return tdee * 1.10
        }
    }

    /// 宏量分配（蛋白/碳水/脂肪 的克数）
    /// 每克热量：蛋白 4、碳水 4、脂肪 9 千卡
    static func macros(targetCalories: Double, goal: BodyGoal) -> MacroTarget {
        let p: Double, f: Double, c: Double
        switch goal {
        case .cut:      (p, f, c) = (0.30, 0.30, 0.40)
        case .maintain: (p, f, c) = (0.25, 0.30, 0.45)
        case .bulk:     (p, f, c) = (0.25, 0.25, 0.50)
        }
        return MacroTarget(
            proteinGrams: targetCalories * p / 4,
            carbsGrams:   targetCalories * c / 4,
            fatGrams:     targetCalories * f / 9
        )
    }
}
