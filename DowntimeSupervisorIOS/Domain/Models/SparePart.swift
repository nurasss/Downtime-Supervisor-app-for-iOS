import Foundation

struct SparePart: Identifiable, Codable, Hashable {
    let id: String
    let catalogNumber: String
    let name: String
    let uniqueIndex: Int
    let equipmentId: String
    let installationDate: Date?
    let lifeSpanActual: Double
    let lifeSpanPlanned: Double
    let cost: Double
    let status: SparePartStatus

    var displayName: String { "\(name) #\(uniqueIndex)" }

    var lifespanDeviation: Double {
        guard lifeSpanPlanned > 0 else { return 0 }
        return (lifeSpanActual / lifeSpanPlanned) * 100
    }
}
