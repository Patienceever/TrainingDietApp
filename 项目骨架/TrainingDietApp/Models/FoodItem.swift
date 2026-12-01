//
//  FoodItem.swift
//  食物资料库模板：每 100g 营养 + 推荐指数（1-5 星）。
//  营养数据来源：①《中国食物成分表标准版(第6版)》(GitHub: Sanotsu/china-food-composition-data)
//  ② USDA FoodData Central (fdc.nal.usda.gov)。数值为常见食物可食部每 100g 近似值，仅作记录参考。
//

import Foundation
import SwiftData

@Model
final class FoodItem {
    var name: String
    var category: String            // 主食/肉蛋/蔬菜/水果/奶类/豆类/坚果/零食/饮料/油脂/其他
    var caloriesPer100g: Double     // 千卡
    var proteinPer100g: Double      // 克
    var carbsPer100g: Double        // 克
    var fatPer100g: Double          // 克
    var rating: Int                 // 推荐指数 1-5 星（5=优先推荐）
    var isCustom: Bool              // 用户自建食物

    init(name: String,
         category: String = "其他",
         caloriesPer100g: Double,
         proteinPer100g: Double = 0,
         carbsPer100g: Double = 0,
         fatPer100g: Double = 0,
         rating: Int = 3,
         isCustom: Bool = false) {
        self.name = name
        self.category = category
        self.caloriesPer100g = caloriesPer100g
        self.proteinPer100g = proteinPer100g
        self.carbsPer100g = carbsPer100g
        self.fatPer100g = fatPer100g
        self.rating = rating
        self.isCustom = isCustom
    }

    static let categories = ["主食", "肉蛋", "蔬菜", "水果", "奶类", "豆类", "坚果", "零食", "饮料", "油脂", "其他"]
}

