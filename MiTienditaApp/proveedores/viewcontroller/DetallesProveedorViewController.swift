//
//  DetallesProveedorViewController.swift
//  MiTiendita
//
//  Created by DAMII on 18/12/25.
//

import UIKit

class DetallesProveedorViewController: UIViewController, EditarProveedorDelegate,
                                       UITableViewDataSource,
                                       UITableViewDelegate, OrdenProveedorCellDelegate  {

    var proveedor: Proveedor!
    let proveedorService = ProveedorService()
    let ordenService = ProveedorOrdenService()

    var ordenesProveedor: [ProveedorOrden] = []


    
    @IBOutlet weak var nombreProveedorLabel: UILabel!
    
    @IBOutlet weak var telefonoProveedorLabel: UILabel!
    
    @IBOutlet weak var direccionProveedorLabel: UILabel!
    
    @IBOutlet weak var historialOrdenesProveedorTable: UITableView!
    
    override func viewDidLoad() {
            super.viewDidLoad()
            title = "Detalle Proveedor"
            cargarDatos()
            historialOrdenesProveedorTable.dataSource = self
            historialOrdenesProveedorTable.delegate = self

        }
    func cargarDatos() {
        nombreProveedorLabel.text = proveedor.nombre
        telefonoProveedorLabel.text = proveedor.telefono
        direccionProveedorLabel.text = proveedor.direccion
    }
    func proveedorActualizado(_ proveedor: Proveedor) {
        self.proveedor = proveedor
        cargarDatos() // 🔥 refresca labels inmediatamente
    }

    @IBAction func editarButton(_ sender: Any) {
    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let editarVC = storyboard.instantiateViewController(
                    identifier: "EditarProveedorViewController"
                ) as! EditarProveedorViewController

                editarVC.proveedor = proveedor
                editarVC.delegate = self // 🔥 CLAVE
                navigationController?.pushViewController(editarVC, animated: true)
    }
    
    @IBAction func eliminarButton(_ sender: Any) {
    proveedorService.validarEliminarProveedor(proveedorId: proveedor.id) { [weak self] puedeEliminar in
                  DispatchQueue.main.async {
                      if puedeEliminar {
                          self?.proveedorService.eliminarProveedor(proveedorId: self!.proveedor.id)
                          self?.navigationController?.popViewController(animated: true)
                      } else {
                          self?.proveedorService.cambiarEstadoProveedor(
                              proveedorId: self!.proveedor.id,
                              estado: .inactivo
                          )
                          self?.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    @IBAction func nuevaOrdenButton(_ sender: Any) {
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        let nuevaOrdenVC = storyboard.instantiateViewController(
            identifier: "NuevaOrdenProveedorViewController"
        ) as! NuevaOrdenProveedorViewController

        // 🔥 PASAR EL PROVEEDOR
        nuevaOrdenVC.proveedor = proveedor

        navigationController?.pushViewController(nuevaOrdenVC, animated: true)
    }
    
    
    //FUNCIONES PARA EL HISTORIAL
    func cargarHistorialOrdenes() {
        ordenService.obtenerOrdenesProveedor(proveedorId: proveedor.id) { [weak self] ordenes in
            DispatchQueue.main.async {
                self?.ordenesProveedor = ordenes
                self?.historialOrdenesProveedorTable.reloadData()
            }
        }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return ordenesProveedor.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {


        let cell = tableView.dequeueReusableCell(
            withIdentifier: "OrdenProveedorCell",
            for: indexPath
        ) as! OrdenProveedorTableViewCell

        let orden = ordenesProveedor[indexPath.row]
        let numero = ordenesProveedor.count - indexPath.row

        cell.numeroOrdenLabel.text = "ORD \(String(format: "%03d", numero))"

        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"

        cell.fechaCreacionOrdenLabel.text =
            formatter.string(from: orden.fechaPedido)

        cell.fechaOrdenPreferibleLabel.text =
            formatter.string(from: orden.fechaPreferidaEntrega)

        cell.estadoOrdenLabel.text = orden.estado.rawValue.capitalized
        cell.estadoOrdenLabel.setEstado(orden.estado)

        cell.delegate = self // 🔥 AQUÍ

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let ordenSeleccionada = ordenesProveedor[indexPath.row]
        let numeroOrden = ordenesProveedor.count - indexPath.row

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let detalleOrdenVC = storyboard.instantiateViewController(
            identifier: "DetalleOrdenProveedorViewController"
        ) as! DetalleOrdenProveedorViewController

        detalleOrdenVC.orden = ordenSeleccionada
        detalleOrdenVC.nombreProveedorTexto = proveedor.nombre
        detalleOrdenVC.numeroOrdenTexto = numeroOrden

        navigationController?.pushViewController(detalleOrdenVC, animated: true)
    }
    ///ACTUALIZAR
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarHistorialOrdenes()
    }
    
    //Para el estado de la orden 
    func didTapEstado(cell: OrdenProveedorTableViewCell) {

        guard let indexPath = historialOrdenesProveedorTable.indexPath(for: cell) else { return }
        let orden = ordenesProveedor[indexPath.row]

        // ❌ Estados finales: no se pueden tocar
        if orden.estado == .entregada || orden.estado == .cancelada {
            return
        }

        let alert = UIAlertController(
            title: "Cambiar estado",
            message: "Selecciona el nuevo estado",
            preferredStyle: .actionSheet
        )

        switch orden.estado {

        case .pendiente:
            alert.addAction(UIAlertAction(title: "Confirmar", style: .default) { _ in
                self.confirmarOrden(orden, indexPath: indexPath)
            })
            alert.addAction(UIAlertAction(title: "Cancelar", style: .destructive) { _ in
                self.actualizarEstado(.cancelada, orden: orden, indexPath: indexPath)
            })

        case .confirmada:
            alert.addAction(UIAlertAction(title: "Marcar como entregada", style: .default) { _ in
                self.actualizarEstado(.entregada, orden: orden, indexPath: indexPath)
            })

        case .enProceso:
            alert.addAction(UIAlertAction(title: "Marcar como entregada", style: .default) { _ in
                self.actualizarEstado(.entregada, orden: orden, indexPath: indexPath)
            })

        default:
            break
        }

        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alert, animated: true)
    }
    private func confirmarOrden(_ orden: ProveedorOrden, indexPath: IndexPath) {

        // 1️⃣ Cambia a confirmada
        actualizarEstado(.confirmada, orden: orden, indexPath: indexPath)

        // 2️⃣ Animación + cambio automático a enProceso
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.actualizarEstado(.enProceso, orden: orden, indexPath: indexPath)
        }
    }
    private func actualizarEstado(
        _ nuevoEstado: ProveedorOrdenEstado,
        orden: ProveedorOrden,
        indexPath: IndexPath
    ) {

        ordenService.actualizarEstadoOrden(
            orden: orden,
            nuevoEstado: nuevoEstado
        ) { [weak self] success in
            guard success else { return }

            DispatchQueue.main.async {
                guard let self = self else { return }

                let ordenActual = self.ordenesProveedor[indexPath.row]
                //COMO estado de la orden es LET, necesitamos actualizarla porque de otro modo no se puede
                let ordenActualizada = ProveedorOrden(
                    id: ordenActual.id,
                    userId: ordenActual.userId,
                    proveedorId: ordenActual.proveedorId,
                    estado: nuevoEstado,
                    fechaPedido: ordenActual.fechaPedido,
                    fechaPreferidaEntrega: ordenActual.fechaPreferidaEntrega,
                    fechaConfirmacion: ordenActual.fechaConfirmacion,
                    fechaEntrega: ordenActual.fechaEntrega,
                    items: ordenActual.items,
                    total: ordenActual.total
                )

                self.ordenesProveedor[indexPath.row] = ordenActualizada

                self.historialOrdenesProveedorTable.reloadRows(
                    at: [indexPath],
                    with: .automatic
                
                )
            }
        }
    }


}
