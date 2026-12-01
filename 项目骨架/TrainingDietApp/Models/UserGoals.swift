//
//  UserGoals.swift
//  每日目标：热量与三大宏量、步数
//

import Foundation
import SwiftData

@Model
final class UserGoals {
    var dailyCalories: Int
    var dailyProtein: Double    // 克
    var dailyCarbs: Double      // 克
    var dailyFat: Double        // 克
    var stepsGoal: Int

    init(dailyCalories: Int = 2000,
         dailyProtein: Double = 120,
         dailyCarbs: Double = 250,
         dailyFat: Double = 60,
         stepsGoal: Int = 8000) {
        self.dailyCalories = dailyCalories
        self.dailyProtein = dailyProtein
        self.dailyCarbs = dailyCarbs
        self.dailyFat = dailyFat
        self.stepsGoal = stepsGoal
    }
}
