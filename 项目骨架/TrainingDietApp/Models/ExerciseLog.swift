//
//  ExerciseLog.swift
//  一次训练中某个动作的记录：指向动作模板 Exercise，含多组 ExerciseSet。
//  引入它是为了让「一次训练含多个动作、每个动作含多组」关系正确，避免扁平结构。
//

import Foundation
import SwiftData

@Model
final class ExerciseLog {
    var sortOrder: Int                      // 该动作在本场训练中的顺序
    var exercise: Exercise?                 // 指向动作模板（模板可复用，不随日志删除）
    @Relationship(deleteRule: .cascade, inverse: \ExerciseSet.log) var sets: [ExerciseSet] = []
    var session: WorkoutSession?            // 反向关系：属于哪场训练

    init(sortOrder: Int, exercise: Exercise?) {
        self.sortOrder = sortOrder
        self.exercise = exercise
    }
}
