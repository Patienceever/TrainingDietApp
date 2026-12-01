//
//  RootView.swift
//  主 Tab 导航：仪表盘 / 训练 / 饮食 / 我的
//  首次启动在 modelContainer 内弹全屏引导（引导页需要写 UserProfile/UserGoals）。
//

import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context

    // 首次启动显示引导，完成后置为 false
    @AppStorage("isOnboarding") private var isOnboarding = true

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("仪表盘", systemImage: "gauge.with.dots.needle.50percent") }
            WorkoutListView()
                .tabItem { Label("训练", systemImage: "dumbbell.fill") }
            NutritionView()
                .tabItem { Label("饮食", systemImage: "fork.knife") }
            ProfileView()
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
        .task {
            // 首次启动播种内置动作库与食物库（幂等：非空则跳过）
            ExerciseLibrary.seedIfNeeded(context: context)
            FoodLibrary.seedIfNeeded(context: context)
        }
        .fullScreenCover(isPresented: $isOnboarding) {
            OnboardingView(isOnboarding: $isOnboarding)
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [FoodItem.self, FoodEntry.self, UserProfile.self, UserGoals.self,
                              Exercise.self, ExerciseLog.self, ExerciseSet.self, WorkoutSession.self])
}
