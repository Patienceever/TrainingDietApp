//
//  NutritionViewModel.swift
//  汇总「某日」饮食记录，计算总热量、三大宏量、剩余额度与每餐小计。
//  约定：View 用 @Query 读 FoodEntry，注入这里做计算（参考 calorieHub）。
//

import Foundation
import Observation

@MainActor
@Observable
final class NutritionViewModel {

    var totalCalories: Double = 0
    var totalProtein: Double = 0
    var totalCarbs: Double = 0
    var totalFat: Double = 0

    var dailyCaloriesGoal: Int = 2000
    var dailyProteinGoal: Double = 120
    var dailyCarbsGoal: Double = 250
    var dailyFatGoal: Double = 60

    /// 今日剩余可摄入热量
    var remainingCalories: Double {
        Double(dailyCaloriesGoal) - totalCalories
    }

    /// 用当日饮食记录与目标刷新汇总
    func update(entries: [FoodEntry], goals: UserGoals?) {
        totalCalories = entries.reduce(0) { $0 + $1.calories }
        totalProtein  = entries.reduce(0) { $0 + $1.protein }
        totalCarbs    = entries.reduce(0) { $0 + $1.carbs }
        totalFat      = entries.reduce(0) { $0 + $1.fat }
        if let goals {
            dailyCaloriesGoal = goals.dailyCalories
            dailyProteinGoal  = goals.dailyProtein
            dailyCarbsGoal    = goals.dailyCarbs
            dailyFatGoal      = goals.dailyFat
        }
    }

    /// 某一餐的热量小计
    func mealCalories(_ mealType: String, in entries: [FoodEntry]) -> Double {
        entries.filter { $0.mealType == mealType }.reduce(0) { $0 + $1.calories }
    }
}

