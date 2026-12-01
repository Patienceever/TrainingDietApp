//
//  ProfileFormView.swift
//  可复用身体资料表单：性别/年龄/身高/体重/活动水平/目标 + 实时热量预估
//  引导页与「我的→编辑资料」共用。
//

import SwiftUI

struct ProfileFormView: View {
    @Bindable var vm: ProfileViewModel

    var body: some View {
        Form {
            Section("身体资料") {
                Picker("性别", selection: $vm.sex) {
                    Text("男").tag(Sex.male)
                    Text("女").tag(Sex.female)
                }
                .pickerStyle(.segmented)

                Stepper(value: $vm.age, in: 10...100) {
                    Text("年龄：\(vm.age) 岁")
                }
                Stepper(value: $vm.heightCm, in: 120...230, step: 0.5) {
                    Text("身高：\(vm.heightCm.formatted(.number.precision(.fractionLength(1)))) cm")
                }
                Stepper(value: $vm.weightKg, in: 30...200, step: 0.5) {
                    Text("体重：\(vm.weightKg.formatted(.number.precision(.fractionLength(1)))) kg")
                }
            }

            Section("活动水平") {
                Picker("活动水平", selection: $vm.activityLevel) {
                    ForEach(ActivityLevel.allCases, id: \.self) { level in
                        Text(level.label).tag(level)
                    }
                }
                .pickerStyle(.navigationLink)
            }

            Section("目标") {
                Picker("目标", selection: $vm.goal) {
                    ForEach(BodyGoal.allCases, id: \.self) { goal in
                        Text(goal.label).tag(goal)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("计算结果（Mifflin-St Jeor）") {
                LabeledContent("基础代谢 BMR", value: "\(Int(vm.bmr)) 千卡")
                LabeledContent("每日总消耗 TDEE", value: "\(Int(vm.tdee)) 千卡")
                LabeledContent("目标摄入", value: "\(Int(vm.targetCalories)) 千卡")
                LabeledContent("蛋白质", value: "\(Int(vm.macros.proteinGrams)) 克")
                LabeledContent("碳水", value: "\(Int(vm.macros.carbsGrams)) 克")
                LabeledContent("脂肪", value: "\(Int(vm.macros.fatGrams)) 克")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ProfileFormView(vm: ProfileViewModel())
    }
}
