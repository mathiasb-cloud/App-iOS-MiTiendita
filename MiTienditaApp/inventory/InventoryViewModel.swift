import Foundation
import FirebaseFirestore

final class InventoryViewModel {

    private lazy var db = Firestore.firestore()

    private(set) var products: [Product] = []
    private(set) var filtered: [Product] = []
    
    private(set) var stockPorProducto: [String: Double] = [:]


    var selectedCategory: String = "todos"
    var searchText: String = ""

    // 🔹 Cargar inventario
    func load(completion: @escaping () -> Void) {

        db.collection("products")
            .whereField("active", isEqualTo: true)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("Error inventario:", error.localizedDescription)
                    return
                }

                guard let documents = snapshot?.documents else { return }

                // 1️⃣ Cargar productos SIN stock
                self.products = documents.map { doc in
                    let data = doc.data()

                    let code = data["barcode"] as? String ?? doc.documentID
                    let name = data["name"] as? String ?? ""
                    let category = data["category"] as? String ?? ""

                    let price: Double = {
                        if let d = data["price"] as? Double { return d }
                        if let i = data["price"] as? Int { return Double(i) }
                        return 0
                    }()

                    let unitType = data["unitType"] as? String ?? "unidad"
                    let imageUrl = data["imageUrl"] as? String ?? ""

                    return Product(
                        id: doc.documentID,
                        code: code,
                        name: name,
                        category: category,
                        unitType: unitType,
                        imageUrl: imageUrl,
                        price: price
                    )

                }

                // 2️⃣ Calcular stock real por producto (desde product_batches)
                let group = DispatchGroup()

                for index in self.products.indices {
                    group.enter()

                    let productId = self.products[index].id

                    self.obtenerStockPorLotes(productId: productId) { stock in
                        self.stockPorProducto[productId] = stock
                        group.leave()
                    }
                }

                // 3️⃣ Aplicar filtros cuando todo termine
                group.notify(queue: .main) {
                    self.applyFilters()
                    completion()
                }
            }
    }

    // 🔹 Sumar stock desde product_batches
    private func obtenerStockPorLotes(
        productId: String,
        completion: @escaping (Double) -> Void
    ) {

        db.collection("product_batches")
            .whereField("productId", isEqualTo: productId)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("❌ Error stock por lotes:", error.localizedDescription)
                    completion(0)
                    return
                }

                let total = snapshot?.documents.reduce(0.0) {
                    let cantidad = $1["cantidad"] as? Double ?? 0
                    return $0 + cantidad
                } ?? 0

                completion(total)
            }
    }

    // 🔹 Filtros
    func applyFilters() {
        var result = products

        if selectedCategory != "todos" {
            result = result.filter {
                $0.category.lowercased() == selectedCategory.lowercased()
            }
        }

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(q) ||
                $0.code.lowercased().contains(q)
            }
        }

        filtered = result
    }
}
