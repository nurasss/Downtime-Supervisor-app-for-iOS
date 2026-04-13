import Foundation

struct AnalyticsResult {
    let mtbf: Double          // Mean Time Between Failures (hours)
    let mttr: Double          // Mean Time To Repair (hours)
    let ktg: Double           // Coefficient of Technical Readiness (0–1)
    let availability: Double  // Availability % (0–1)
    let tco: Double           // Total Cost of Ownership
}

struct CalculateAnalyticsUseCase {
    func execute(workOrders: [WorkOrder], spareParts: [SparePart]) -> AnalyticsResult {
        let closed = workOrders.filter { !$0.isActive }
        let failureCount = closed.count

        // Total labor hours as proxy for uptime/downtime
        let totalLaborHours = workOrders.reduce(0) { $0 + $1.laborHours }
        let totalRepairHours = closed.reduce(0) { $0 + $1.laborHours }

        let mtbf = ReliabilityAnalytics.calculateMTBF(
            uptime: totalLaborHours,
            failureCount: failureCount
        )
        let mttr = ReliabilityAnalytics.calculateMTTR(
            totalRepairHours: totalRepairHours,
            repairCount: max(failureCount, 1)
        )
        let ktg = ReliabilityAnalytics.calculateKTG(mtbf: mtbf, mttr: mttr)
        let tco = ReliabilityAnalytics.calculateTCO(spareParts: spareParts, laborCost: totalLaborHours * 50)

        return AnalyticsResult(
            mtbf: mtbf,
            mttr: mttr,
            ktg: ktg,
            availability: ktg,
            tco: tco
        )
    }
}

// MARK: - Reliability Formulas (ported from Android ReliabilityAnalytics.kt)

enum ReliabilityAnalytics {
    static func calculateMTBF(uptime: Double, failureCount: Int) -> Double {
        guard failureCount > 0 else { return uptime }
        return uptime / Double(failureCount)
    }

    static func calculateMTTR(totalRepairHours: Double, repairCount: Int) -> Double {
        guard repairCount > 0 else { return 0 }
        return totalRepairHours / Double(repairCount)
    }

    static func calculateKTG(mtbf: Double, mttr: Double) -> Double {
        let sum = mtbf + mttr
        guard sum > 0 else { return 0 }
        return mtbf / sum
    }

    static func calculateTCO(spareParts: [SparePart], laborCost: Double) -> Double {
        spareParts.reduce(0) { $0 + $1.cost } + laborCost
    }
}
