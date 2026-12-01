//
//  DashboardView.swift
//  仪表盘：今日活动（步数/消耗）+ 今日饮食进度（摄入 vs 目标 + 三大宏量）。
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(HealthKitService.self) private var healthKit
    @Query private var goals: [UserGoals]
    @Query(sort: \FoodEntry.date, order: .reverse) private var entries: [FoodEntry]

    /// 今日（按设备本地日历）的饮食记录
    private var todayEntries: [FoodEntry] {
        entries.filter { Calendar.current.isDateInToday($0.date) }
    }

    private var totalCalories: Double { todayEntries.reduce(0) { $0 + $1.calories } }
    private var totalProtein: Double  { todayEntries.reduce(0) { $0 + $1.protein } }
    private var totalCarbs: Double    { todayEntries.reduce(0) { $0 + $1.carbs } }
    private var totalFat: Double      { todayEntries.reduce(0) { $0 + $1.fat } }
    private var calorieGoal: Double   { Double(goals.first?.dailyCalories ?? 2000) }

    var body: some View {
        NavigationStack {
            List {
                Section("今日活动（来自健康 App）") {
                    LabeledContent("步数", value: healthKit.stepsToday.formatted(.number.precision(.fractionLength(0))))
                    LabeledContent("活动消耗", value: healthKit.activeEnergyToday.formatted(.number.precision(.fractionLength(0))) + " 千卡")
                }
                Section("今日饮食") {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(Int(totalCalories))")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("/ \(Int(calorieGoal)) 千卡")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    ProgressView(value: totalCalories, total: max(1, calorieGoal))
                        .tint(totalCalories <= calorieGoal ? .green : .red)
                    macroRow("蛋白质", value: totalProtein, goal: goals.first?.dailyProtein ?? 120)
                    macroRow("碳水", value: totalCarbs, goal: goals.first?.dailyCarbs ?? 250)
                    macroRow("脂肪", value: totalFat, goal: goals.first?.dailyFat ?? 60)
                }
            }
            .navigationTitle("仪表盘")
            .task { await healthKit.refreshDailyStats() }
        }
    }

    private func macroRow(_ name: String, value: Double, goal: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(name).font(.subheadline)
                Spacer()
                Text("\(Int(value)) / \(Int(goal)) 克")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: value, total: max(1, goal))
        }
    }
}

#Preview {
    DashboardView()
        .environment(HealthKitService())
        .modelContainer(for: [FoodItem.self, FoodEntry.self, UserGoals.self])
}
