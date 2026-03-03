import Foundation
import HealthKit

class HealthKitManager {
    static let shared = HealthKitManager()
    let healthStore = HKHealthStore()
    
    // Define the data types we want to read
    private let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    
    private init() {}
    
    /// Requests authorization to read step count data
    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }
        
        // We only need read access for now
        let readTypes: Set<HKObjectType> = [stepCountType]
        
        try await healthStore.requestAuthorization(toShare: [], read: readTypes)
    }
    
    /// Queries the total step count for the last 24 hours
    func queryStepCount() async throws -> Double {
        return try await withCheckedThrowingContinuation { continuation in
            let now = Date()
            let past24Hours = Calendar.current.date(byAdding: .hour, value: -24, to: now)!
            
            let predicate = HKQuery.predicateForSamples(
                withStart: past24Hours,
                end: now,
                options: .strictStartDate
            )
            
            let query = HKStatisticsQuery(
                quantityType: stepCountType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let result = result, let sum = result.sumQuantity() else {
                    // No data available, return 0 steps
                    continuation.resume(returning: 0.0)
                    return
                }
                
                let steps = sum.doubleValue(for: HKUnit.count())
                continuation.resume(returning: steps)
            }
            
            healthStore.execute(query)
        }
    }
}

enum HealthKitError: Error {
    case notAvailable
}
