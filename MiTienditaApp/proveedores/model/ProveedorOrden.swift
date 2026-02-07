//
//  ProveedorOrden.swift
//  jefferson_proveedores
//
//  Created by DAMII on 16/12/25.
//

import Foundation
struct ProveedorOrden {

    let id: String
    let userId: String
    let proveedorId: String

    let estado: ProveedorOrdenEstado

    let fechaPedido: Date
    let fechaPreferidaEntrega: Date
    let fechaConfirmacion: Date?
    let fechaEntrega: Date?

    let items: [ProveedorOrdenItem]

    let total: Double
}

enum ProveedorOrdenEstado: String {
    case pendiente
    case confirmada
    case enProceso
    case entregada
    case cancelada
}
