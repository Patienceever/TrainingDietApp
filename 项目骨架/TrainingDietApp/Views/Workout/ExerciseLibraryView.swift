//
//  ExerciseLibraryView.swift
//  动作库：按肌群/器械筛选 + 搜索 + 自建动作入口；点动作进入训练。
//

import SwiftUI
import SwiftData

struct ExerciseLibraryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    @State private var vm = ExerciseLibraryViewModel()
    @State private var showAddCustom = false

    /// 过滤后按肌群分组，并按 Exercise.muscleGroups 的顺序排序。
    private var grouped: [(key: String, value: [Exercise])] {
        let filtered = vm.filtered(allExercises)
        let groups = Dictionary(grouping: filtered, by: { $0.muscleGroup })
        let order = Exercise.muscleGroups
        return groups.sorted { a, b in
            let ia = order.firstIndex(of: a.key) ?? order.count
            let ib = order.firstIndex(of: b.key) ?? order.count
            return ia < ib
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            filterBar
            Divider()
            List {
                ForEach(grouped, id: \.key) { group in
                    Section(group.key) {
                        ForEach(group.value) { exercise in
                            NavigationLink {
                                ActiveWorkoutView(exercise: exercise)
                            } label: {
                                row(exercise)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                if exercise.isCustom {
                                    Button("删除", role: .destructive) {
                                        delete(exercise)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .overlay {
                if grouped.isEmpty {
                    ContentUnavailableView("没有匹配的动作", systemImage: "dumbbell",
                                           description: Text("试试清除筛选，或点右上角「+」自定义动作"))
                }
            }
        }
        .searchable(text: $vm.searchText, prompt: "搜索动作")
        .navigationTitle("动作库")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddCustom = true
                } label: {
                    Label("自定义动作", systemImage: "plus.circle")
                }
            }
        }
        .sheet(isPresented: $showAddCustom) {
            AddCustomExerciseView()
        }
    }

    // MARK: - 行
    private func row(_ exercise: Exercise) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                Text(exercise.equipment)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if exercise.isCustom {
                Text("自建")
                    .font(.caption2)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.15), in: Capsule())
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - 筛选栏（肌群 + 器械 两行胶囊）
    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip("全部肌群", isSelected: vm.selectedMuscleGroup == nil) {
                        vm.selectedMuscleGroup = nil
                    }
                    ForEach(Exercise.muscleGroups, id: \.self) { g in
                        filterChip(g, isSelected: vm.selectedMuscleGroup == g) {
                            vm.selectedMuscleGroup = g
                        }
                    }
                }
                .padding(.horizontal)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip("全部器械", isSelected: vm.selectedEquipment == nil) {
                        vm.selectedEquipment = nil
                    }
                    ForEach(Exercise.equipments, id: \.self) { e in
                        filterChip(e, isSelected: vm.selectedEquipment == e) {
                            vm.selectedEquipment = e
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 6)
    }

    private func filterChip(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground),
                            in: Capsule())
                .foregroundStyle(isSelected ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 删除自建动作
    private func delete(_ exercise: Exercise) {
        context.delete(exercise)
        try? context.save()
    }
}

#Preview {
    NavigationStack {
        ExerciseLibraryView()
    }
    .modelContainer(for: [Exercise.self, ExerciseLog.self, ExerciseSet.self, WorkoutSession.self])
}
