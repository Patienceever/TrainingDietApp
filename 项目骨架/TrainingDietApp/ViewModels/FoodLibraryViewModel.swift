//
//  FoodLibraryViewModel.swift
//  食物库筛选状态：搜索 + 分类 二维过滤（食物选择器与食物库管理页共用）。
//

import Foundation
import Observation

@MainActor
@Observable
final class FoodLibraryViewModel {

    var searchText = ""
    var selectedCategory: String? = nil    // nil = 全部分类

    /// 按「分类 + 搜索词」过滤食物列表（搜索词匹配名称/分类）。
    func filtered(_ foods: [FoodItem]) -> [FoodItem] {
        foods.filter { f in
            let matchCategory = selectedCategory == nil || f.category == selectedCategory
            let matchSearch = searchText.isEmpty
                || f.name.localizedCaseInsensitiveContains(searchText)
                || f.category.localizedCaseInsensitiveContains(searchText)
            return matchCategory && matchSearch
        }
    }
}

