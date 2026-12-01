//
//  Exercise.swift
//  动作模板：名称 / 肌群 / 器械
//

import Foundation
import SwiftData

@Model
final class Exercise {
    var name: String
    var muscleGroup: String     // 胸/背/肩/二头/三头/腿/臀/小腿/核心/前臂/全身/有氧/其他
    var equipment: String       // 杠铃/哑铃/壶铃/器械/绳索/自重/弹力带/药球/其他
    var isCustom: Bool          // 用户自建动作

    init(name: String,
         muscleGroup: String = "其他",
         equipment: String = "自重",
         isCustom: Bool = false) {
        self.name = name
        self.muscleGroup = muscleGroup
        self.equipment = equipment
        self.isCustom = isCustom
    }

    static let muscleGroups = ["胸", "背", "肩", "二头", "三头", "腿", "臀", "小腿", "核心", "前臂", "全身", "有氧", "其他"]
    static let equipments = ["杠铃", "哑铃", "壶铃", "器械", "绳索", "自重", "弹力带", "药球", "其他"]
}
