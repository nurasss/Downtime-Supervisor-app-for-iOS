import Foundation

protocol SparePartRepositoryProtocol {
    func fetchParts(for equipmentId: String) async throws -> [SparePart]
    func fetchAllParts() async throws -> [SparePart]
    func fetchRequestedParts() async throws -> [SparePart]
    func savePart(_ part: SparePart) async throws
    func updatePart(_ part: SparePart) async throws
    func nextUniqueIndex(catalogNumber: String, equipmentId: String) async throws -> Int
}
