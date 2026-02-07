import Foundation

struct CategorySales: Identifiable {
    let id = UUID()
    let category: String
    let total: Double
}
