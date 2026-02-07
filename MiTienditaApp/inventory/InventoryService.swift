import Foundation
import FirebaseFirestore

final class InventoryService {

    private let db = Firestore.firestore()

    
    func obtenerStock(
        productId: String,
        completion: @escaping (Double) -> Void
    ) {

        db.collection("product_batches")
            .whereField("productId", isEqualTo: productId)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("Error obteniendo stock:", error.localizedDescription)
                    completion(0)
                    return
                }

                let total = snapshot?.documents.reduce(0.0) {
                    $0 + (($1["cantidad"] as? Double) ?? 0)
                } ?? 0

                completion(total)
            }
    }
}
