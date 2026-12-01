//
//  UserProfile.swift
//  用户身体资料：用于计算 BMR/TDEE
//

import Foundation
import SwiftData

@Model
final class UserProfile {
    var sex: String             // "male" / "female"
    var age: Int
    var heightCm: Double
    var weightKg: Double
    var activityLevel: Double   // 1.2 ~ 1.9，见 CalorieCalculator.ActivityLevel
    var goal: String            // "cut" / "maintain" / "bulk"

    init(sex: String = "male",
         age: Int = 25,
         heightCm: Double = 170,
         weightKg: Double = 65,
         activityLevel: Double = 1.375,
         goal: String = "maintain") {
        self.sex = sex
        self.age = age
        self.heightCm = heightCm
        self.weightKg = weightKg
        self.activityLevel = activityLevel
        self.goal = goal
    }
}
