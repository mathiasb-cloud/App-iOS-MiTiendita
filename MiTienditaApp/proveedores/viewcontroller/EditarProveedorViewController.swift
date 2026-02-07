//
//  EditarProveedorViewController.swift
//  MiTiendita
///Users/damii/Documents/Tienda 18 diciembre/MiTiendita 6/MiTiendita/inventory/InventoryViewController.swift
//  Created by DAMII on 18/12/25.
//

import UIKit



protocol EditarProveedorDelegate: AnyObject {
    func proveedorActualizado(_ proveedor: Proveedor)
}

class EditarProveedorViewController: UIViewController {

    @IBOutlet weak var nombreProveedorLabel: UITextField!
    
    @IBOutlet weak var telefonoProveedorLabel: UITextField!
    
    @IBOutlet weak var direccionProveedorLabel: UITextField!

    weak var delegate: EditarProveedorDelegate?
    
    
    var proveedor: Proveedor!
    let proveedorService = ProveedorService()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Editar Proveedor"
                cargarDatos()
    }
    
    func cargarDatos() {
        nombreProveedorLabel.text = proveedor.nombre
        telefonoProveedorLabel.text = proveedor.telefono
        direccionProveedorLabel.text = proveedor.direccion
    }
    
    @IBAction func guardarButton(_ sender: Any) {
        guard
            let nombre = nombreProveedorLabel.text,
            let telefono = telefonoProveedorLabel.text,
            let direccion = direccionProveedorLabel.text
        else { return }

        proveedorService.editarProveedor(
            proveedorId: proveedor.id,
            nombre: nombre,
            telefono: telefono,
            direccion: direccion
        )
        // ✅ Creamos el proveedor actualizado EN MEMORIA
        let proveedorActualizado = Proveedor(
            id: proveedor.id,
            userId: proveedor.userId,
            nombre: nombre,
            telefono: telefono,
            direccion: direccion,
            estado: proveedor.estado,
            createdAt: proveedor.createdAt
        )

        // 🔔 Avisamos al detalle
        delegate?.proveedorActualizado(proveedorActualizado)

        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func cancelarButton(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
}
