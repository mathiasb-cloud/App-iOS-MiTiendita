//
//  Proveedor.swift
//  jefferson_proveedores
//
//  Created by DAMII on 16/12/25.
//

import Foundation
struct Proveedor {
    let id: String
    let userId: String
    // Datos principales
    let nombre: String
    let telefono: String
    let direccion: String
    // Estado del proveedor
    let estado: ProveedorEstado

    // Fechas
    let createdAt: Date
}


enum ProveedorEstado: String {
    case activo
    case inactivo
}
