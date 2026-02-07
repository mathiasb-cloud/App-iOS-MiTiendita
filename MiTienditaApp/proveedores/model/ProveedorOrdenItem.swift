//
//  ProveedorOrdenItem.swift
//  MiTiendita
//
//  Created by DAMII on 18/12/25.
//

import Foundation
struct ProveedorOrdenItem {
    let productId: String
    let nombreProducto: String
    let precioUnitario: Double
    let cantidad: Double
    let fechaVencimiento: Date

    var total: Double {
        precioUnitario * cantidad
    }
}


