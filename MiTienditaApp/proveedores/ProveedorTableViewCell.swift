//
//  ProveedorTableViewCell.swift
//  jefferson_proveedores
//
//  Created by DAMII on 16/12/25.
//

import UIKit

class ProveedorTableViewCell: UITableViewCell {

    @IBOutlet weak var proveedorImagen: UIImageView!
    
    @IBOutlet weak var nombreText: UILabel!
    
    @IBOutlet weak var telefonoText: UILabel!
    
    @IBOutlet weak var numeroPedidosText: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
