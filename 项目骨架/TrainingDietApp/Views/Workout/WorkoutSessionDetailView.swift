//
//  WorkoutSessionDetailView.swift
//  训练历史详情：一场训练的动作分组、每组明细、容量与 1RM 估算，可删除。
//

import SwiftUI
import SwiftData

struct WorkoutSessionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let session: WorkoutSession

    @State private var showDeleteConfirm = false

    /// 按训练顺序排序的动作日志
    private var sortedLogs: [ExerciseLog] {
        session.logs.sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        List {
            summarySection
            ForEach(sortedLogs) { log in
                exerciseLogSection(log)
            }
        }
        .navigationTitle(session.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .confirmationDialog("删除本次训练？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("删除", role: .destructive) { delete() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后不可恢复，关联的动作与组记录会一并删除（动作模板保留）。")
        }
    }

    // MARK: - 概览
    private var summarySection: some View {
        Section("概览") {
            LabeledContent("日期", value: session.date.formatted(date: .long, time: .shortened))
            LabeledContent("时长", value: durationText(session.durationSeconds))
            LabeledContent("总组数", value: "\(session.totalSets) 组")
            LabeledContent("训练容量", value: volumeText(session.totalVolume))
            if !session.notes.isEmpty {
                LabeledContent("备注", value: session.notes)
            }
        }
    }

    // MARK: - 单个动作
    @ViewBuilder
    private func exerciseLogSection(_ log: ExerciseLog) -> some View {
        let s = summary(for: log)
        Section {
            ForEach(sortedSets(log)) { set in
                setRow(set)
            }
        } header: {
            VStack(alignment: .leading, spacing: 4) {
                Text(log.exercise?.name ?? "动作")
                    .font(.headline)
                Text("\(log.exercise?.muscleGroup ?? "其他") · \(log.exercise?.equipment ?? "自重") · \(s.totalSets) 组 · \(volumeText(s.volume))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if s.bestOneRM > 0 {
                    Text("估算 1RM ≈ \(oneRMText(s.bestOneRM))")
                        .font(.caption)
                        .foregroundStyle(.tint)
                }
            }
            .textCase(nil)
            .padding(.vertical, 4)
        }
    }

    private func setRow(_ set: ExerciseSet) -> some View {
        HStack {
            Text("第 \(set.setNumber) 组")
            Spacer()
            Text("\(set.weightKg.formatted(.number.precision(.fractionLength(0...1)))) kg × \(set.reps)")
                .monospacedDigit()
            if set.rpe > 0 {
                Text("RPE \(set.rpe)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.subheadline)
    }

    // MARK: - 派生数据
    private struct LogSummary {
        let totalSets: Int
        let volume: Double
        let bestOneRM: Double
    }

    private func summary(for log: ExerciseLog) -> LogSummary {
        let sets = log.sets
        let volume = WorkoutSession.volume(of: sets)
        let best = sets
            .filter { $0.weightKg > 0 && $0.reps > 0 }
            .map { OneRepMaxCalculator.epley(weightKg: $0.weightKg, reps: $0.reps) }
            .max() ?? 0
        return LogSummary(totalSets: sets.count, volume: volume, bestOneRM: best)
    }

    private func sortedSets(_ log: ExerciseLog) -> [ExerciseSet] {
        log.sets.sorted { $0.setNumber < $1.setNumber }
    }

    // MARK: - 删除
    private func delete() {
        context.delete(session)
        try? context.save()
        dismiss()
    }

    // MARK: - 格式化
    private func durationText(_ s: Int) -> String {
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 { return "\(h) 小时 \(m) 分" }
        if m > 0 { return "\(m) 分 \(sec) 秒" }
        return "\(sec) 秒"
    }

    private func volumeText(_ v: Double) -> String {
        "\(v.formatted(.number.precision(.fractionLength(0...1)))) kg"
    }

    private func oneRMText(_ v: Double) -> String {
        v.formatted(.number.precision(.fractionLength(1)))
    }
}

#Preview {
    NavigationStack {
        WorkoutSessionDetailView(session: WorkoutSession(name: "胸日", durationSeconds: 3660, totalVolume: 2450))
    }
    .modelContainer(for: [WorkoutSession.self, ExerciseLog.self, ExerciseSet.self, Exercise.self])
}
