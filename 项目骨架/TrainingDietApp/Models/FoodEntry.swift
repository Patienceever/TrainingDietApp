//
//  FoodEntry.swift
//  饮食记录：一条记录 = 某个食物 × 克数，归入某一餐（早餐/午餐/晚餐/加餐）。
//  营养值按「每 100g × 克数 / 100」实时换算，不重复存储。
//

import Foundation
import SwiftData

@Model
final class FoodEntry {
    var food: FoodItem?            // 引用的食物模板（自建食物被删除后为 nil）
    var amountGrams: Double        // 食用克数
    var mealType: String           // 早餐/午餐/晚餐/加餐
    var date: Date                 // 记录日期

    init(food: FoodItem?,
         amountGrams: Double = 100,
         mealType: String = "早餐",
         date: Date = .now) {
        self.food = food
        self.amountGrams = amountGrams
        self.mealType = mealType
        self.date = date
    }

    /// 克数 → 每 100g 的倍数
    private var factor: Double { amountGrams / 100 }

    var calories: Double { (food?.caloriesPer100g ?? 0) * factor }
    var protein: Double  { (food?.proteinPer100g  ?? 0) * factor }
    var carbs: Double    { (food?.carbsPer100g    ?? 0) * factor }
    var fat: Double      { (food?.fatPer100g      ?? 0) * factor }

    static let mealTypes = ["早餐", "午餐", "晚餐", "加餐"]
}

