//
//  GoalsEditView.swift
//  编辑每日目标（热量/蛋白/碳水/脂肪/步数）；可一键按身体资料自动重算。
//

import SwiftUI
import SwiftData

struct GoalsEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    @Query private var goals: [UserGoals]

    @State private var dailyCalories = 2000.0
    @State private var dailyProtein = 120.0
    @State private var dailyCarbs = 250.0
    @State private var dailyFat = 60.0
    @State private var stepsGoal = 8000.0
    @State private var didLoad = false

    var body: some View {
        Form {
            Section("每日目标") {
                Stepper(value: $dailyCalories, in: 500...8000, step: 50) {
                    Text("热量：\(Int(dailyCalories)) 千卡")
                }
                Stepper(value: $dailyProtein, in: 20...400, step: 5) {
                    Text("蛋白质：\(Int(dailyProtein)) 克")
                }
                Stepper(value: $dailyCarbs, in: 20...600, step: 5) {
                    Text("碳水：\(Int(dailyCarbs)) 克")
                }
                Stepper(value: $dailyFat, in: 10...300, step: 5) {
                    Text("脂肪：\(Int(dailyFat)) 克")
                }
                Stepper(value: $stepsGoal, in: 1000...30000, step: 500) {
                    Text("步数：\(Int(stepsGoal)) 步")
                }
            }

            Section {
                Button("按身体资料自动计算") { autoCalculate() }
                    .disabled(profiles.isEmpty)
                if profiles.isEmpty {
                    Text("请先在「编辑资料」填写身体资料")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("每日目标")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") { save() }
            }
        }
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            if let goal = goals.first {
                dailyCalories = Double(goal.dailyCalories)
                dailyProtein = goal.dailyProtein
                dailyCarbs = goal.dailyCarbs
                dailyFat = goal.dailyFat
                stepsGoal = Double(goal.stepsGoal)
            }
        }
    }

    private func autoCalculate() {
        guard let profile = profiles.first else { return }
        let pvm = ProfileViewModel()
        pvm.load(from: profile)
        let target = pvm.makeGoals()
        dailyCalories = Double(target.dailyCalories)
        dailyProtein = target.dailyProtein
        dailyCarbs = target.dailyCarbs
        dailyFat = target.dailyFat
        stepsGoal = Double(target.stepsGoal)
    }

    private func save() {
        let goal: UserGoals
        if let existing = goals.first {
            goal = existing
        } else {
            goal = UserGoals()
            context.insert(goal)
        }
        goal.dailyCalories = Int(dailyCalories)
        goal.dailyProtein = dailyProtein
        goal.dailyCarbs = dailyCarbs
        goal.dailyFat = dailyFat
        goal.stepsGoal = Int(stepsGoal)

        try? context.save()
        dismiss()
    }
}

#Preview {
    NavigationStack {
        GoalsEditView()
    }
    .modelContainer(for: [UserProfile.self, UserGoals.self])
}
