//
//  ProfileViewModel.swift
//  身体资料 + 目标计算：填资料 → Mifflin-St Jeor → TDEE → 目标热量/宏量
//  复用 CalorieCalculator 的纯函数；引导页与「我的」编辑页共用。
//

import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {

    var sex: Sex = .male
    var age: Int = 25
    var heightCm: Double = 170
    var weightKg: Double = 65
    var activityLevel: ActivityLevel = .light
    var goal: BodyGoal = .maintain

    // MARK: - 派生值（随表单实时重算）
    var bmr: Double {
        CalorieCalculator.bmr(sex: sex, weightKg: weightKg, heightCm: heightCm, age: age)
    }
    var tdee: Double {
        CalorieCalculator.tdee(bmr: bmr, activity: activityLevel)
    }
    var targetCalories: Double {
        CalorieCalculator.targetCalories(tdee: tdee, goal: goal)
    }
    var macros: MacroTarget {
        CalorieCalculator.macros(targetCalories: targetCalories, goal: goal)
    }

    /// 从已保存的资料回填（编辑场景）
    func load(from profile: UserProfile) {
        sex = Sex(rawValue: profile.sex) ?? .male
        age = profile.age
        heightCm = profile.heightCm
        weightKg = profile.weightKg
        activityLevel = ActivityLevel(rawValue: profile.activityLevel) ?? .light
        goal = BodyGoal(rawValue: profile.goal) ?? .maintain
    }

    /// 生成可落库的 UserProfile
    func makeProfile() -> UserProfile {
        UserProfile(sex: sex.rawValue,
                    age: age,
                    heightCm: heightCm,
                    weightKg: weightKg,
                    activityLevel: activityLevel.rawValue,
                    goal: goal.rawValue)
    }

    /// 按当前资料生成每日目标（热量取整，宏量保留一位小数）
    func makeGoals(stepsGoal: Int = 8000) -> UserGoals {
        UserGoals(dailyCalories: Int(targetCalories.rounded()),
                  dailyProtein: (macros.proteinGrams * 10).rounded() / 10,
                  dailyCarbs: (macros.carbsGrams * 10).rounded() / 10,
                  dailyFat: (macros.fatGrams * 10).rounded() / 10,
                  stepsGoal: stepsGoal)
    }
}
