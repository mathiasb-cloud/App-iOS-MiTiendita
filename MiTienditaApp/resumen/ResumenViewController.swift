import UIKit

class ResumenViewController: UIViewController, UITableViewDataSource {

    @IBOutlet weak var resumenTableView: UITableView!

    // MARK: - Data
    private var listResumen: [Resumen] = []

    private let productService = ProductService()
    private let ordenService = ProveedorOrdenService()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        resumenTableView.dataSource = self
        loadResumen()

        listenOrdenesPendientes()
        listenLowStock()
    }

    // MARK: - Setup
    private func loadResumen() {

        listResumen = [
            Resumen(
                nombre: "Órdenes pendientes",
                description: "0 pendientes",
                image: "tray",
                btnDetalle: "Detalles"
            ),
            Resumen(
                nombre: "Stock bajos",
                description: "0 productos",
                image: "exclamationmark.triangle",
                btnDetalle: "Detalles"
            ),
            Resumen(
                nombre: "Resumen",
                description: "Resumen de la app",
                image: "chart.bar",
                btnDetalle: "Detalles"
            )
        ]
    }

    // MARK: - Listeners

    /// Órdenes pendientes (SIN proveedor)
    private func listenOrdenesPendientes() {

        ordenService.listenOrdenesPendientesCount { [weak self] count in
            guard let self = self else { return }

            self.listResumen[0].description = "\(count) pendientes"

            DispatchQueue.main.async {
                self.resumenTableView.reloadRows(
                    at: [IndexPath(row: 0, section: 0)],
                    with: .automatic
                )
            }
        }
    }

    /// Productos con stock bajo
    private func listenLowStock() {

        productService.listenLowStockProductsCount { [weak self] count in
            guard let self = self else { return }

            self.listResumen[1].description = "\(count) productos"

            DispatchQueue.main.async {
                self.resumenTableView.reloadRows(
                    at: [IndexPath(row: 1, section: 0)],
                    with: .automatic
                )
            }
        }
    }

    // MARK: - Cleanup
    deinit {
        productService.removeListener()
        ordenService.removeListener()
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        listResumen.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "resumenCell",
            for: indexPath
        ) as! ResumenTableViewCell

        let resumen = listResumen[indexPath.row]

        cell.tituloLabel.text = resumen.nombre
        cell.descriptionLabel.text = resumen.description
        cell.btnDetalle.setTitle(resumen.btnDetalle, for: .normal)
        cell.imagenView.image = UIImage(systemName: resumen.image)

        return cell
    }
}
