//
//  ResumenTableViewCell.swift
//  Proyecto
//
//  Created by DAMII on 10/12/25.
//

import UIKit


    
class ResumenTableViewCell: UITableViewCell {
    
    
    @IBOutlet weak var tituloLabel: UILabel!
    
    @IBOutlet weak var descriptionLabel: UILabel!
    
    @IBOutlet weak var btnDetalle: UIButton!
    
    @IBOutlet weak var imagenView: UIImageView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        

    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
