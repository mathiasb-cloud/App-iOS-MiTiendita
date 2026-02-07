//
//  ProveedorProductos.swift
//  MiTiendita
//
//  Created by DAMII on 20/12/25.
//

import Foundation
struct ProveedorProductos {

    let id: String            // id del documento
    let proveedorId: String   // proveedor dueño
    let productId: String     // producto asociado

    let nombreProducto: String
    let precioUnitario: Double

    let createdAt: Date
 
}
