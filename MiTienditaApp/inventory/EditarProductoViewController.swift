import UIKit
import FirebaseFirestore

final class EditarProductoViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var nombreTextField: UITextField!
    @IBOutlet weak var categoriaTextField: UITextField!
    @IBOutlet weak var unidadTextField: UITextField!      
    @IBOutlet weak var stockTextField: UITextField!
    @IBOutlet weak var imageUrlTextField: UITextField!

    // MARK: - Props
    var producto: Product!

    private lazy var db = Firestore.firestore()
    private var stockActual: Double = 0

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Editar producto"
        cargarDatos()
        cargarStockActual()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            view.addGestureRecognizer(tap)
    }
    
    
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

    // MARK: - Cargar datos actuales
    private func cargarDatos() {
        nombreTextField.text = producto.name
        categoriaTextField.text = producto.category
        unidadTextField.text = producto.unitType        // 👈 STRING
        imageUrlTextField.text = producto.imageUrl
    }

    // MARK: - Stock real desde product_batches
    private func cargarStockActual() {
        db.collection("product_batches")
            .whereField("productId", isEqualTo: producto.id)
            .getDocuments { snapshot, _ in

                self.stockActual = snapshot?.documents.reduce(0.0) {
                    $0 + (($1["cantidad"] as? Double) ?? 0)
                } ?? 0

                DispatchQueue.main.async {
                    self.stockTextField.text = String(self.stockActual)
                }
            }
    }

    // MARK: - Guardar producto
    @IBAction func guardarTapped(_ sender: UIButton) {

        guard
            let nombre = nombreTextField.text, !nombre.isEmpty,
            let categoria = categoriaTextField.text, !categoria.isEmpty,
            let unidad = unidadTextField.text, !unidad.isEmpty,
            let imageUrl = imageUrlTextField.text,
            let stockText = stockTextField.text,
            let nuevoStock = Double(stockText)
        else {
            print("⚠️ Datos inválidos")
            return
        }

        // 1️⃣ Actualizar metadata del producto
        let productData: [String: Any] = [
            "name": nombre,
            "category": categoria,
            "unitType": unidad,        // 👈 STRING
            "imageUrl": imageUrl
        ]

        db.collection("products")
            .document(producto.id)
            .updateData(productData) { error in

                if let error = error {
                    print("❌ Error producto:", error.localizedDescription)
                    return
                }

                // 2️⃣ Ajustar stock SOLO si cambió
                let diferencia = nuevoStock - self.stockActual

                guard diferencia != 0 else {
                    self.navigationController?.popViewController(animated: true)
                    return
                }

                self.crearAjusteStock(diferencia: diferencia)
            }
    }

    // MARK: - Ajuste de stock (batch)
    private func crearAjusteStock(diferencia: Double) {

        db.collection("product_batches").addDocument(data: [
            "productId": producto.id,
            "cantidad": diferencia,
            "tipo": "ajuste_manual",
            "createdAt": Timestamp()
        ]) { error in

            if let error = error {
                print("❌ Error stock:", error.localizedDescription)
                return
            }

            self.navigationController?.popViewController(animated: true)
        }
    }
}
