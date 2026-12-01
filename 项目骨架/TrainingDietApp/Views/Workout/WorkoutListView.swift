//
//  WorkoutListView.swift
//  训练：历史列表（可删除）+ 开始训练入口
//

import SwiftUI
import SwiftData

struct WorkoutListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            List {
                ForEach(sessions) { session in
                    NavigationLink {
                        WorkoutSessionDetailView(session: session)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(session.name).font(.headline)
                                Text("\(session.totalSets) 组 · \(session.date.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(session.totalVolume.formatted(.number.precision(.fractionLength(0...1)))) kg")
                                .font(.subheadline)
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button("删除", role: .destructive) {
                            delete(session)
                        }
                    }
                }
            }
            .overlay {
                if sessions.isEmpty {
                    ContentUnavailableView("还没有训练记录", systemImage: "dumbbell",
                                           description: Text("点击开始训练，记录你的第一组"))
                }
            }
            .navigationTitle("训练")
            .toolbar {
                NavigationLink {
                    ExerciseLibraryView()
                } label: {
                    Label("开始训练", systemImage: "plus")
                }
            }
        }
    }

    private func delete(_ session: WorkoutSession) {
        context.delete(session)
        try? context.save()
    }
}

#Preview {
    WorkoutListView()
        .modelContainer(for: [WorkoutSession.self, ExerciseLog.self, ExerciseSet.self, Exercise.self])
}
