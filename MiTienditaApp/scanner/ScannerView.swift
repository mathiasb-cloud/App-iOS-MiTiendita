import SwiftUI
import AVFoundation
import AudioToolbox
import FirebaseFirestore

final class ScannerView: NSObject,
                         ObservableObject,
                         AVCaptureMetadataOutputObjectsDelegate {

    // MARK: - Estado
    @Published var cart: [CartItem] = []

    private let session = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?

    private var lastCode: String?
    private var lastScanTime = Date()

    // 🔥 lazy para evitar crash de Firebase
    private lazy var db = Firestore.firestore()

    // MARK: - Cámara
    func setupCamera() {
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device)
        else { return }

        session.beginConfiguration()

        if session.inputs.isEmpty {
            session.addInput(input)
        }

        if session.outputs.isEmpty {
            let output = AVCaptureMetadataOutput()
            session.addOutput(output)
            output.setMetadataObjectsDelegate(self, queue: .main)
            output.metadataObjectTypes = [.ean13, .ean8, .code128, .code39]
        }

        session.commitConfiguration()
    }

    func startSession() {
        guard !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
        }
    }

    func stopSession() {
        if session.isRunning {
            session.stopRunning()
        }
    }

    func cameraPreview() -> AVCaptureVideoPreviewLayer {
        if let previewLayer { return previewLayer }

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        previewLayer = preview
        return preview
    }

    // MARK: - Scan
    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let readable = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let code = readable.stringValue else { return }

        let now = Date()
        if code == lastCode && now.timeIntervalSince(lastScanTime) < 1.5 {
            return
        }

        lastCode = code
        lastScanTime = now

        AudioServicesPlaySystemSound(1057)
        fetchProduct(code: code)
    }

    // MARK: - Producto
    private func fetchProduct(code: String) {

        db.collection("products")
            .whereField("barcode", isEqualTo: code)
            .whereField("active", isEqualTo: true)
            .limit(to: 1)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("❌ Error producto:", error.localizedDescription)
                    return
                }

                guard let doc = snapshot?.documents.first else {
                    DispatchQueue.main.async {
                        self.addUnknownProduct(code: code)
                    }
                    return
                }

                let data = doc.data()

                let price: Double = {
                    if let d = data["price"] as? Double { return d }
                    if let i = data["price"] as? Int { return Double(i) }
                    return 0
                }()

                let product = Product(
                    id: doc.documentID,
                    code: code,
                    name: data["name"] as? String ?? "Sin nombre",
                    category: data["category"] as? String ?? "",
                    unitType: data["unitType"] as? String ?? "unidad",
                    imageUrl: data["imageUrl"] as? String ?? "",
                    price: price
                )

                // 🔥 VALIDAR STOCK REAL
                self.obtenerStockReal(productId: product.id) { stock in
                    DispatchQueue.main.async {
                        if stock <= 0 {
                            self.notificarSinStock(product.name)
                        } else {
                            self.addToCart(product)
                        }
                    }
                }
            }
    }

    private func addUnknownProduct(code: String) {
        cart.append(
            CartItem(
                id: code,
                product: Product(
                    id: code,
                    code: code,
                    name: "Producto no registrado",
                    category: "otros",
                    unitType: "unidad",
                    imageUrl: "",
                    price: 0
                ),
                quantity: 1
            )
        )
    }

    // MARK: - Stock real (desde product_batches)
    private func obtenerStockReal(
        productId: String,
        completion: @escaping (Double) -> Void
    ) {
        db.collection("product_batches")
            .whereField("productId", isEqualTo: productId)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("❌ Error stock:", error.localizedDescription)
                    completion(0)
                    return
                }

                let stock = snapshot?.documents.reduce(0.0) {
                    let cantidad = $1["cantidad"] as? Double ?? 0
                    return $0 + cantidad
                } ?? 0

                completion(stock)
            }
    }

    // MARK: - Aviso sin stock
    private func notificarSinStock(_ nombre: String) {
        AudioServicesPlaySystemSound(1053) // sonido error
        print("⚠️ SIN STOCK:", nombre)
    }

    // MARK: - Carrito
    private func addToCart(_ product: Product) {
        if let index = cart.firstIndex(where: { $0.product.id == product.id }) {
            cart[index].quantity += 1
        } else {
            cart.append(
                CartItem(
                    id: product.id,
                    product: product,
                    quantity: 1
                )
            )
        }
    }

    // MARK: - Totales
    func totalAmount() -> Double {
        cart.reduce(0) {
            $0 + ($1.product.price * Double($1.quantity))
        }
    }

    func clearCart() {
        cart.removeAll()
    }

    // MARK: - Confirmar venta (🔥 RESTA STOCK)
    func confirmSale(completion: @escaping () -> Void) {

        guard !cart.isEmpty else { return }

        let saleRef = db.collection("sales").document()

        let saleData: [String: Any] = [
            "date": Timestamp(date: Date()),
            "total": totalAmount(),
            "items": cart.map {
                [
                    "productId": $0.product.id,
                    "code": $0.product.code,
                    "name": $0.product.name,
                    "category": $0.product.category, 
                    "price": $0.product.price,
                    "quantity": $0.quantity
                ]
            }

        ]

        db.runTransaction({ transaction, errorPointer -> Any? in

            // 1️⃣ Guardar venta
            transaction.setData(saleData, forDocument: saleRef)

            // 2️⃣ RESTAR stock con batch negativo
            for item in self.cart {

                let batchRef = self.db
                    .collection("product_batches")
                    .document()

                transaction.setData([
                    "productId": item.product.id,
                    "cantidad": -Double(item.quantity), // 🔥 NEGATIVO
                    "tipo": "venta",
                    "ventaId": saleRef.documentID,
                    "createdAt": Timestamp()
                ], forDocument: batchRef)
            }

            return nil

        }) { _, error in
            if let error = error {
                print("❌ Error venta:", error.localizedDescription)
                return
            }

            DispatchQueue.main.async {
                self.clearCart()
                completion()
            }
        }
    }
}
