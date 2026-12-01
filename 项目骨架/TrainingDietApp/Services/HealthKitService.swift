//
//  HealthKitService.swift
//  HealthKit 读写封装（async/await）
//  注意：Info.plist 必须配 NSHealthShareUsageDescription / NSHealthUpdateUsageDescription
//

import Foundation
import HealthKit
import Observation

@MainActor
@Observable
final class HealthKitService {

    private let store = HKHealthStore()

    var stepsToday: Double = 0
    var activeEnergyToday: Double = 0
    var bodyMass: Double = 0

    enum HealthError: LocalizedError {
        case notAvailable
        var errorDescription: String? { "当前设备不支持 HealthKit" }
    }

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private static func quantityType(_ id: HKQuantityTypeIdentifier) -> HKQuantityType {
        // 这些标识符始终有效，可安全强解包
        HKQuantityType.quantityType(forIdentifier: id)!
    }

    /// 请求读写授权
    func requestAuthorization() async throws {
        guard isAvailable else { throw HealthError.notAvailable }

        let read: Set<HKObjectType> = [
            Self.quantityType(.stepCount),
            Self.quantityType(.activeEnergyBurned),
            Self.quantityType(.heartRate),
            Self.quantityType(.bodyMass),
            Self.quantityType(.height),
        ]

        let share: Set<HKSampleType> = [
            Self.quantityType(.activeEnergyBurned),
            Self.quantityType(.bodyMass),
            Self.quantityType(.dietaryEnergyConsumed),
            Self.quantityType(.dietaryProtein),
            Self.quantityType(.dietaryCarbohydrates),
            Self.quantityType(.dietaryFatTotal),
        ]

        try await store.requestAuthorization(toShare: share, read: read)
    }

    /// 查询当日累计量（步数、活动消耗）
    func fetchToday(_ identifier: HKQuantityTypeIdentifier,
                    unit: HKUnit,
                    options: HKStatisticsOptions = .cumulativeSum) async throws -> Double {
        guard isAvailable else { throw HealthError.notAvailable }

        let type = Self.quantityType(identifier)
        let start = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)

        let descriptor = HKStatisticsQueryDescriptor(
            predicate: .quantitySample(type: type, predicate: predicate),
            options: options
        )
        let result = try await descriptor.result(for: store)
        return result?.sumQuantity()?.doubleValue(for: unit) ?? 0
    }

    /// 查询最近一次离散值（体重、身高）
    func fetchLatest(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit) async throws -> Double {
        guard isAvailable else { throw HealthError.notAvailable }

        let type = Self.quantityType(identifier)
        let predicate = HKQuery.predicateForSamples(withStart: .distantPast, end: .now, options: .strictEndDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: type, predicate: predicate)],
            sortDescriptors: [sort],
            limit: 1
        )
        let samples = try await descriptor.result(for: store)
        guard let sample = samples.first as? HKQuantitySample else { return 0 }
        return sample.quantity.doubleValue(for: unit)
    }

    /// 刷新仪表盘数据（授权未通过时静默失败）
    func refreshDailyStats() async {
        do {
            stepsToday = try await fetchToday(.stepCount, unit: .count())
            activeEnergyToday = try await fetchToday(.activeEnergyBurned, unit: .kilocalorie())
            bodyMass = try await fetchLatest(.bodyMass, unit: .gramUnit(with: .kilo))
        } catch {
            // 忽略：未授权 / 无数据
        }
    }

    /// 写入一个数量样本（消耗、体重、饮食热量等）
    func saveQuantity(_ value: Double,
                      unit: HKUnit,
                      identifier: HKQuantityTypeIdentifier,
                      date: Date = .now) async throws {
        guard isAvailable else { throw HealthError.notAvailable }

        let type = Self.quantityType(identifier)
        let quantity = HKQuantity(unit: unit, doubleValue: value)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)
        try await store.save(sample)
    }
}
