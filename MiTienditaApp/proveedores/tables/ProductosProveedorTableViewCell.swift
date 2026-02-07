//
//  ProductosProveedorTableViewCell.swift
//  MiTiendita
//
//  Created by DAMII on 20/12/25.
//

import UIKit

class ProductosProveedorTableViewCell: UITableViewCell {

    @IBOutlet weak var nombreProductoLabel: UILabel!
    
    @IBOutlet weak var precioUnitarioProductoLabel: UILabel!
    
    
    
    
    

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        actualizarSeleccionado(false)
    }
    
    func configurar(nombre: String, precio: Double, seleccionado: Bool) {
           nombreProductoLabel.text = nombre
           precioUnitarioProductoLabel.text = String(format: "S/. %.2f", precio)
           actualizarSeleccionado(seleccionado)
       }

       func actualizarSeleccionado(_ seleccionado: Bool) {
           contentView.backgroundColor = seleccionado
               ? UIColor.systemTeal.withAlphaComponent(0.25)
               : .clear
       }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
