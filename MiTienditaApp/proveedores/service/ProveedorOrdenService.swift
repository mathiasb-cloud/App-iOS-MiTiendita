//
//  ProveedorOrdenService.swift
//  MiTiendita
//
//  Created by DAMII on 19/12/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

final class ProveedorOrdenService {

    // 🔥 IMPORTANTE: lazy para evitar crash de Firebase
    private lazy var db = Firestore.firestore()
    private var listener: ListenerRegistration?

    // MARK: - Crear orden (con transacción + contador)
    func crearOrden(
        _ orden: ProveedorOrden,
        completion: @escaping (Bool) -> Void
    ) {

        let counterRef = db.collection("proveedorCounters")
            .document(orden.proveedorId)

        let ordenesRef = db.collection("ordenesProveedor")

        db.runTransaction({ transaction, errorPointer -> Any? in

            // 1️⃣ Obtener contador actual
            let counterSnapshot: DocumentSnapshot
            do {
                counterSnapshot = try transaction.getDocument(counterRef)
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }

            let ultimoNumero = counterSnapshot.data()?["ultimoNumeroOrden"] as? Int ?? 0
            let nuevoNumero = ultimoNumero + 1

            // 2️⃣ Actualizar contador
            transaction.setData(
                ["ultimoNumeroOrden": nuevoNumero],
                forDocument: counterRef,
                merge: true
            )

            // 3️⃣ Crear orden
            let ordenData: [String: Any] = [
                "userId": orden.userId,
                "proveedorId": orden.proveedorId,
                "numeroOrden": nuevoNumero,
                "estado": orden.estado.rawValue,
                "fechaPedido": Timestamp(date: orden.fechaPedido),
                "fechaPreferidaEntrega": Timestamp(date: orden.fechaPreferidaEntrega),
                "total": orden.total,
                "items": orden.items.map {
                    [
                        "productId": $0.productId,
                        "nombreProducto": $0.nombreProducto,
                        "precioUnitario": $0.precioUnitario,
                        "cantidad": $0.cantidad,
                        "total": $0.total
                    ]
                }
            ]

            let nuevaOrdenRef = ordenesRef.document()
            transaction.setData(ordenData, forDocument: nuevaOrdenRef)

            return nil

        }) { _, error in
            completion(error == nil)
        }
    }

    // MARK: - Obtener órdenes por proveedor
    func obtenerOrdenesProveedor(
        proveedorId: String,
        completion: @escaping ([ProveedorOrden]) -> Void
    ) {

        guard let userId = Auth.auth().currentUser?.uid else {
            completion([])
            return
        }

        db.collection("ordenesProveedor")
            .whereField("userId", isEqualTo: userId)
            .whereField("proveedorId", isEqualTo: proveedorId)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("❌ Error obteniendo órdenes:", error.localizedDescription)
                    completion([])
                    return
                }

                let ordenes = snapshot?.documents.compactMap { doc -> ProveedorOrden? in
                    let data = doc.data()

                    guard
                        let estadoRaw = data["estado"] as? String,
                        let estado = ProveedorOrdenEstado(rawValue: estadoRaw),
                        let fechaPedido = (data["fechaPedido"] as? Timestamp)?.dateValue(),
                        let fechaPreferida = (data["fechaPreferidaEntrega"] as? Timestamp)?.dateValue(),
                        let total = data["total"] as? Double,
                        let itemsData = data["items"] as? [[String: Any]]
                    else { return nil }

                    let items = itemsData.map {
                        ProveedorOrdenItem(
                            productId: $0["productId"] as? String ?? "",
                            nombreProducto: $0["nombreProducto"] as? String ?? "",
                            precioUnitario: $0["precioUnitario"] as? Double ?? 0,
                            cantidad: $0["cantidad"] as? Double ?? 0,
                            fechaVencimiento: Date()
                        )
                    }

                    return ProveedorOrden(
                        id: doc.documentID,
                        userId: userId,
                        proveedorId: proveedorId,
                        estado: estado,
                        fechaPedido: fechaPedido,
                        fechaPreferidaEntrega: fechaPreferida,
                        fechaConfirmacion: nil,
                        fechaEntrega: nil,
                        items: items,
                        total: total
                    )
                } ?? []

                completion(
                    ordenes.sorted { $0.fechaPedido > $1.fechaPedido }
                )
            }
    }

    // MARK: - Actualizar estado de orden + SUMAR STOCK AL ENTREGAR
    func actualizarEstadoOrden(
        orden: ProveedorOrden,
        nuevoEstado: ProveedorOrdenEstado,
        completion: @escaping (Bool) -> Void
    ) {

        let ordenRef = db.collection("ordenesProveedor")
            .document(orden.id)

        db.runTransaction({ transaction, errorPointer -> Any? in

            var updateData: [String: Any] = [
                "estado": nuevoEstado.rawValue
            ]

            if nuevoEstado == .confirmada {
                updateData["fechaConfirmacion"] = Timestamp(date: Date())
            }

            if nuevoEstado == .entregada {
                updateData["fechaEntrega"] = Timestamp(date: Date())
            }

            transaction.updateData(updateData, forDocument: ordenRef)

            // 🔥 SOLO AL ENTREGAR → SUMAR STOCK (product_batches)
            if nuevoEstado == .entregada {
                for item in orden.items {

                    let batchRef = self.db
                        .collection("product_batches")
                        .document()

                    transaction.setData([
                        "productId": item.productId,
                        "proveedorId": orden.proveedorId,
                        "ordenId": orden.id,
                        "cantidad": item.cantidad, // POSITIVO
                        "createdAt": Timestamp()
                    ], forDocument: batchRef)
                }
            }

            return nil

        }) { _, error in
            completion(error == nil)
        }
    }

    // MARK: - Contar órdenes por proveedor
    func contarOrdenesProveedor(
        proveedorId: String,
        completion: @escaping (Int) -> Void
    ) {

        guard let userId = Auth.auth().currentUser?.uid else {
            completion(0)
            return
        }

        db.collection("ordenesProveedor")
            .whereField("userId", isEqualTo: userId)
            .whereField("proveedorId", isEqualTo: proveedorId)
            .getDocuments { snapshot, _ in
                completion(snapshot?.documents.count ?? 0)
            }
    }

    // MARK: - Listener: órdenes pendientes (para Resumen)
    func listenOrdenesPendientesCount(
        completion: @escaping (Int) -> Void
    ) {

        guard let userId = Auth.auth().currentUser?.uid else {
            completion(0)
            return
        }

        listener = db.collection("ordenesProveedor")
            .whereField("userId", isEqualTo: userId)
            .whereField("estado", isEqualTo: ProveedorOrdenEstado.pendiente.rawValue)
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("❌ Error Firestore:", error.localizedDescription)
                    completion(0)
                    return
                }

                completion(snapshot?.documents.count ?? 0)
            }
    }

    func removeListener() {
        listener?.remove()
        listener = nil
    }
}
