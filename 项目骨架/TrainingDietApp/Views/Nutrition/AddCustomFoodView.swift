//
//  AddCustomFoodView.swift
//  自定义食物：用户补齐食物库缺口（名称 + 分类 + 每 100g 营养 + 推荐指数）。
//

import SwiftUI
import SwiftData

struct AddCustomFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""
    @State private var category = "其他"
    @State private var calories: Double = 100
    @State private var protein: Double = 0
    @State private var carbs: Double = 0
    @State private var fat: Double = 0
    @State private var rating = 3

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("食物信息") {
                    TextField("名称，如：红烧肉", text: $name)
                }
                Section("分类") {
                    Picker("分类", selection: $category) {
                        ForEach(FoodItem.categories, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                }
                Section("每 100g 营养") {
                    LabeledContent("热量（千卡）") {
                        TextField("千卡", value: $calories, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("蛋白质（克）") {
                        TextField("克", value: $protein, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("碳水（克）") {
                        TextField("克", value: $carbs, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("脂肪（克）") {
                        TextField("克", value: $fat, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                Section("推荐指数") {
                    Picker("推荐指数", selection: $rating) {
                        ForEach(1...5, id: \.self) { i in Text("\(i) 星").tag(i) }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("自定义食物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }
        context.insert(FoodItem(name: trimmedName,
                                category: category,
                                caloriesPer100g: calories,
                                proteinPer100g: protein,
                                carbsPer100g: carbs,
                                fatPer100g: fat,
                                rating: rating,
                                isCustom: true))
        try? context.save()
        dismiss()
    }
}

#Preview {
    AddCustomFoodView()
        .modelContainer(for: [FoodItem.self])
}

