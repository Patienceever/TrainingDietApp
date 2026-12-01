//
//  ProfileEditView.swift
//  编辑身体资料；保存时同步重算每日目标（热量/宏量）。
//

import SwiftUI
import SwiftData

struct ProfileEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    @Query private var goals: [UserGoals]

    @State private var vm = ProfileViewModel()
    @State private var didLoad = false

    var body: some View {
        ProfileFormView(vm: vm)
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                }
            }
            .onAppear {
                guard !didLoad else { return }
                didLoad = true
                if let profile = profiles.first { vm.load(from: profile) }
            }
    }

    private func save() {
        let profile: UserProfile
        if let existing = profiles.first {
            profile = existing
        } else {
            profile = vm.makeProfile()
            context.insert(profile)
        }
        profile.sex = vm.sex.rawValue
        profile.age = vm.age
        profile.heightCm = vm.heightCm
        profile.weightKg = vm.weightKg
        profile.activityLevel = vm.activityLevel.rawValue
        profile.goal = vm.goal.rawValue

        // 同步重算每日目标（编辑资料即重新推导目标；手动微调请去「编辑目标」）
        let target = vm.makeGoals()
        if let existingGoal = goals.first {
            existingGoal.dailyCalories = target.dailyCalories
            existingGoal.dailyProtein = target.dailyProtein
            existingGoal.dailyCarbs = target.dailyCarbs
            existingGoal.dailyFat = target.dailyFat
            existingGoal.stepsGoal = target.stepsGoal
        } else {
            context.insert(target)
        }

        try? context.save()
        dismiss()
    }
}

#Preview {
    NavigationStack {
        ProfileEditView()
    }
    .modelContainer(for: [UserProfile.self, UserGoals.self])
}
