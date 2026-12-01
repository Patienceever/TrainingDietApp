//
//  RestTimerView.swift
//  组间休息计时器组件：圆环进度 + 大字号倒计时 + 控制按钮 + 时长预设。
//

import SwiftUI
import UIKit

struct RestTimerView: View {
    var timer: RestTimerViewModel   // @Observable：body 读取其属性即自动观察

    var body: some View {
        VStack(spacing: 24) {
            ring
            controls
            adjustAndPresets
        }
        .padding()
        .onChange(of: timer.isFinished) { _, finished in
            if finished {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }

    // MARK: - 圆环 + 倒计时
    private var ring: some View {
        ZStack {
            Circle()
                .stroke(Color(.systemGray5), lineWidth: 14)

            Circle()
                .trim(from: 0, to: CGFloat(timer.remainingFraction))
                .stroke(ringColor, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.1), value: timer.remainingSeconds)

            VStack(spacing: 6) {
                Text(timer.timeString)
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text(timer.isFinished ? "休息结束" : "组间休息")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 260, height: 260)
        .padding(.vertical, 8)
    }

    private var ringColor: Color {
        if timer.isFinished { return .red }
        if timer.isRunning { return .green }
        return .orange
    }

    // MARK: - 主控制
    private var controls: some View {
        HStack(spacing: 28) {
            Button { timer.reset() } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2)
            }

            Button { timer.toggle() } label: {
                Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 28, weight: .bold))
                    .frame(width: 76, height: 76)
                    .background(timer.isRunning ? Color.orange : Color.green, in: Circle())
                    .foregroundStyle(.white)
            }

            Button { timer.skip() } label: {
                Image(systemName: "forward.end.fill")
                    .font(.title2)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 微调 + 预设
    private var adjustAndPresets: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                Button { timer.addSeconds(-15) } label: {
                    Label("−15s", systemImage: "minus.circle")
                }
                Button { timer.addSeconds(15) } label: {
                    Label("+15s", systemImage: "plus.circle")
                }
            }
            .buttonStyle(.bordered)

            HStack(spacing: 8) {
                ForEach(RestTimerViewModel.presets, id: \.self) { s in
                    Button("\(s)s") {
                        timer.setDuration(s)
                    }
                    .buttonStyle(.bordered)
                    .tint(timer.totalSeconds == s && !timer.isRunning ? .green : .accentColor)
                }
            }
        }
    }
}

#Preview {
    RestTimerView(timer: RestTimerViewModel(restSeconds: 90))
}
