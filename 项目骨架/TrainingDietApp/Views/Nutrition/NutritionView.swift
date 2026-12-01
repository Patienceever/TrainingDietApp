//
//  NutritionView.swift
//  饮食仪表盘：今日总热量/剩余/三大宏量 vs 目标 + 三餐加餐分段记录。
//

import SwiftUI
import SwiftData

struct NutritionView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodEntry.date, order: .reverse) private var entries: [FoodEntry]
    @Query private var goals: [UserGoals]

    @State private var vm = NutritionViewModel()
    @State private var showFoodLibrary = false
    @State private var mealToAdd = "早餐"
    @State private var showAddEntry = false

    /// 今日（按设备本地日历）的饮食记录
    private var todayEntries: [FoodEntry] {
        entries.filter { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        NavigationStack {
            List {
                summarySection
                ForEach(FoodEntry.mealTypes, id: \.self) { meal in
                    mealSection(meal)
                }
            }
            .navigationTitle("饮食")
            .overlay {
                if todayEntries.isEmpty {
                    ContentUnavailableView("今天还没记录饮食", systemImage: "fork.knife",
                                           description: Text("点击任一餐旁边的 + 添加食物"))
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFoodLibrary = true
                    } label: {
                        Label("食物库", systemImage: "books.vertical")
                    }
                }
            }
            .sheet(isPresented: $showFoodLibrary) {
                FoodLibraryView()
            }
            .sheet(isPresented: $showAddEntry) {
                AddFoodEntryView(mealType: mealToAdd)
            }
            .onAppear {
                vm.update(entries: todayEntries, goals: goals.first)
            }
            // 数据变化（如滑动删除）时刷新汇总；@Query 更新不会自动触发 onAppear
            .onChange(of: todayEntries.count) {
                vm.update(entries: todayEntries, goals: goals.first)
            }
        }
    }

    // MARK: - 今日汇总
    private var summarySection: some View {
        Section {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(Int(vm.totalCalories))")
                        .font(.system(size: 46, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text("/ \(vm.dailyCaloriesGoal) 千卡")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                ProgressView(value: vm.totalCalories,
                             total: max(1, Double(vm.dailyCaloriesGoal)))
                    .tint(vm.remainingCalories >= 0 ? .green : .red)
                Text(remainingText)
                    .font(.footnote)
                    .foregroundStyle(vm.remainingCalories >= 0 ? Color.secondary : .red)
                Divider()
                macroRow("蛋白质", value: vm.totalProtein, goal: vm.dailyProteinGoal)
                macroRow("碳水", value: vm.totalCarbs, goal: vm.dailyCarbsGoal)
                macroRow("脂肪", value: vm.totalFat, goal: vm.dailyFatGoal)
            }
            .padding(.vertical, 4)
        } header: {
            Text("今日摄入")
        }
    }

    private var remainingText: String {
        let r = vm.remainingCalories
        if r >= 0 { return "还可摄入 \(Int(r)) 千卡" }
        return "已超出 \(Int(-r)) 千卡"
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
                .tint(.accentColor)
        }
    }

    // MARK: - 单餐
    private func mealSection(_ meal: String) -> some View {
        let mealEntries = todayEntries.filter { $0.mealType == meal }
        return Section {
            ForEach(mealEntries) { entry in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.food?.name ?? "已删除食物")
                        Text("\(entry.amountGrams.formatted(.number.precision(.fractionLength(0...1)))) g")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(Int(entry.calories)) 千卡")
                        .monospacedDigit()
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button("删除", role: .destructive) { delete(entry) }
                }
            }
        } header: {
            HStack {
                Text(meal)
                Spacer()
                Text("\(Int(vm.mealCalories(meal, in: todayEntries))) 千卡")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button {
                    mealToAdd = meal
                    showAddEntry = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .buttonStyle(.borderless)
            }
            .textCase(nil)
        }
    }

    private func delete(_ entry: FoodEntry) {
        context.delete(entry)
        try? context.save()
    }
}

#Preview {
    NutritionView()
        .modelContainer(for: [FoodItem.self, FoodEntry.self, UserGoals.self])
}

