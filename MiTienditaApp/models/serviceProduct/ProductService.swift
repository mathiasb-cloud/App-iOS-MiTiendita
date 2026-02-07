import FirebaseFirestore

final class ProductService {

    private lazy var db = Firestore.firestore()
    private var listener: ListenerRegistration?

    /// Escucha cuántos productos tienen stock bajo
    func listenLowStockProductsCount(
        threshold: Double = 5,
        completion: @escaping (Int) -> Void
    ) {

        listener = db.collection("product_batches")
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("❌ Error Firestore:", error.localizedDescription)
                    completion(0)
                    return
                }

                guard let documents = snapshot?.documents else {
                    completion(0)
                    return
                }

                // 🔹 Calcular stock total por producto
                var stockPorProducto: [String: Double] = [:]

                for doc in documents {
                    let productId = doc["productId"] as? String ?? ""
                    let cantidad = doc["cantidad"] as? Double ?? 0
                    stockPorProducto[productId, default: 0] += cantidad
                }

                // 🔻 Contar productos con stock bajo
                let lowStockCount = stockPorProducto.values.filter {
                    $0 <= threshold
                }.count

                completion(lowStockCount)
            }
    }

    func removeListener() {
        listener?.remove()
        listener = nil
    }
}
