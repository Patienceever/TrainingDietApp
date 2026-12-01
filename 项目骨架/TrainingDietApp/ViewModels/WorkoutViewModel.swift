//
//  WorkoutViewModel.swift
//  进行中训练的状态管理：记一组、算容量、结束落库 SwiftData。
//

import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class WorkoutViewModel {

    // MARK: - 表单输入（当前这一组的数值）
    var weightKg: Double = 20
    var reps: Int = 10
    var rpe: Int = 0                 // 0 = 未填
    var restSeconds: Int = 90        // 默认组间休息，来自 ExerciseSet.restSeconds

    // MARK: - 进行中的训练
    var currentExercise: Exercise?   // 当前动作模板（动作库完成前由入口传入/新建）
    private(set) var logs: [ExerciseLog] = []
    private(set) var startDate = Date()

    // MARK: - 派生值
    var totalVolume: Double {
        logs.flatMap { $0.sets }.reduce(0) { $0 + $1.weightKg * Double($1.reps) }
    }

    var totalSets: Int {
        logs.reduce(0) { $0 + $1.sets.count }
    }

    var durationSeconds: Int {
        max(0, Int(Date().timeIntervalSince(startDate)))
    }

    // MARK: - 记一组
    /// 把当前表单数值记成一组，追加到当前动作对应的日志里。
    func addSet() {
        guard let exercise = currentExercise else { return }
        let log: ExerciseLog
        if let last = logs.last, last.exercise?.name == exercise.name {
            log = last
        } else {
            log = ExerciseLog(sortOrder: logs.count, exercise: exercise)
            logs.append(log)
        }
        let set = ExerciseSet(setNumber: log.sets.count + 1,
                              weightKg: weightKg,
                              reps: reps,
                              rpe: rpe,
                              restSeconds: restSeconds)
        log.sets.append(set)
    }

    // MARK: - 落库
    /// 结束训练：把整棵对象图插入 context 并保存。
    func save(context: ModelContext, name: String = "训练") {
        guard let exercise = currentExercise, !logs.isEmpty else { return }

        // 动作模板若尚未入库（本次新建）则一并插入；已入库的模板不重复插入
        if exercise.modelContext == nil {
            context.insert(exercise)
        }
        // 显式插入每个节点，避免依赖隐式插入行为
        for log in logs {
            for set in log.sets { context.insert(set) }
            context.insert(log)
        }

        let session = WorkoutSession(name: name,
                                     date: startDate,
                                     durationSeconds: durationSeconds,
                                     notes: "",
                                     logs: logs,
                                     totalVolume: totalVolume)
        context.insert(session)
        do {
            try context.save()
            reset()
        } catch {
            // 保存失败：保留现场（logs 不清空），便于排查/重试
            print("保存训练失败: \(error)")
        }
    }

    // MARK: - 重置
    func reset() {
        logs = []
        startDate = Date()
        weightKg = 20
        reps = 10
        rpe = 0
        restSeconds = 90
    }
}
