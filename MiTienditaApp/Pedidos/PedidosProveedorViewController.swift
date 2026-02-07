import UIKit
import FirebaseAuth

final class PedidosProveedorViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var tableView: UITableView!

    // MARK: - Servicios y datos
    private let ordenService = ProveedorOrdenService()
    private var pedidos: [ProveedorOrden] = []

    // 👉 ESTE proveedorId debes pasarlo desde la pantalla anterior
    var proveedorId: String!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Pedidos"

        tableView.dataSource = self
        tableView.delegate = self

        cargarPedidos()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarPedidos()
    }

    // MARK: - Cargar pedidos
    private func cargarPedidos() {
        guard let proveedorId = proveedorId else { return }

        ordenService.obtenerOrdenesProveedor(proveedorId: proveedorId) { [weak self] ordenes in
            DispatchQueue.main.async {
                self?.pedidos = ordenes
                self?.tableView.reloadData()
            }
        }
    }

    // MARK: - Confirmar pedido
    private func confirmarPedido(_ pedido: ProveedorOrden, indexPath: IndexPath) {

        let alert = UIAlertController(
            title: "Confirmar pedido",
            message: "¿Deseas confirmar este pedido?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))

        alert.addAction(UIAlertAction(title: "Confirmar", style: .default) { _ in
            self.actualizarEstado(
                pedido: pedido,
                nuevoEstado: .confirmada,
                indexPath: indexPath
            )
        })

        present(alert, animated: true)
    }

    // MARK: - Cancelar pedido
    private func cancelarPedido(_ pedido: ProveedorOrden, indexPath: IndexPath) {

        let alert = UIAlertController(
            title: "Cancelar pedido",
            message: "Esta acción eliminará el pedido. ¿Continuar?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "No", style: .cancel))

        alert.addAction(UIAlertAction(title: "Sí, cancelar", style: .destructive) { _ in
            self.actualizarEstado(
                pedido: pedido,
                nuevoEstado: .cancelada,
                indexPath: indexPath
            )
        })

        present(alert, animated: true)
    }

    // MARK: - Actualizar estado
    private func actualizarEstado(
        pedido: ProveedorOrden,
        nuevoEstado: ProveedorOrdenEstado,
        indexPath: IndexPath
    ) {
        ordenService.actualizarEstadoOrden(
            orden: pedido,
            nuevoEstado: nuevoEstado
        ) { [weak self] success in
            guard success else { return }

            DispatchQueue.main.async {
                guard let self = self else { return }

                let pedidoActual = self.pedidos[indexPath.row]

                let pedidoActualizado = ProveedorOrden(
                    id: pedidoActual.id,
                    userId: pedidoActual.userId,
                    proveedorId: pedidoActual.proveedorId,
                    estado: nuevoEstado,
                    fechaPedido: pedidoActual.fechaPedido,
                    fechaPreferidaEntrega: pedidoActual.fechaPreferidaEntrega,
                    fechaConfirmacion: nuevoEstado == .confirmada ? Date() : pedidoActual.fechaConfirmacion,
                    fechaEntrega: nuevoEstado == .entregada ? Date() : pedidoActual.fechaEntrega,
                    items: pedidoActual.items,
                    total: pedidoActual.total
                )

                self.pedidos[indexPath.row] = pedidoActualizado
                self.tableView.reloadRows(at: [indexPath], with: .automatic)
            }
        }
    }
}

// MARK: - UITableViewDataSource
extension PedidosProveedorViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        pedidos.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "PedidoProveedorCell",
            for: indexPath
        ) as! PedidosProveedorTableViewCell

        let pedido = pedidos[indexPath.row]
        let numero = pedidos.count - indexPath.row
        cell.configure(with: pedido, numero: numero)

        cell.delegate = self

        return cell
    }
}

// MARK: - UITableViewDelegate
extension PedidosProveedorViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - PedidoProveedorCellDelegate
extension PedidosProveedorViewController: PedidoProveedorCellDelegate {

    func confirmarPedido(_ pedido: ProveedorOrden) {
        guard let indexPath = pedidos.firstIndex(where: { $0.id == pedido.id })
            .map({ IndexPath(row: $0, section: 0) })
        else { return }

        confirmarPedido(pedido, indexPath: indexPath)
    }

    func cancelarPedido(_ pedido: ProveedorOrden) {
        guard let indexPath = pedidos.firstIndex(where: { $0.id == pedido.id })
            .map({ IndexPath(row: $0, section: 0) })
        else { return }

        cancelarPedido(pedido, indexPath: indexPath)
    }

    func editarPedido(_ pedido: ProveedorOrden) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let editarVC = storyboard.instantiateViewController(
            identifier: "EditarPedidoProveedorViewController"
        )

        // 👉 aquí luego le pasas el pedido a editar
        // editarVC.pedido = pedido

        navigationController?.pushViewController(editarVC, animated: true)
    }
}
