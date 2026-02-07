//
//  NuevaOrdenProveedorViewController.swift
//  MiTiendita
//
//  Created by DAMII on 18/12/25.
//

import UIKit
import FirebaseAuth

class NuevaOrdenProveedorViewController: UIViewController,
                                         UITableViewDataSource,
                                         UITableViewDelegate,
                                         ProductoOrdenCellDelegate{
    
    

    @IBOutlet weak var fechaEntregaTextField: UITextField!
    
    @IBOutlet weak var nombreProveedorLabel: UILabel!
    
    
    @IBOutlet weak var sumaTotalProductosLabel: UILabel!
    
    @IBOutlet weak var productosTableView: UITableView!
    
    
    var proveedor: Proveedor!               // viene desde DetalleProveedor
    var productosDisponibles: [Product] = [] // se cargan desde Firestore luego
    var itemsOrden: [ProveedorOrdenItem] = []
    
    let inventoryVM = InventoryViewModel()

    // 🔹 Productos reales del proveedor
    private var productosProveedor: [ProveedorProductos] = []
    private let proveedorProductosService = ProveedorProductosService()
    
    private let datePicker = UIDatePicker()
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        nombreProveedorLabel.text = proveedor.nombre

        productosTableView.dataSource = self
        productosTableView.delegate = self
        title = "Nueva orden"
        configurarDatePicker()
        cargarProductos()
        cargarProductosProveedor()
        
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            view.addGestureRecognizer(tap)
    }
    
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    
    private func cargarProductosProveedor() {
           proveedorProductosService.fetchProductosPorProveedor(
               proveedorId: proveedor.id
           ) { [weak self] (productos: [ProveedorProductos]) in
               DispatchQueue.main.async {
                   self?.productosProveedor = productos
                   self?.productosTableView.reloadData()
               }
           }
       }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarProductosProveedor()
    }
