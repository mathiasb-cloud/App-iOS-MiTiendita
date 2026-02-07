//
//  DetalleOrdenProveedorViewController.swift
//  MiTiendita
//
//  Created by DAMII on 19/12/25.
//

import UIKit

class DetalleOrdenProveedorViewController: UIViewController, UITableViewDataSource {
    @IBOutlet weak var numeroOrdenLabel: UILabel!
    
    @IBOutlet weak var estadoOrdenLabel: StatusLabel!
    
    @IBOutlet weak var fechPedido: UILabel!
    @IBOutlet weak var fechaEntrega: UILabel!
    @IBOutlet weak var nombreProveedor: UILabel!
    
    @IBOutlet weak var sumaTotalProductosLabel: UILabel!
    
    @IBOutlet weak var resumenProductosTable: UITableView!
    
   
    // MARK: - Datos
    var orden: ProveedorOrden!          // Se inyecta desde la pantalla anterior
    var nombreProveedorTexto: String?   // Opcional
    var numeroOrdenTexto: Int?   // ✅ SOLUCIÓN AL ERROR 1
    override func viewDidLoad() {
        super.viewDidLoad()
        configurarTabla()
        configurarVista()
    }
    
    
    // MARK: - Configuración UI
    private func configurarVista() {
        numeroOrdenLabel.text = "Orden #\(numeroOrdenTexto ?? 0)"

        estadoOrdenLabel.text = orden.estado.rawValue.capitalized
        // estadoOrdenLabel.setStatus(orden.estado.rawValue) // solo si existe


        fechPedido.text = formatearFecha(orden.fechaPedido)

        if let fechaEntregaOrden = orden.fechaEntrega {
            fechaEntrega.text = formatearFecha(fechaEntregaOrden)
        } else {
            fechaEntrega.text = "—"
        }

        nombreProveedor.text = nombreProveedorTexto ?? "Proveedor"

        sumaTotalProductosLabel.text = String(
            format: "$ %.2f",
            orden.total
        )
    }

    private func configurarTabla() {
        resumenProductosTable.dataSource = self
        resumenProductosTable.tableFooterView = UIView()
    }

    // MARK: - Helpers
    private func formatearFecha(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }

    
    @IBAction func aceptarButton(_ sender: Any) {
        navigationController?.popViewController(animated: true)

    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orden.items.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "ProveedorOrdenItemTableViewCell",
            for: indexPath
        ) as? ProveedorOrdenItemTableViewCell else {
            return UITableViewCell()
        }

        let item = orden.items[indexPath.row]
        cell.configurar(item: item)
        return cell
    }
    
}
