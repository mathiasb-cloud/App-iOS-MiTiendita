import UIKit
import SwiftUI
import Firebase


enum SalesPeriod {
    case day
    case week
}

class SalesStatsViewModel: ObservableObject {

    @Published var salesByCategory: [String: Double] = [:]

    var isEmpty: Bool {
        salesByCategory.isEmpty
    }

    private lazy var db = Firestore.firestore()

    func loadSales(period: SalesPeriod) {

        let calendar = Calendar.current
        let now = Date()

        let startDate: Date = {
            switch period {
            case .day:
                return calendar.startOfDay(for: now)
            case .week:
                return calendar.date(byAdding: .day, value: -7, to: now)!
            }
        }()

        db.collection("sales")
            .whereField("date", isGreaterThanOrEqualTo: Timestamp(date: startDate))
            .getDocuments { snapshot, error in

                if let error = error {
                    print("❌ Error ventas:", error)
                    DispatchQueue.main.async {
                        self.salesByCategory = [:]
                    }
                    return
                }

                var grouped: [String: Double] = [:]

                snapshot?.documents.forEach { doc in
                    let data = doc.data()
                    let items = data["items"] as? [[String: Any]] ?? []

                    for item in items {
                        let category = item["category"] as? String ?? "Otros"
                        let price = item["price"] as? Double ?? 0
                        let quantity = item["quantity"] as? Int ?? 0

                        grouped[category, default: 0] += price * Double(quantity)
                    }
                }

                DispatchQueue.main.async {
                    self.salesByCategory = grouped
                }
            }
    }


}

