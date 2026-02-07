//
//  ProveedorOrdenItemTableViewCell.swift
//  MiTiendita
//
//  Created by DAMII on 20/12/25.
//

import UIKit

class ProveedorOrdenItemTableViewCell: UITableViewCell  {

 
    @IBOutlet weak var nombreProductoLabel: UILabel!
    
    @IBOutlet weak var precioUnitarioProductoLabel: UILabel!
    
    @IBOutlet weak var precioTotalProductoLabel: UILabel!
    
    
    override func awakeFromNib() {
           super.awakeFromNib()
           selectionStyle = .none
       }


    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

       func configurar(item: ProveedorOrdenItem) {
           nombreProductoLabel.text = item.nombreProducto

           precioUnitarioProductoLabel.text = String(
               format: "$ %.2f x %.0f",
               item.precioUnitario,
               item.cantidad
           )

           precioTotalProductoLabel.text = String(
               format: "$ %.2f",
               item.total
           )
       }
}