//TABLA
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return productosProveedor.count
    }

    func tableView(
            _ tableView: UITableView,
            cellForRowAt indexPath: IndexPath
        ) -> UITableViewCell {

            let cell = tableView.dequeueReusableCell(
                withIdentifier: "ProductoOrdenCell",
                for: indexPath
            ) as! ProductoOrdenTableViewCell

            let producto = productosProveedor[indexPath.row]
            let cantidad = cantidadParaProducto(producto.productId)

            cell.configurar(
                nombre: producto.nombreProducto,
                precio: producto.precioUnitario,
                cantidad: cantidad
            )

            cell.delegate = self
            return cell
        }


    


    
    //FUNCIONES
    
    func cargarProductos() {
        inventoryVM.load { [weak self] in
            DispatchQueue.main.async {
                self?.productosDisponibles = self?.inventoryVM.filtered ?? []
                self?.productosTableView.reloadData()
            }
        }
    }

    
    @IBAction func guardarOrdenButton(_ sender: Any) {
        guard !itemsOrden.isEmpty else {
             mostrarAlerta("Agrega al menos un producto")
             return
         }
        guard let uid = Auth.auth().currentUser?.uid else {
            mostrarAlerta("Usuario no autenticado")
            return
        }

         let fechaEntrega = datePicker.date
         let fechaPedido = Date()

         let total = itemsOrden.reduce(0) { $0 + $1.total }

        let orden = ProveedorOrden(
            id: UUID().uuidString,
            userId: uid,
            proveedorId: proveedor.id,
            estado: .pendiente,
            fechaPedido: fechaPedido,
            fechaPreferidaEntrega: fechaEntrega,
            fechaConfirmacion: nil,
            fechaEntrega: nil,
            items: itemsOrden,
            total: total
        )
        //service
        let service = ProveedorOrdenService()

        service.crearOrden(orden) { [weak self] success in
            DispatchQueue.main.async {
                if success {
                    self?.mostrarAlerta("Orden creada correctamente") {
                        self?.navigationController?.popViewController(animated: true)
                    }
                } else {
                    self?.mostrarAlerta("Error al guardar la orden")
                }
            }
        }
         print("Orden lista para guardar:", orden)
        
    }
    
    
    @IBAction func agregarProductosButton(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        let agregarVC = storyboard.instantiateViewController(
            identifier: "AgregarProductosProveedor"
        ) as! AgregarProductosProveedorViewController

        agregarVC.proveedor = self.proveedor   // ✅ ESTA LÍNEA ES LA CLAVE


        navigationController?.pushViewController(agregarVC, animated: true)
    }
    
    @IBAction func cancelarButton(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
    
    //Calendario
    func configurarDatePicker() {
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.minimumDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())

        // Fecha por defecto: 2 días después
        let fechaPorDefecto = Calendar.current.date(byAdding: .day, value: 2, to: Date())
        datePicker.date = fechaPorDefecto!

        fechaEntregaTextField.inputView = datePicker

        // Toolbar con botón Done
        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        let doneButton = UIBarButtonItem(
            title: "Aceptar",
            style: .done,
            target: self,
            action: #selector(fechaSeleccionada)
        )

        toolbar.setItems([doneButton], animated: true)
        fechaEntregaTextField.inputAccessoryView = toolbar

        // Mostrar fecha por defecto
        actualizarTextField()
    }
    @objc func fechaSeleccionada() {
        actualizarTextField()
        view.endEditing(true)
    }

    func actualizarTextField() {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        fechaEntregaTextField.text = formatter.string(from: datePicker.date)
    }

    //Botones
    func agregarProducto(_ producto: ProveedorProductos) {
        if let index = itemsOrden.firstIndex(where: { $0.productId == producto.productId }) {
            let item = itemsOrden[index]
            itemsOrden[index] = ProveedorOrdenItem(
                productId: item.productId,
                nombreProducto: item.nombreProducto,
                precioUnitario: item.precioUnitario,
                cantidad: item.cantidad + 1, fechaVencimiento: Date()
            )
        } else {
            itemsOrden.append(
                ProveedorOrdenItem(
                    productId: producto.productId,
                    nombreProducto: producto.nombreProducto,
                    precioUnitario: producto.precioUnitario,
                    cantidad: 1, fechaVencimiento: Date()
                )
            )
        }
        recalcularTotal()
    }

    
    func quitarProducto(_ productId: String) {
        guard let index = itemsOrden.firstIndex(where: { $0.productId == productId }) else { return }

        let item = itemsOrden[index]
        let nuevaCantidad = item.cantidad - 1

        if nuevaCantidad <= 0 {
            itemsOrden.remove(at: index)
        } else {
            itemsOrden[index] = ProveedorOrdenItem(
                productId: item.productId,
                nombreProducto: item.nombreProducto,
                precioUnitario: item.precioUnitario,
                cantidad: nuevaCantidad, fechaVencimiento: Date()
            )
        }
        recalcularTotal()
    }

    
    
    func cantidadParaProducto(_ productId: String) -> Double {
           itemsOrden.first(where: { $0.productId == productId })?.cantidad ?? 0
       }
    
    ///FUNCIONES AL TOCAR BOTONES
    func didTapMas(cell: ProductoOrdenTableViewCell) {
         guard let indexPath = productosTableView.indexPath(for: cell) else { return }
         agregarProducto(productosProveedor[indexPath.row])
         productosTableView.reloadRows(at: [indexPath], with: .none)
     }

     func didTapMenos(cell: ProductoOrdenTableViewCell) {
         guard let indexPath = productosTableView.indexPath(for: cell) else { return }
         quitarProducto(productosProveedor[indexPath.row].productId)
         productosTableView.reloadRows(at: [indexPath], with: .none)
     }



    func didEditarCantidad(cell: ProductoOrdenTableViewCell, cantidad: Double) {

        guard let indexPath = productosTableView.indexPath(for: cell) else { return }

        let producto = productosProveedor[indexPath.row]

        if cantidad <= 0 {
            // eliminar si la cantidad es 0
            itemsOrden.removeAll { $0.productId == producto.productId }
        } else {
            if let index = itemsOrden.firstIndex(where: { $0.productId == producto.productId }) {
                // actualizar cantidad
                itemsOrden[index] = ProveedorOrdenItem(
                    productId: producto.productId,
                    nombreProducto: producto.nombreProducto,
                    precioUnitario: producto.precioUnitario,
                    cantidad: cantidad, fechaVencimiento: Date()
                )
            } else {
                // agregar nuevo
                itemsOrden.append(
                    ProveedorOrdenItem(
                        productId: producto.productId,
                        nombreProducto: producto.nombreProducto,
                        precioUnitario: producto.precioUnitario,
                        cantidad: cantidad, fechaVencimiento: Date()
                    )
                )
            }
        }

        recalcularTotal()
        productosTableView.reloadRows(at: [indexPath], with: .none)
    }


    //Calcular totales
    func recalcularTotal() {
        let total = itemsOrden.reduce(0) { $0 + $1.total }
        sumaTotalProductosLabel.text = String(format: "S/. %.2f", total)
    }
    
    // MARK: - Alertas
    func mostrarAlerta(_ mensaje: String, alAceptar: (() -> Void)? = nil) {
        let alert = UIAlertController(
            title: "Atención",
            message: mensaje,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            alAceptar?()
        })

        present(alert, animated: true)
    }
    
}
