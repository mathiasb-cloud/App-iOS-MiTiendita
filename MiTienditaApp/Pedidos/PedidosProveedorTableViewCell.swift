import UIKit

protocol PedidoProveedorCellDelegate: AnyObject {
    func confirmarPedido(_ pedido: ProveedorOrden)
    func cancelarPedido(_ pedido: ProveedorOrden)
    func editarPedido(_ pedido: ProveedorOrden)
}

final class PedidosProveedorTableViewCell: UITableViewCell {

    @IBOutlet weak var numeroOrdenLabel: UILabel!
    @IBOutlet weak var fechaCreacionLabel: UILabel!
    @IBOutlet weak var fechaEntregaLabel: UILabel!
    @IBOutlet weak var estadoLabel: StatusLabel!

    @IBOutlet weak var confirmarButton: UIButton!
    @IBOutlet weak var cancelarButton: UIButton!
    @IBOutlet weak var editarButton: UIButton!

    weak var delegate: PedidoProveedorCellDelegate?
    private var pedido: ProveedorOrden!

    func configure(with pedido: ProveedorOrden, numero: Int) {
        self.pedido = pedido

        numeroOrdenLabel.text = "Pedido #\(numero)"
        fechaCreacionLabel.text = "Creado: \(format(pedido.fechaPedido))"
        fechaEntregaLabel.text = "Entrega: \(format(pedido.fechaPreferidaEntrega))"

        estadoLabel.setEstado(pedido.estado)

        let pendiente = pedido.estado == .pendiente
        confirmarButton.isHidden = !pendiente
        cancelarButton.isHidden = !pendiente
        editarButton.isHidden = !pendiente
    }


    // MARK: - Actions

    @IBAction func confirmarTapped(_ sender: UIButton) {
        delegate?.confirmarPedido(pedido)
    }

    @IBAction func cancelarTapped(_ sender: UIButton) {
        delegate?.cancelarPedido(pedido)
    }

    @IBAction func editarTapped(_ sender: UIButton) {
        delegate?.editarPedido(pedido)
    }

    // MARK: - Utils

    private func format(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}
