//
//  ExerciseSet.swift
//  一组：重量 / 次数 / RPE / 组间休息，隶属于某个 ExerciseLog
//

import Foundation
import SwiftData

@Model
final class ExerciseSet {
    var setNumber: Int
    var weightKg: Double
    var reps: Int
    var rpe: Int                // 1~10 主观强度，0 表示未填
    var restSeconds: Int        // 本组之后的组间休息秒数
    var log: ExerciseLog?       // 反向关系：属于哪个动作日志

    init(setNumber: Int,
         weightKg: Double = 0,
         reps: Int = 0,
         rpe: Int = 0,
         restSeconds: Int = 90) {
        self.setNumber = setNumber
        self.weightKg = weightKg
        self.reps = reps
        self.rpe = rpe
        self.restSeconds = restSeconds
    }
}
