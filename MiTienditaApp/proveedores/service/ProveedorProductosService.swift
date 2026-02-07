//
//  ProveedorProductosService.swift
//  MiTiendita
//
//  Created by DAMII on 20/12/25.
//

import Foundation

import FirebaseFirestore
import FirebaseAuth

class ProveedorProductosService {

    private lazy var db = Firestore.firestore()


    // MARK: - Crear relaciones proveedor-productos (MASIVO)
      func agregarProductos(
          proveedorId: String,
          productos: [Product],
          completion: @escaping (Bool) -> Void
      ) {
          guard let userId = Auth.auth().currentUser?.uid else {
              completion(false)
              return
          }

          let batch = db.batch()

          productos.forEach { producto in
              let docRef = db.collection("proveedorProductos").document()

              let data: [String: Any] = [
                  "userId": userId,
                  "proveedorId": proveedorId,
                  "productId": producto.id,
                  "nombreProducto": producto.name,
                  "precioUnitario": producto.price,
                  "createdAt": Timestamp()
              ]

              batch.setData(data, forDocument: docRef)
          }

          batch.commit { error in
              if let error = error {
                  print("❌ Error batch proveedorProductos:", error.localizedDescription)
                  completion(false)
              } else {
                  completion(true)
              }
          }
      }

      // MARK: - Obtener productos de un proveedor
      func fetchProductosPorProveedor(
          proveedorId: String,
          completion: @escaping ([ProveedorProductos]) -> Void
      ) {
          guard let userId = Auth.auth().currentUser?.uid else {
              completion([])
              return
          }

          db.collection("proveedorProductos")
              .whereField("userId", isEqualTo: userId)
              .whereField("proveedorId", isEqualTo: proveedorId)
              .getDocuments { snapshot, error in

                  if let error = error {
                      print("❌ Error Firestore:", error.localizedDescription)
                      completion([])
                      return
                  }

                  let productos: [ProveedorProductos] = snapshot?.documents.compactMap { doc in
                      let data = doc.data()

                      return ProveedorProductos(
                          id: doc.documentID,
                          proveedorId: data["proveedorId"] as? String ?? "",
                          productId: data["productId"] as? String ?? "",
                          nombreProducto: data["nombreProducto"] as? String ?? "",
                          precioUnitario: data["precioUnitario"] as? Double ?? 0,
                          createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
                      )
                  } ?? []

                  completion(productos)
              }
      }

      // MARK: - Crear producto individual para proveedor
      func crearProductoProveedor(
          proveedorId: String,
          producto: Product,
          completion: @escaping (Bool) -> Void
      ) {
          guard let userId = Auth.auth().currentUser?.uid else {
              completion(false)
              return
          }

          let data: [String: Any] = [
              "userId": userId,
              "proveedorId": proveedorId,
              "productId": producto.id,
              "nombreProducto": producto.name,
              "precioUnitario": producto.price,
              "createdAt": Timestamp()
          ]

          db.collection("proveedorProductos").addDocument(data: data) { error in
              completion(error == nil)
          }
      }

      // MARK: - Eliminar un producto de un proveedor
      func eliminarProductoProveedor(
          proveedorProductoId: String,
          completion: @escaping (Bool) -> Void
      ) {
          db.collection("proveedorProductos")
              .document(proveedorProductoId)
              .delete { error in
                  completion(error == nil)
              }
      }

      // MARK: - Eliminar todos los productos de un proveedor
      func eliminarTodosPorProveedor(
          proveedorId: String,
          completion: @escaping (Bool) -> Void
      ) {
          guard let userId = Auth.auth().currentUser?.uid else {
              completion(false)
              return
          }

          db.collection("proveedorProductos")
              .whereField("userId", isEqualTo: userId)
              .whereField("proveedorId", isEqualTo: proveedorId)
              .getDocuments { snapshot, error in

                  if let error = error {
                      print("❌ Error:", error.localizedDescription)
                      completion(false)
                      return
                  }

                  let batch = self.db.batch()
                  snapshot?.documents.forEach { batch.deleteDocument($0.reference) }

                  batch.commit { error in
                      completion(error == nil)
                  }
              }
      }
  }
