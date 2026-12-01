//
//  OnboardingView.swift
//  首次启动三步引导：欢迎 → 身体资料 → 健康授权（可选）
//  完成时把 UserProfile + UserGoals（按 Mifflin-St Jeor 计算）写入 SwiftData。
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Binding var isOnboarding: Bool
    @Environment(HealthKitService.self) private var healthKit
    @Environment(\.modelContext) private var context

    @State private var step: Step = .welcome
    @State private var vm = ProfileViewModel()
    @State private var isAuthorizing = false

    enum Step { case welcome, profile, health }

    var body: some View {
        VStack(spacing: 0) {
            progressBar
            Group {
                switch step {
                case .welcome: welcomeView
                case .profile: profileView
                case .health: healthView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - 进度条
    private var progressBar: some View {
        HStack(spacing: 8) {
            ForEach(Step.allCases.indices, id: \.self) { i in
                Capsule()
                    .fill(i <= currentStepIndex ? Color.accentColor : Color.secondary.opacity(0.25))
                    .frame(height: 4)
            }
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .animation(.easeInOut(duration: 0.2), value: step)
    }

    private var currentStepIndex: Int {
        switch step {
        case .welcome: return 0
        case .profile: return 1
        case .health: return 2
        }
    }

    // MARK: - 第 1 步：欢迎
    private var welcomeView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("训练记录与热量计算")
                .font(.largeTitle.bold())
            Text("先花 1 分钟填好身体资料，帮你算出每天该吃多少、练多少。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                step = .profile
            } label: {
                Text("开始")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }

    // MARK: - 第 2 步：身体资料
    private var profileView: some View {
        VStack(spacing: 0) {
            ProfileFormView(vm: vm)
            Button {
                step = .health
            } label: {
                Text("下一步")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }

    // MARK: - 第 3 步：健康授权
    private var healthView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 56))
                .foregroundStyle(.pink)
            Text("连接健康 App（可选）")
                .font(.title2.bold())
            Text("授权后可读取步数、活动消耗、体重、身高，并把训练消耗与饮食热量写回健康 App。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                authorizeAndFinish()
            } label: {
                HStack {
                    if isAuthorizing { ProgressView() }
                    Text("授权健康数据并开始")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isAuthorizing)

            Button("跳过，稍后再说") {
                finish()
            }
            .buttonStyle(.borderless)
        }
        .padding()
    }

    // MARK: - 收尾
    private func authorizeAndFinish() {
        isAuthorizing = true
        Task {
            try? await healthKit.requestAuthorization()
            isAuthorizing = false
            finish()
        }
    }

    private func finish() {
        // 首次启动落库：身体资料 + 按资料算出的每日目标
        context.insert(vm.makeProfile())
        context.insert(vm.makeGoals())
        try? context.save()
        isOnboarding = false
    }
}

extension OnboardingView.Step: CaseIterable {}

#Preview {
    OnboardingView(isOnboarding: .constant(true))
        .environment(HealthKitService())
        .modelContainer(for: [UserProfile.self, UserGoals.self])
}
