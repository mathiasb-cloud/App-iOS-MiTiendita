//
//  AgregarProductosProveedorViewController.swift
//  MiTiendita
//
//  Created by DAMII on 20/12/25.
//

import UIKit

class AgregarProductosProveedorViewController: UIViewController, UITableViewDataSource,  UITableViewDelegate, UISearchBarDelegate {


    
    @IBOutlet weak var BuscadorProductos: UISearchBar!
    @IBOutlet weak var ProductosProveedorTable: UITableView!
    
    // 🔹 Productos que YA tiene el proveedor
    private var productosProveedorIds: Set<String> = []
    // 🔹 Productos del inventario
        private var productosDisponibles: [Product] = []
        private var productosFiltrados: [Product] = []

        // 🔹 IDs de productos seleccionados
        private var productosSeleccionados: Set<String> = []

        private let inventoryVM = InventoryViewModel()
        private let proveedorProductosService = ProveedorProductosService()

        var proveedor: Proveedor! // ⛔ obligatorio

        // MARK: - Ciclo de vida
        override func viewDidLoad() {
            super.viewDidLoad()

            title = "Agregar productos"

            ProductosProveedorTable.dataSource = self
            ProductosProveedorTable.delegate = self
            BuscadorProductos.delegate = self

            ProductosProveedorTable.allowsMultipleSelection = true

            cargarProductosProveedor()
        }

        // MARK: - Cargar productos del inventario
    private func cargarProductos() {
        inventoryVM.load { [weak self] in
            DispatchQueue.main.async {

                guard let self = self else { return }

                // 1️⃣ todos los productos del inventario
                let inventario = self.inventoryVM.filtered ?? []

                // 2️⃣ filtrar los que NO tiene el proveedor
                self.productosDisponibles = inventario.filter {
                    !self.productosProveedorIds.contains($0.id)
                }

                // 3️⃣ inicializar filtrados
                self.productosFiltrados = self.productosDisponibles

                self.ProductosProveedorTable.reloadData()
            }
        }
    }
    private func cargarProductosProveedor() {
        guard let proveedor = proveedor else { return }

        proveedorProductosService.fetchProductosPorProveedor(
            proveedorId: proveedor.id
        ) { [weak self] productosProveedor in
            DispatchQueue.main.async {
                self?.productosProveedorIds = Set(
                    productosProveedor.map { $0.productId }
                )
                self?.cargarProductos() // luego cargamos inventario filtrado
            }
        }
    }
        // MARK: - Botones
        @IBAction func guardarProductosButton(_ sender: Any) {

            guard let proveedor = proveedor else {
                print("❌ Proveedor no asignado")
                return
            }

            let productosElegidos = productosDisponibles.filter {
                productosSeleccionados.contains($0.id)
            }

            guard !productosElegidos.isEmpty else {
                print("⚠️ No hay productos seleccionados")
                return
            }

            proveedorProductosService.agregarProductos(
                proveedorId: proveedor.id,
                productos: productosElegidos
            ) { [weak self] success in
                DispatchQueue.main.async {
                    if success {
                        self?.navigationController?.popViewController(animated: true)
                    }
                }
            }
        }

        @IBAction func cancelarButton(_ sender: Any) {
            navigationController?.popViewController(animated: true)
        }

        // MARK: - Tabla
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            productosFiltrados.count
        }

        func tableView(_ tableView: UITableView,
                       cellForRowAt indexPath: IndexPath) -> UITableViewCell {

            let cell = tableView.dequeueReusableCell(
                withIdentifier: "ProductosProveedorCell",
                for: indexPath
            ) as! ProductosProveedorTableViewCell

            let producto = productosFiltrados[indexPath.row]
            let seleccionado = productosSeleccionados.contains(producto.id)

            cell.configurar(
                nombre: producto.name,
                precio: producto.price,
                seleccionado: seleccionado
            )

            return cell
        }

        // Seleccionar / deseleccionar
        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

            let producto = productosFiltrados[indexPath.row]

            if productosSeleccionados.contains(producto.id) {
                productosSeleccionados.remove(producto.id)
                tableView.deselectRow(at: indexPath, animated: false)
            } else {
                productosSeleccionados.insert(producto.id)
            }

            tableView.reloadRows(at: [indexPath], with: .none)
        }

        // MARK: - Buscador
        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {

            if searchText.isEmpty {
                productosFiltrados = productosDisponibles
            } else {
                let texto = searchText.lowercased()
                productosFiltrados = productosDisponibles.filter {
                    $0.name.lowercased().contains(texto)
                }
            }

            ProductosProveedorTable.reloadData()
        }
}
