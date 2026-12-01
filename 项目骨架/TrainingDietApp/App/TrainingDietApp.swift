//
//  TrainingDietApp.swift
//  训练记录与热量计算 —— App 入口
//

import SwiftUI
import SwiftData

@main
struct TrainingDietApp: App {

    @State private var healthKit = HealthKitService()
    @State private var nutrition = NutritionViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(healthKit)
                .environment(nutrition)
                .modelContainer(for: [
                    FoodItem.self,
                    FoodEntry.self,
                    UserProfile.self,
                    UserGoals.self,
                    Exercise.self,
                    ExerciseLog.self,
                    ExerciseSet.self,
                    WorkoutSession.self
                ])
        }
    }
}
