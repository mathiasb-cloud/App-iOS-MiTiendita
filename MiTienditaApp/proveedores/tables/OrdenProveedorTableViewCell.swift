//
//  OrdenProveedorTableViewCell.swift
//  MiTiendita
//
//  Created by DAMII on 19/12/25.
//

import UIKit
protocol OrdenProveedorCellDelegate: AnyObject {
    func didTapEstado(cell: OrdenProveedorTableViewCell)
}
class OrdenProveedorTableViewCell: UITableViewCell {

    @IBOutlet weak var numeroOrdenLabel: UILabel!
    
    @IBOutlet weak var fechaCreacionOrdenLabel: UILabel!
    @IBOutlet weak var fechaOrdenPreferibleLabel: UILabel!
    @IBOutlet weak var estadoOrdenLabel: StatusLabel!
    weak var delegate: OrdenProveedorCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()

        estadoOrdenLabel.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(tapEstado)
        )
        estadoOrdenLabel.addGestureRecognizer(tap)
    }
    
    @objc private func tapEstado() {
        delegate?.didTapEstado(cell: self)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
