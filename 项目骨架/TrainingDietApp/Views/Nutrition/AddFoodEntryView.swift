//
//  AddFoodEntryView.swift
//  添加一条饮食记录：选餐次 + 从食物库选食物 + 定克数，实时换算热量与宏量。
//

import SwiftUI
import SwiftData

struct AddFoodEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var mealType: String
    @State private var selectedFood: FoodItem?
    @State private var amountGrams: Double = 100
    @State private var showFoodPicker = false

    init(mealType: String) {
        _mealType = State(initialValue: mealType)
    }

    private var factor: Double { amountGrams / 100 }
    private var calories: Double { (selectedFood?.caloriesPer100g ?? 0) * factor }
    private var protein: Double  { (selectedFood?.proteinPer100g  ?? 0) * factor }
    private var carbs: Double    { (selectedFood?.carbsPer100g    ?? 0) * factor }
    private var fat: Double      { (selectedFood?.fatPer100g      ?? 0) * factor }

    private let gramPresets: [Double] = [50, 100, 150, 200, 250, 300]

    var body: some View {
        NavigationStack {
            Form {
                Section("餐次") {
                    Picker("餐次", selection: $mealType) {
                        ForEach(FoodEntry.mealTypes, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("食物") {
                    Button {
                        showFoodPicker = true
                    } label: {
                        HStack {
                            Text(selectedFood?.name ?? "选择食物")
                                .foregroundStyle(selectedFood == nil ? Color.accentColor : Color.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    if let food = selectedFood {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                RatingStars(rating: food.rating)
                                Text(food.category)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text("每 100g：\(Int(food.caloriesPer100g)) 千卡 · 蛋白 \(food.proteinPer100g.formatted(.number.precision(.fractionLength(0...1))))g · 碳水 \(food.carbsPer100g.formatted(.number.precision(.fractionLength(0...1))))g · 脂肪 \(food.fatPer100g.formatted(.number.precision(.fractionLength(0...1))))g")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("份量") {
                    Stepper("\(Int(amountGrams)) 克", value: $amountGrams, in: 10...2000, step: 10)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(gramPresets, id: \.self) { g in
                                Button("\(Int(g))g") { amountGrams = g }
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(amountGrams == g ? Color.accentColor : Color(.secondarySystemBackground),
                                                in: Capsule())
                                    .foregroundStyle(amountGrams == g ? Color.white : Color.primary)
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Section("换算结果") {
                    LabeledContent("热量", value: "\(Int(calories)) 千卡")
                    LabeledContent("蛋白质", value: "\(protein.formatted(.number.precision(.fractionLength(0...1)))) 克")
                    LabeledContent("碳水", value: "\(carbs.formatted(.number.precision(.fractionLength(0...1)))) 克")
                    LabeledContent("脂肪", value: "\(fat.formatted(.number.precision(.fractionLength(0...1)))) 克")
                }
            }
            .navigationTitle("添加食物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(selectedFood == nil)
                }
            }
            .sheet(isPresented: $showFoodPicker) {
                FoodPickerView { food in
                    selectedFood = food
                }
            }
        }
    }

    private func save() {
        guard let food = selectedFood else { return }
        context.insert(FoodEntry(food: food, amountGrams: amountGrams, mealType: mealType, date: .now))
        try? context.save()
        dismiss()
    }
}

#Preview {
    AddFoodEntryView(mealType: "早餐")
        .modelContainer(for: [FoodItem.self, FoodEntry.self])
}

