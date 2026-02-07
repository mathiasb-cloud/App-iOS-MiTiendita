//
//  ProveedorViewController.swift
//  jefferson_proveedores
//
//  Created by DAMII on 16/12/25.
//

import UIKit

class ProveedorViewController: UIViewController, UITableViewDataSource, UITableViewDelegate  {

 
    
    @IBOutlet weak var proveedorTableView: UITableView!
    
 
    var proveedorList: [Proveedor] = []
    let proveedorService = ProveedorService()
    let ordenService = ProveedorOrdenService()

       override func viewDidLoad() {
           super.viewDidLoad()

           proveedorTableView.dataSource = self
           proveedorTableView.delegate = self
           fetchProveedores()// 👈 nuevo
           NotificationCenter.default.addObserver(
               self,
               selector: #selector(actualizarLista),
               name: NSNotification.Name("ProveedorGuardado"),
               object: nil
           )
       }

       func fetchProveedores() {
           proveedorService.fetchProviders { [weak self] proveedores in
               self?.proveedorList = proveedores
               
               DispatchQueue.main.async {
                   self?.proveedorTableView.reloadData()
               }
           }
       }
    @objc func actualizarLista() {
        fetchProveedores()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchProveedores()
    }
       // MARK: - UITableViewDataSource

       func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
           return proveedorList.count
       }

       func tableView(_ tableView: UITableView,
                      cellForRowAt indexPath: IndexPath) -> UITableViewCell {

           let cell = tableView.dequeueReusableCell(
               withIdentifier: "ProveedorCell",
               for: indexPath
           ) as! ProveedorTableViewCell

           let proveedor = proveedorList[indexPath.row]

           cell.nombreText.text = proveedor.nombre
           cell.telefonoText.text = proveedor.telefono
           cell.numeroPedidosText.text = "Pedidos: ..."

           ordenService.contarOrdenesProveedor(proveedorId: proveedor.id) { count in
               DispatchQueue.main.async {
                   cell.numeroPedidosText.text = "Pedidos: \(count)"
               }
           }
           cell.proveedorImagen.image = UIImage(systemName: "person.circle")

           return cell
       }
    
    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let proveedorSeleccionado = proveedorList[indexPath.row]

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let detalleVC = storyboard.instantiateViewController(
            identifier: "DetallesProveedorViewController"
        ) as! DetallesProveedorViewController

        // 👉 PASAMOS EL PROVEEDOR
        detalleVC.proveedor = proveedorSeleccionado

        navigationController?.pushViewController(detalleVC, animated: true)
    }

    @IBAction func agregarProveedor(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
           let nuevoVC = storyboard.instantiateViewController(identifier: "NuevoProveedorViewController")
           present(nuevoVC, animated: true)
    }
    
   }
