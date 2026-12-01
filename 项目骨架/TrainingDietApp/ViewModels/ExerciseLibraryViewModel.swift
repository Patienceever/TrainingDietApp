//
//  ExerciseLibraryViewModel.swift
//  动作库筛选状态：搜索 / 肌群 / 器械 三维过滤。
//

import Foundation
import Observation

@MainActor
@Observable
final class ExerciseLibraryViewModel {

    var searchText = ""
    var selectedMuscleGroup: String? = nil    // nil = 全部肌群
    var selectedEquipment: String? = nil       // nil = 全部器械

    /// 按「肌群 + 器械 + 搜索词」过滤动作列表（搜索词同时匹配名称/肌群/器械）。
    func filtered(_ exercises: [Exercise]) -> [Exercise] {
        exercises.filter { e in
            let matchGroup = selectedMuscleGroup == nil || e.muscleGroup == selectedMuscleGroup
            let matchEquip = selectedEquipment == nil || e.equipment == selectedEquipment
            let matchSearch = searchText.isEmpty
                || e.name.localizedCaseInsensitiveContains(searchText)
                || e.muscleGroup.localizedCaseInsensitiveContains(searchText)
                || e.equipment.localizedCaseInsensitiveContains(searchText)
            return matchGroup && matchEquip && matchSearch
        }
    }
}
