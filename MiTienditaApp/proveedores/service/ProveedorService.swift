//
//  ProveedorService.swift
//  jefferson_proveedores
//
//  Created by DAMII on 16/12/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class ProveedorService {

    private lazy var db = Firestore.firestore()

    // 🔹 Obtener proveedores del usuario actual
    func fetchProviders(completion: @escaping ([Proveedor]) -> Void) {

        guard let userId = Auth.auth().currentUser?.uid else {
            completion([])
            return
        }

        db.collection("proveedores")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("❌ Error Firestore:", error.localizedDescription)
                    completion([])
                    return
                }

                let proveedores: [Proveedor] = snapshot?.documents.compactMap { doc in
                    let data = doc.data()

                    // Estado con valor por defecto
                    let estadoString = data["estado"] as? String ?? ProveedorEstado.activo.rawValue
                    let estado = ProveedorEstado(rawValue: estadoString) ?? .activo

                    return Proveedor(
                        id: doc.documentID,
                        userId: data["userId"] as? String ?? "",
                        nombre: data["nombre"] as? String ?? "",
                        telefono: data["telefono"] as? String ?? "",
                        direccion: data["direccion"] as? String ?? "",
                        estado: estado,
                        createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
                    )
                } ?? []

                completion(proveedores)
            }
    }

    // 🔹 Crear proveedor
    func crearProveedor(
        nombre: String,
        telefono: String,
        direccion: String,
        completion: @escaping (Bool) -> Void
    ) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }

        let data: [String: Any] = [
            "userId": userId,
            "nombre": nombre,
            "telefono": telefono,
            "direccion": direccion,
            "estado": ProveedorEstado.activo.rawValue,
            "createdAt": Timestamp()
        ]

        db.collection("proveedores").addDocument(data: data) { error in
            completion(error == nil)
        }
    }
    
    func validarEliminarProveedor(
         proveedorId: String,
         completion: @escaping (Bool) -> Void
     ) {
         db.collection("proveedorOrdenes")
             .whereField("proveedorId", isEqualTo: proveedorId)
             .limit(to: 1)
             .getDocuments { snapshot, _ in
                 completion(snapshot?.documents.isEmpty ?? true)
             }
     }

     func eliminarProveedor(proveedorId: String) {
         db.collection("proveedores").document(proveedorId).delete()
     }

     func cambiarEstadoProveedor(
         proveedorId: String,
         estado: ProveedorEstado
     ) {
         db.collection("proveedores")
             .document(proveedorId)
             .updateData(["estado": estado.rawValue])
     }

     func editarProveedor(
         proveedorId: String,
         nombre: String,
         telefono: String,
         direccion: String
     ) {
         db.collection("proveedores")
             .document(proveedorId)
             .updateData([
                 "nombre": nombre,
                 "telefono": telefono,
                 "direccion": direccion
             ])
     }

}
