import UIKit
import FirebaseFirestore

class NuevoProductoViewController: UIViewController {
    
    @IBOutlet weak var codeTextField: UITextField!
    @IBOutlet weak var categoryTextField: UITextField!
        @IBOutlet weak var imageTextField: UITextField!
        @IBOutlet weak var nameTextField: UITextField!
        @IBOutlet weak var priceTextField: UITextField!
        @IBOutlet weak var providerTextField: UITextField!
        @IBOutlet weak var quantityTextField: UITextField!
        @IBOutlet weak var typeTextField: UITextField!
    
    private let db = Firestore.firestore()
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            view.addGestureRecognizer(tap)

       
    }
    
    @IBAction func addProductTapped(_ sender: UIButton) {
        saveProduct()
    }
    
    private func saveProduct() {

        guard
            let barcode = codeTextField.text, !barcode.isEmpty,
            let name = nameTextField.text, !name.isEmpty,
            let category = categoryTextField.text, !category.isEmpty,
            let provider = providerTextField.text, !provider.isEmpty,
            let imageUrl = imageTextField.text, !imageUrl.isEmpty,
            let priceText = priceTextField.text, let price = Double(priceText),
            let stockText = quantityTextField.text, let stock = Int(stockText),
            let unitType = typeTextField.text, !unitType.isEmpty
        else {
            print("Campos incompletos")
            return
        }

        let data: [String: Any] = [
            "barcode": barcode,
            "name": name,
            "category": category,
            "provider": provider,
            "price": price,
            "stock": stock,
            "unitType": unitType.lowercased(),
            "imageUrl": imageUrl,
            "active": true,
            "createdAt": Timestamp(date: Date())
        ]

        db.collection("products").addDocument(data: data) { error in
            if let error = error {
                print("Error guardando producto:", error.localizedDescription)
            } else {
                print("Producto guardado correctamente")
                self.dismiss(animated: true)
            }
        }
    }
    
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

    
    

    

    

}
