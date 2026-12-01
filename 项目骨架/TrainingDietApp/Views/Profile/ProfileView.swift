//
//  ProfileView.swift
//  我的：身体资料 / 每日目标 / 健康数据 / 免责声明
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(HealthKitService.self) private var healthKit
    @Query private var profiles: [UserProfile]
    @Query private var goals: [UserGoals]

    private var profile: UserProfile? { profiles.first }
    private var goal: UserGoals? { goals.first }

    var body: some View {
        NavigationStack {
            List {
                profileSection
                goalsSection
                healthSection
                aboutSection
            }
            .navigationTitle("我的")
        }
    }

    // MARK: - 身体资料
    private var profileSection: some View {
        Section("身体资料") {
            if let profile {
                LabeledContent("性别", value: sexLabel(profile.sex))
                LabeledContent("年龄", value: "\(profile.age) 岁")
                LabeledContent("身高", value: "\(profile.heightCm.formatted(.number.precision(.fractionLength(1)))) cm")
                LabeledContent("体重", value: "\(profile.weightKg.formatted(.number.precision(.fractionLength(1)))) kg")
                LabeledContent("活动水平", value: activityLabel(profile.activityLevel))
                LabeledContent("目标", value: goalLabel(profile.goal))
                NavigationLink("编辑资料") { ProfileEditView() }
            } else {
                NavigationLink("填写身体资料") { ProfileEditView() }
            }
        }
    }

    // MARK: - 每日目标
    private var goalsSection: some View {
        Section("每日目标") {
            if let goal {
                LabeledContent("热量", value: "\(goal.dailyCalories) 千卡")
                LabeledContent("蛋白质", value: "\(Int(goal.dailyProtein)) 克")
                LabeledContent("碳水", value: "\(Int(goal.dailyCarbs)) 克")
                LabeledContent("脂肪", value: "\(Int(goal.dailyFat)) 克")
                LabeledContent("步数", value: "\(goal.stepsGoal) 步")
                NavigationLink("编辑目标") { GoalsEditView() }
            } else {
                NavigationLink("设置每日目标") { GoalsEditView() }
            }
        }
    }

    // MARK: - 健康数据
    private var healthSection: some View {
        Section("健康数据") {
            LabeledContent("HealthKit", value: healthKit.isAvailable ? "可用" : "设备不支持")
            Button("重新授权健康数据") {
                Task { try? await healthKit.requestAuthorization() }
            }
        }
    }

    // MARK: - 关于
    private var aboutSection: some View {
        Section("关于") {
            NavigationLink("免责声明") {
                Text("本 App 提供的信息仅供参考，不构成医疗建议。开始任何饮食或训练计划前，请咨询医生或注册营养师。")
                    .padding()
                    .navigationTitle("免责声明")
            }
        }
    }

    // MARK: - 枚举值 → 中文
    private func sexLabel(_ raw: String) -> String { Sex(rawValue: raw)?.label ?? raw }
    private func activityLabel(_ raw: Double) -> String { ActivityLevel(rawValue: raw)?.label ?? "—" }
    private func goalLabel(_ raw: String) -> String { BodyGoal(rawValue: raw)?.label ?? raw }
}

#Preview {
    ProfileView()
        .environment(HealthKitService())
        .modelContainer(for: [UserProfile.self, UserGoals.self])
}
