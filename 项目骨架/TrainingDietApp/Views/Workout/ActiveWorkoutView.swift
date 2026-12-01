//
//  ActiveWorkoutView.swift
//  训练进行中：记录每组重量/次数/RPE → 组间休息计时 → 结束后落库 SwiftData。
//

import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var workout = WorkoutViewModel()
    @State private var timer = RestTimerViewModel(restSeconds: 90)
    @State private var autoStartRest = true
    @State private var showFinishConfirm = false

    let exercise: Exercise

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(exercise.name)
                    .font(.title2.bold())
                    .padding(.top, 8)
                Text("\(exercise.muscleGroup) · \(exercise.equipment)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                RestTimerView(timer: timer)

                setForm

                Button(action: logSet) {
                    Text("记一组")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal)

                setList
            }
            .padding(.bottom, 24)
        }
        .navigationTitle("训练进行中")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("结束") { showFinishConfirm = true }
            }
        }
        .confirmationDialog("结束本次训练？", isPresented: $showFinishConfirm, titleVisibility: .visible) {
            Button("保存并结束") { finish(save: true) }
            Button("不保存，直接结束", role: .destructive) { dismiss() }
            Button("继续训练", role: .cancel) {}
        } message: {
            Text("已记录 \(workout.totalSets) 组，总容量 \(Int(workout.totalVolume)) kg")
        }
        .onAppear {
            // 直接使用动作库传入的动作模板（已入库的模板在保存时不会重复插入）
            workout.currentExercise = exercise
        }
    }

    // MARK: - 记一组表单
    private var setForm: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                metric(title: "重量 (kg)", step: 2.5, range: 0...500, value: $workout.weightKg) {
                    Text(workout.weightKg.formatted(.number.precision(.fractionLength(1))))
                        .font(.title3.bold()).monospacedDigit()
                }
                metric(title: "次数", step: 1, range: 0...100, value: $workout.reps) {
                    Text("\(workout.reps)")
                        .font(.title3.bold()).monospacedDigit()
                }
            }
            .padding(.horizontal)

            HStack {
                Text("RPE（主观强度）")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("RPE", selection: $workout.rpe) {
                    Text("未填").tag(0)
                    ForEach(1...10, id: \.self) { n in Text("\(n)").tag(n) }
                }
                .pickerStyle(.menu)
            }
            .padding(.horizontal)

            HStack {
                Text("组间休息")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                ForEach(RestTimerViewModel.presets, id: \.self) { s in
                    Button("\(s)s") { setRest(s) }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .tint(workout.restSeconds == s ? .green : .accentColor)
                }
            }
            .padding(.horizontal)

            Toggle("记一组后自动开始休息", isOn: $autoStartRest)
                .font(.subheadline)
                .padding(.horizontal)
        }
    }

    // MARK: - 已记组列表
    @ViewBuilder
    private var setList: some View {
        if workout.totalSets > 0 {
            VStack(alignment: .leading, spacing: 10) {
                Divider()
                Text("已完成 \(workout.totalSets) 组 · 容量 \(Int(workout.totalVolume)) kg")
                    .font(.subheadline.bold())
                    .padding(.horizontal)

                ForEach(workout.logs) { log in
                    ForEach(log.sets) { set in
                        HStack {
                            Text(log.exercise?.name ?? "动作")
                            Text("第 \(set.setNumber) 组")
                                .foregroundStyle(.secondary)
                            if set.rpe > 0 {
                                Text("RPE \(set.rpe)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(set.weightKg.formatted(.number.precision(.fractionLength(1)))) kg × \(set.reps)")
                                .monospacedDigit()
                        }
                        .font(.footnote)
                        .padding(.horizontal)
                    }
                }
            }
        }
    }

    // MARK: - 动作
    private func setRest(_ s: Int) {
        workout.restSeconds = s
        timer.setDuration(s)
    }

    private func logSet() {
        workout.addSet()
        timer.setDuration(workout.restSeconds)
        if autoStartRest { timer.start() }
    }

    private func finish(save: Bool) {
        if save {
            workout.save(context: context, name: exercise.name)
        }
        dismiss()
    }

    // MARK: - 通用数值输入（Stepper，兼容 Int 与 Double）
    private func metric<Value: Strideable>(title: String,
                                           step: Value.Stride,
                                           range: ClosedRange<Value>,
                                           value: Binding<Value>,
                                           @ViewBuilder label: () -> some View) -> some View {
        VStack(spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Stepper(value: value, in: range, step: step) {
                label()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        ActiveWorkoutView(exercise: Exercise(name: "杠铃卧推", muscleGroup: "胸", equipment: "杠铃"))
    }
    .modelContainer(for: [WorkoutSession.self, ExerciseLog.self, ExerciseSet.self, Exercise.self])
}
