//
//  NuevoProveedorViewController.swift
//  jefferson_proveedores
//
//  Created by DAMII on 16/12/25.
//

import UIKit

class NuevoProveedorViewController: UIViewController {
    
    @IBOutlet weak var nombreTextField: UITextField!
    
    @IBOutlet weak var telefonoTextField: UITextField!
    
    @IBOutlet weak var direccionTextField: UITextField!
    
    @IBOutlet weak var proveedorImageView: UIImageView!
    
    let proveedorService = ProveedorService()

     override func viewDidLoad() {
         super.viewDidLoad()
         title = "Nuevo Proveedor"
         
         let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
             view.addGestureRecognizer(tap)
         
         
     }
    
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

     @IBAction func guardarButtonPressed(_ sender: UIButton) {
         guard let nombre = nombreTextField.text, !nombre.isEmpty,
                   let telefono = telefonoTextField.text, !telefono.isEmpty,
                   let direccion = direccionTextField.text, !direccion.isEmpty else {

                 mostrarAlerta(
                     titulo: "Campos incompletos",
                     mensaje: "Por favor ingresa nombre, teléfono y dirección."
                 )
                 return
             }

             proveedorService.crearProveedor(
                 nombre: nombre,
                 telefono: telefono,
                 direccion: direccion
             ) { [weak self] success in
                 DispatchQueue.main.async {
                     if success {
                         NotificationCenter.default.post(
                             name: NSNotification.Name("ProveedorGuardado"),
                             object: nil
                         )
                         self?.dismiss(animated: true)
                     } else {
                         self?.mostrarAlerta(
                             titulo: "Error",
                             mensaje: "No se pudo guardar el proveedor."
                         )
                     }
                 }
             }
         }

     @IBAction func cancelarButtonPressed(_ sender: UIButton) {
         dismiss(animated: true)
     }

     // MARK: - Utilidades
     func mostrarAlerta(titulo: String, mensaje: String) {
         let alert = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
         alert.addAction(UIAlertAction(title: "OK", style: .default))
         present(alert, animated: true)
     }
 }
