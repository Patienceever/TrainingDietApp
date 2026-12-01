//
//  WorkoutSession.swift
//  一次训练：日期、名称、时长、动作日志、总容量
//

import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var name: String
    var date: Date
    var durationSeconds: Int
    var notes: String
    @Relationship(deleteRule: .cascade, inverse: \ExerciseLog.session) var logs: [ExerciseLog] = []
    var totalVolume: Double     // 训练容量 = Σ(重量×次数)

    init(name: String = "训练",
         date: Date = .now,
         durationSeconds: Int = 0,
         notes: String = "",
         logs: [ExerciseLog] = [],
         totalVolume: Double = 0) {
        self.name = name
        self.date = date
        self.durationSeconds = durationSeconds
        self.notes = notes
        self.logs = logs
        self.totalVolume = totalVolume
    }

    /// 组数
    var totalSets: Int { logs.reduce(0) { $0 + $1.sets.count } }

    /// 训练容量 = Σ(重量 × 次数)
    static func volume(of sets: [ExerciseSet]) -> Double {
        sets.reduce(0) { $0 + $1.weightKg * Double($1.reps) }
    }
}
