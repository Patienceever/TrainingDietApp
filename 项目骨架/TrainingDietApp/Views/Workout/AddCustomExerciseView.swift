//
//  AddCustomExerciseView.swift
//  自定义动作：用户补齐动作库缺口（名称 + 肌群 + 器械）。
//

import SwiftUI
import SwiftData

struct AddCustomExerciseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""
    @State private var muscleGroup = "胸"
    @State private var equipment = "自重"

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("动作信息") {
                    TextField("动作名称，如：绳索三头下压", text: $name)
                }
                Section("肌群") {
                    Picker("肌群", selection: $muscleGroup) {
                        ForEach(Exercise.muscleGroups, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                }
                Section("器械") {
                    Picker("器械", selection: $equipment) {
                        ForEach(Exercise.equipments, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle("自定义动作")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }
        context.insert(Exercise(name: trimmedName,
                                muscleGroup: muscleGroup,
                                equipment: equipment,
                                isCustom: true))
        try? context.save()
        dismiss()
    }
}

#Preview {
    AddCustomExerciseView()
        .modelContainer(for: [Exercise.self])
}
