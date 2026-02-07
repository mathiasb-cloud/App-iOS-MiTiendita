//
//  ProductoOrdenTableViewCell.swift
//  MiTiendita
//
//  Created by DAMII on 19/12/25.
//

import UIKit

protocol ProductoOrdenCellDelegate: AnyObject {
    func didTapMas(cell: ProductoOrdenTableViewCell)
    func didTapMenos(cell: ProductoOrdenTableViewCell)
    func didEditarCantidad(cell: ProductoOrdenTableViewCell, cantidad: Double)
}

class ProductoOrdenTableViewCell: UITableViewCell {

    
    @IBOutlet weak var nombreProductoLabel: UILabel!
    
    @IBOutlet weak var precioUnitarioLabel: UILabel!
    
    @IBOutlet weak var numeroProductosEscogidosLabel: UITextField!
    
    @IBOutlet weak var precioTotalPorProductoLabel: UILabel!
    
    @IBOutlet weak var menosProductoButton: UIButton!
    
    @IBOutlet weak var masProductoButton: UIButton!
    
    weak var delegate: ProductoOrdenCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()

        numeroProductosEscogidosLabel.keyboardType = .numberPad
        numeroProductosEscogidosLabel.addTarget(
            self,
            action: #selector(cantidadEditada),
            for: .editingChanged
        )
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    @IBAction func masTapped(_ sender: UIButton) {
        delegate?.didTapMas(cell: self)
    }

    @IBAction func menosTapped(_ sender: UIButton) {
        delegate?.didTapMenos(cell: self)
    }
    
    
    func configurar(
        nombre: String,
        precio: Double,
        cantidad: Double
    ) {
        nombreProductoLabel.text = nombre
        precioUnitarioLabel.text = String(format: "S/. %.2f", precio)

        numeroProductosEscogidosLabel.text = "\(Int(cantidad))"
        precioTotalPorProductoLabel.text = String(
            format: "S/. %.2f",
            precio * cantidad
        )
    }
    @objc func cantidadEditada() {
            let cantidad = Double(numeroProductosEscogidosLabel.text ?? "") ?? 0
            delegate?.didEditarCantidad(cell: self, cantidad: cantidad)
    }

}
