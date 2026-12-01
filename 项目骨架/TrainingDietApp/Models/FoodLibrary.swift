//
//  FoodLibrary.swift
//  内置食物资料库：种子数据 + 首次启动播种 + 分类常量。
//  营养数据（每 100g 可食部）参考《中国食物成分表标准版(第6版)》与 USDA FoodData Central：
//   - Sanotsu/china-food-composition-data（第6版能量与一般营养成分，JSON）
//   - fdc.nal.usda.gov（USDA FoodData Central，权威 API）
//  「推荐指数 rating」为健康导向的 1-5 星主观评分：蔬菜/瘦蛋白/全谷物偏高，深加工/高油高糖偏低。
//

import Foundation
import SwiftData

/// 食物库种子条目（播种后转为 FoodItem 模型，isCustom = false）
struct FoodSeed {
    let name: String
    let category: String
    let caloriesPer100g: Double
    let proteinPer100g: Double
    let carbsPer100g: Double
    let fatPer100g: Double
    let rating: Int
}

enum FoodLibrary {

    /// 首次启动：FoodItem 表为空时，把内置食物库播种进去（幂等，非空则跳过）。
    static func seedIfNeeded(context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<FoodItem>())) ?? 0
        guard count == 0 else { return }
        for seed in seeds {
            context.insert(FoodItem(name: seed.name,
                                    category: seed.category,
                                    caloriesPer100g: seed.caloriesPer100g,
                                    proteinPer100g: seed.proteinPer100g,
                                    carbsPer100g: seed.carbsPer100g,
                                    fatPer100g: seed.fatPer100g,
                                    rating: seed.rating,
                                    isCustom: false))
        }
        try? context.save()
    }

    // MARK: - 内置食物库（主食 / 肉蛋 / 蔬菜 / 水果 / 奶类 / 豆类 / 坚果 / 零食 / 饮料 / 油脂 / 其他）

    static let seeds: [FoodSeed] = [
        FoodSeed(name: "米饭（蒸）", category: "主食", caloriesPer100g: 116, proteinPer100g: 2.6, carbsPer100g: 25.9, fatPer100g: 0.3, rating: 3),
        FoodSeed(name: "糙米饭", category: "主食", caloriesPer100g: 111, proteinPer100g: 2.6, carbsPer100g: 23, fatPer100g: 0.9, rating: 4),
        FoodSeed(name: "白粥", category: "主食", caloriesPer100g: 46, proteinPer100g: 1.1, carbsPer100g: 9.9, fatPer100g: 0.3, rating: 3),
        FoodSeed(name: "馒头", category: "主食", caloriesPer100g: 223, proteinPer100g: 7, carbsPer100g: 47, fatPer100g: 1.1, rating: 3),
        FoodSeed(name: "全麦面包", category: "主食", caloriesPer100g: 246, proteinPer100g: 9.5, carbsPer100g: 41, fatPer100g: 4.2, rating: 4),
        FoodSeed(name: "白面包", category: "主食", caloriesPer100g: 265, proteinPer100g: 9, carbsPer100g: 49, fatPer100g: 3.2, rating: 2),
        FoodSeed(name: "面条（煮）", category: "主食", caloriesPer100g: 137, proteinPer100g: 4.5, carbsPer100g: 25, fatPer100g: 0.7, rating: 3),
        FoodSeed(name: "意面（煮）", category: "主食", caloriesPer100g: 158, proteinPer100g: 5.8, carbsPer100g: 31, fatPer100g: 0.9, rating: 3),
        FoodSeed(name: "燕麦片", category: "主食", caloriesPer100g: 367, proteinPer100g: 15, carbsPer100g: 67, fatPer100g: 7, rating: 5),
        FoodSeed(name: "玉米（鲜）", category: "主食", caloriesPer100g: 112, proteinPer100g: 4, carbsPer100g: 22.8, fatPer100g: 1.2, rating: 4),
        FoodSeed(name: "红薯", category: "主食", caloriesPer100g: 99, proteinPer100g: 1.1, carbsPer100g: 24.7, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "土豆", category: "主食", caloriesPer100g: 81, proteinPer100g: 2.6, carbsPer100g: 17.8, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "年糕", category: "主食", caloriesPer100g: 154, proteinPer100g: 3.3, carbsPer100g: 34.7, fatPer100g: 0.6, rating: 2),
        FoodSeed(name: "饺子（猪肉）", category: "主食", caloriesPer100g: 230, proteinPer100g: 7.5, carbsPer100g: 27, fatPer100g: 9.5, rating: 3),
        FoodSeed(name: "鸡胸肉", category: "肉蛋", caloriesPer100g: 133, proteinPer100g: 24.6, carbsPer100g: 2.5, fatPer100g: 1.9, rating: 5),
        FoodSeed(name: "鸡腿肉", category: "肉蛋", caloriesPer100g: 181, proteinPer100g: 16, carbsPer100g: 0, fatPer100g: 13, rating: 3),
        FoodSeed(name: "鸡蛋", category: "肉蛋", caloriesPer100g: 144, proteinPer100g: 13.3, carbsPer100g: 2.8, fatPer100g: 8.8, rating: 4),
        FoodSeed(name: "鸡蛋白", category: "肉蛋", caloriesPer100g: 52, proteinPer100g: 11.1, carbsPer100g: 0.7, fatPer100g: 0.2, rating: 5),
        FoodSeed(name: "猪里脊（瘦）", category: "肉蛋", caloriesPer100g: 143, proteinPer100g: 20.3, carbsPer100g: 1.5, fatPer100g: 6.2, rating: 4),
        FoodSeed(name: "瘦牛肉", category: "肉蛋", caloriesPer100g: 106, proteinPer100g: 20.2, carbsPer100g: 1.2, fatPer100g: 2.3, rating: 4),
        FoodSeed(name: "牛肉（肥瘦）", category: "肉蛋", caloriesPer100g: 125, proteinPer100g: 19.9, carbsPer100g: 2, fatPer100g: 4.2, rating: 3),
        FoodSeed(name: "瘦羊肉", category: "肉蛋", caloriesPer100g: 118, proteinPer100g: 20.5, carbsPer100g: 0.2, fatPer100g: 3.9, rating: 4),
        FoodSeed(name: "三文鱼", category: "肉蛋", caloriesPer100g: 139, proteinPer100g: 17.2, carbsPer100g: 0, fatPer100g: 7.8, rating: 4),
        FoodSeed(name: "金枪鱼（水浸）", category: "肉蛋", caloriesPer100g: 116, proteinPer100g: 25.5, carbsPer100g: 0, fatPer100g: 0.8, rating: 5),
        FoodSeed(name: "虾", category: "肉蛋", caloriesPer100g: 87, proteinPer100g: 18.6, carbsPer100g: 1.5, fatPer100g: 1, rating: 5),
        FoodSeed(name: "鲈鱼", category: "肉蛋", caloriesPer100g: 105, proteinPer100g: 18.6, carbsPer100g: 0, fatPer100g: 3.4, rating: 4),
        FoodSeed(name: "鸭胸肉", category: "肉蛋", caloriesPer100g: 135, proteinPer100g: 19, carbsPer100g: 0, fatPer100g: 6, rating: 3),
        FoodSeed(name: "西兰花", category: "蔬菜", caloriesPer100g: 34, proteinPer100g: 4.1, carbsPer100g: 4.3, fatPer100g: 0.6, rating: 5),
        FoodSeed(name: "菠菜", category: "蔬菜", caloriesPer100g: 28, proteinPer100g: 2.6, carbsPer100g: 4.5, fatPer100g: 0.3, rating: 5),
        FoodSeed(name: "生菜", category: "蔬菜", caloriesPer100g: 16, proteinPer100g: 1.3, carbsPer100g: 2, fatPer100g: 0.3, rating: 5),
        FoodSeed(name: "黄瓜", category: "蔬菜", caloriesPer100g: 16, proteinPer100g: 0.8, carbsPer100g: 2.9, fatPer100g: 0.2, rating: 5),
        FoodSeed(name: "番茄", category: "蔬菜", caloriesPer100g: 20, proteinPer100g: 0.9, carbsPer100g: 4, fatPer100g: 0.2, rating: 5),
        FoodSeed(name: "胡萝卜", category: "蔬菜", caloriesPer100g: 39, proteinPer100g: 1, carbsPer100g: 8.8, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "大白菜", category: "蔬菜", caloriesPer100g: 17, proteinPer100g: 1.5, carbsPer100g: 3.2, fatPer100g: 0.1, rating: 5),
        FoodSeed(name: "芹菜", category: "蔬菜", caloriesPer100g: 20, proteinPer100g: 0.8, carbsPer100g: 4.5, fatPer100g: 0.2, rating: 5),
        FoodSeed(name: "茄子", category: "蔬菜", caloriesPer100g: 21, proteinPer100g: 1.1, carbsPer100g: 4.9, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "南瓜", category: "蔬菜", caloriesPer100g: 22, proteinPer100g: 0.7, carbsPer100g: 5.3, fatPer100g: 0.1, rating: 4),
        FoodSeed(name: "芦笋", category: "蔬菜", caloriesPer100g: 22, proteinPer100g: 2.4, carbsPer100g: 4.1, fatPer100g: 0.2, rating: 5),
        FoodSeed(name: "鲜香菇", category: "蔬菜", caloriesPer100g: 26, proteinPer100g: 2.2, carbsPer100g: 5.2, fatPer100g: 0.3, rating: 5),
        FoodSeed(name: "金针菇", category: "蔬菜", caloriesPer100g: 26, proteinPer100g: 2.4, carbsPer100g: 6, fatPer100g: 0.4, rating: 5),
        FoodSeed(name: "洋葱", category: "蔬菜", caloriesPer100g: 39, proteinPer100g: 1.1, carbsPer100g: 9, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "青椒", category: "蔬菜", caloriesPer100g: 22, proteinPer100g: 1, carbsPer100g: 5.4, fatPer100g: 0.2, rating: 5),
        FoodSeed(name: "绿豆芽", category: "蔬菜", caloriesPer100g: 18, proteinPer100g: 2.1, carbsPer100g: 2.9, fatPer100g: 0.1, rating: 5),
        FoodSeed(name: "苹果", category: "水果", caloriesPer100g: 52, proteinPer100g: 0.2, carbsPer100g: 13.8, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "香蕉", category: "水果", caloriesPer100g: 89, proteinPer100g: 1.1, carbsPer100g: 22.8, fatPer100g: 0.3, rating: 3),
        FoodSeed(name: "橙子", category: "水果", caloriesPer100g: 48, proteinPer100g: 0.8, carbsPer100g: 11.1, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "草莓", category: "水果", caloriesPer100g: 32, proteinPer100g: 0.7, carbsPer100g: 7.7, fatPer100g: 0.3, rating: 5),
        FoodSeed(name: "蓝莓", category: "水果", caloriesPer100g: 57, proteinPer100g: 0.7, carbsPer100g: 14.5, fatPer100g: 0.3, rating: 5),
        FoodSeed(name: "葡萄", category: "水果", caloriesPer100g: 45, proteinPer100g: 0.4, carbsPer100g: 10.3, fatPer100g: 0.3, rating: 4),
        FoodSeed(name: "西瓜", category: "水果", caloriesPer100g: 31, proteinPer100g: 0.6, carbsPer100g: 7.6, fatPer100g: 0.1, rating: 4),
        FoodSeed(name: "猕猴桃", category: "水果", caloriesPer100g: 61, proteinPer100g: 0.8, carbsPer100g: 14.5, fatPer100g: 0.6, rating: 5),
        FoodSeed(name: "梨", category: "水果", caloriesPer100g: 44, proteinPer100g: 0.4, carbsPer100g: 13.3, fatPer100g: 0.1, rating: 4),
        FoodSeed(name: "桃", category: "水果", caloriesPer100g: 42, proteinPer100g: 0.9, carbsPer100g: 10.1, fatPer100g: 0.1, rating: 4),
        FoodSeed(name: "芒果", category: "水果", caloriesPer100g: 60, proteinPer100g: 0.8, carbsPer100g: 15, fatPer100g: 0.4, rating: 4),
        FoodSeed(name: "菠萝", category: "水果", caloriesPer100g: 41, proteinPer100g: 0.5, carbsPer100g: 10.8, fatPer100g: 0.1, rating: 4),
        FoodSeed(name: "樱桃", category: "水果", caloriesPer100g: 46, proteinPer100g: 1.1, carbsPer100g: 10.2, fatPer100g: 0.2, rating: 4),
        FoodSeed(name: "全脂牛奶", category: "奶类", caloriesPer100g: 61, proteinPer100g: 3.2, carbsPer100g: 4.8, fatPer100g: 3.3, rating: 3),
        FoodSeed(name: "低脂牛奶", category: "奶类", caloriesPer100g: 46, proteinPer100g: 3.4, carbsPer100g: 5, fatPer100g: 1.5, rating: 4),
        FoodSeed(name: "脱脂牛奶", category: "奶类", caloriesPer100g: 34, proteinPer100g: 3.4, carbsPer100g: 5, fatPer100g: 0.1, rating: 5),
        FoodSeed(name: "原味酸奶", category: "奶类", caloriesPer100g: 72, proteinPer100g: 2.5, carbsPer100g: 9.3, fatPer100g: 2.7, rating: 4),
        FoodSeed(name: "希腊酸奶", category: "奶类", caloriesPer100g: 97, proteinPer100g: 9, carbsPer100g: 3.9, fatPer100g: 5, rating: 5),
        FoodSeed(name: "切达奶酪", category: "奶类", caloriesPer100g: 403, proteinPer100g: 25, carbsPer100g: 1.3, fatPer100g: 33, rating: 2),
        FoodSeed(name: "北豆腐", category: "豆类", caloriesPer100g: 82, proteinPer100g: 8.1, carbsPer100g: 4.2, fatPer100g: 3.7, rating: 4),
        FoodSeed(name: "嫩豆腐", category: "豆类", caloriesPer100g: 62, proteinPer100g: 5, carbsPer100g: 2.6, fatPer100g: 3.8, rating: 4),
        FoodSeed(name: "豆浆", category: "豆类", caloriesPer100g: 31, proteinPer100g: 3, carbsPer100g: 1.2, fatPer100g: 1.6, rating: 4),
        FoodSeed(name: "黄豆（干）", category: "豆类", caloriesPer100g: 390, proteinPer100g: 35, carbsPer100g: 34.2, fatPer100g: 16, rating: 4),
        FoodSeed(name: "鹰嘴豆（熟）", category: "豆类", caloriesPer100g: 164, proteinPer100g: 8.9, carbsPer100g: 27.4, fatPer100g: 2.6, rating: 4),
        FoodSeed(name: "红豆（熟）", category: "豆类", caloriesPer100g: 110, proteinPer100g: 7.5, carbsPer100g: 22, fatPer100g: 0.4, rating: 4),
        FoodSeed(name: "毛豆", category: "豆类", caloriesPer100g: 123, proteinPer100g: 13.1, carbsPer100g: 10.5, fatPer100g: 5, rating: 4),
        FoodSeed(name: "杏仁", category: "坚果", caloriesPer100g: 579, proteinPer100g: 21.2, carbsPer100g: 21.6, fatPer100g: 49.9, rating: 3),
        FoodSeed(name: "核桃", category: "坚果", caloriesPer100g: 654, proteinPer100g: 15.2, carbsPer100g: 13.7, fatPer100g: 65.2, rating: 3),
        FoodSeed(name: "腰果", category: "坚果", caloriesPer100g: 553, proteinPer100g: 18.2, carbsPer100g: 30.2, fatPer100g: 43.8, rating: 3),
        FoodSeed(name: "花生", category: "坚果", caloriesPer100g: 567, proteinPer100g: 25.8, carbsPer100g: 16.1, fatPer100g: 49.2, rating: 3),
        FoodSeed(name: "花生酱", category: "坚果", caloriesPer100g: 588, proteinPer100g: 25, carbsPer100g: 20, fatPer100g: 50, rating: 2),
        FoodSeed(name: "芝麻", category: "坚果", caloriesPer100g: 573, proteinPer100g: 19.1, carbsPer100g: 24, fatPer100g: 46.1, rating: 3),
        FoodSeed(name: "薯片", category: "零食", caloriesPer100g: 536, proteinPer100g: 6, carbsPer100g: 53, fatPer100g: 35, rating: 1),
        FoodSeed(name: "牛奶巧克力", category: "零食", caloriesPer100g: 535, proteinPer100g: 7.6, carbsPer100g: 59.4, fatPer100g: 29.7, rating: 1),
        FoodSeed(name: "曲奇饼干", category: "零食", caloriesPer100g: 502, proteinPer100g: 6.5, carbsPer100g: 65, fatPer100g: 24, rating: 1),
        FoodSeed(name: "蛋糕", category: "零食", caloriesPer100g: 347, proteinPer100g: 6, carbsPer100g: 53, fatPer100g: 14, rating: 1),
        FoodSeed(name: "冰淇淋", category: "零食", caloriesPer100g: 207, proteinPer100g: 3.5, carbsPer100g: 24, fatPer100g: 11, rating: 1),
        FoodSeed(name: "原味爆米花", category: "零食", caloriesPer100g: 387, proteinPer100g: 12, carbsPer100g: 78, fatPer100g: 4.5, rating: 2),
        FoodSeed(name: "能量棒", category: "零食", caloriesPer100g: 380, proteinPer100g: 10, carbsPer100g: 60, fatPer100g: 10, rating: 3),
        FoodSeed(name: "可乐", category: "饮料", caloriesPer100g: 42, proteinPer100g: 0, carbsPer100g: 10.6, fatPer100g: 0, rating: 1),
        FoodSeed(name: "橙汁", category: "饮料", caloriesPer100g: 45, proteinPer100g: 0.7, carbsPer100g: 10.4, fatPer100g: 0.2, rating: 3),
        FoodSeed(name: "啤酒", category: "饮料", caloriesPer100g: 43, proteinPer100g: 0.5, carbsPer100g: 3.6, fatPer100g: 0, rating: 1),
        FoodSeed(name: "黑咖啡", category: "饮料", caloriesPer100g: 1, proteinPer100g: 0.1, carbsPer100g: 0, fatPer100g: 0, rating: 5),
        FoodSeed(name: "奶茶", category: "饮料", caloriesPer100g: 60, proteinPer100g: 1, carbsPer100g: 9, fatPer100g: 2, rating: 1),
        FoodSeed(name: "拿铁", category: "饮料", caloriesPer100g: 45, proteinPer100g: 2.5, carbsPer100g: 4, fatPer100g: 2.5, rating: 3),
        FoodSeed(name: "运动饮料", category: "饮料", caloriesPer100g: 24, proteinPer100g: 0, carbsPer100g: 6, fatPer100g: 0, rating: 2),
        FoodSeed(name: "橄榄油", category: "油脂", caloriesPer100g: 884, proteinPer100g: 0, carbsPer100g: 0, fatPer100g: 100, rating: 2),
        FoodSeed(name: "花生油", category: "油脂", caloriesPer100g: 884, proteinPer100g: 0, carbsPer100g: 0, fatPer100g: 100, rating: 2),
        FoodSeed(name: "黄油", category: "油脂", caloriesPer100g: 717, proteinPer100g: 0.9, carbsPer100g: 0.1, fatPer100g: 81, rating: 1),
        FoodSeed(name: "沙拉酱（蛋黄）", category: "油脂", caloriesPer100g: 680, proteinPer100g: 1, carbsPer100g: 3, fatPer100g: 74, rating: 1),
        FoodSeed(name: "蜂蜜", category: "其他", caloriesPer100g: 321, proteinPer100g: 0.4, carbsPer100g: 82.4, fatPer100g: 0, rating: 2),
    ]
}

