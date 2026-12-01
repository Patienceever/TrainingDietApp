//
//  RestTimerViewModel.swift
//  组间休息计时器：状态机 + 倒计时引擎。
//  用 endDate 作为唯一真值源，每次 tick 都从系统时间重算剩余量，彻底避免累计漂移。
//

import Foundation
import Observation

@Observable
final class RestTimerViewModel {

    // MARK: - 状态（SwiftUI 可观察）
    var totalSeconds: Int          // 本轮休息总时长（来自 ExerciseSet.restSeconds，默认 90）
    var remainingSeconds: Double   // 当前剩余秒数（含小数，供圆环平滑动画）
    var isRunning: Bool = false
    var isFinished: Bool = false

    /// 计时归零时的回调（由视图注入，触发震动/提示音）
    var onFinish: (() -> Void)?

    // MARK: - 预设
    static let presets = [30, 60, 90, 120, 180]

    // MARK: - 内部
    private var timer: Timer?
    private var endDate: Date?

    init(restSeconds: Int = 90) {
        let s = max(1, restSeconds)
        self.totalSeconds = s
        self.remainingSeconds = Double(s)
    }

    deinit { timer?.invalidate() }

    // MARK: - 派生值
    /// 剩余比例 0~1，用于进度环（满环 = 刚开始，空环 = 结束）
    var remainingFraction: Double {
        guard totalSeconds > 0 else { return 0 }
        return min(max(remainingSeconds / Double(totalSeconds), 0), 1)
    }

    /// 已消耗比例（可选：环从 0 涨到 1 时用 1 - remainingFraction）
    var elapsedFraction: Double { 1 - remainingFraction }

    var timeString: String {
        let total = Int(remainingSeconds.rounded(.up))
        let m = total / 60
        let s = total % 60
        return total >= 60 ? String(format: "%d:%02d", m, s) : String(format: "%d", s)
    }

    // MARK: - 控制
    func start() {
        guard !isRunning else { return }
        sync()
        if remainingSeconds <= 0 { remainingSeconds = Double(totalSeconds) }
        isFinished = false
        endDate = Date().addingTimeInterval(remainingSeconds)
        isRunning = true
        scheduleTick()
    }

    func pause() {
        guard isRunning else { return }
        sync()
        stopTimer()
        isRunning = false
    }

    /// 开始 / 暂停切换
    func toggle() {
        isRunning ? pause() : start()
    }

    func reset() {
        stopTimer()
        isRunning = false
        isFinished = false
        remainingSeconds = Double(totalSeconds)
    }

    /// 跳过本轮休息
    func skip() {
        stopTimer()
        isRunning = false
        remainingSeconds = 0
        finish()
    }

    /// 微调当前剩余时间（+15s / -15s）；同步调整本轮总时长，保证圆环比例一致
    func addSeconds(_ delta: Int) {
        sync()
        let newTotal = max(1, totalSeconds + delta)
        let newRemaining = max(0, remainingSeconds + Double(delta))
        totalSeconds = newTotal
        remainingSeconds = newRemaining
        if isRunning { endDate = Date().addingTimeInterval(newRemaining) }
        if newRemaining > 0 { isFinished = false }
    }

    /// 更换休息时长并回到起点（预设按钮用）
    func setDuration(_ seconds: Int) {
        let s = max(1, seconds)
        stopTimer()
        isRunning = false
        isFinished = false
        totalSeconds = s
        remainingSeconds = Double(s)
    }

    // MARK: - 内部
    private func sync() {
        if isRunning { remainingSeconds = remainingTime(at: Date()) }
    }

    private func remainingTime(at now: Date) -> Double {
        guard let end = endDate else { return remainingSeconds }
        return max(0, end.timeIntervalSince(now))
    }

    private func scheduleTick() {
        timer?.invalidate()
        let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        // .common 模式：用户滚动列表时计时器仍正常走秒
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard isRunning else { return }
        let left = remainingTime(at: Date())
        remainingSeconds = left
        if left <= 0 { finish() }
    }

    private func finish() {
        stopTimer()
        isRunning = false
        remainingSeconds = 0
        isFinished = true
        onFinish?()
    }
}
