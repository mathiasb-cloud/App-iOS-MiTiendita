//
//  StatusLabel.swift
//  MiTiendita
//
//  Created by DAMII on 19/12/25.
//

import Foundation
import UIKit

@IBDesignable
class StatusLabel: UILabel {

    // Padding interno
    @IBInspectable var topInset: CGFloat = 4
    @IBInspectable var bottomInset: CGFloat = 4
    @IBInspectable var leftInset: CGFloat = 8
    @IBInspectable var rightInset: CGFloat = 8

    override func drawText(in rect: CGRect) {
        let insets = UIEdgeInsets(
            top: topInset,
            left: leftInset,
            bottom: bottomInset,
            right: rightInset
        )
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + leftInset + rightInset,
            height: size.height + topInset + bottomInset
        )
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        setup()
    }

    private func setup() {
        backgroundColor = UIColor.systemTeal
        textColor = .white
        textAlignment = .center
        font = .systemFont(ofSize: 13, weight: .medium)

        layer.cornerRadius = 8
        layer.masksToBounds = true
    }
    
    func setEstado(_ estado: ProveedorOrdenEstado) {
        text = estado.rawValue.capitalized

        switch estado {
        case .pendiente:
            backgroundColor = .systemOrange
        case .confirmada:
            backgroundColor = .systemBlue
        case .enProceso:
            backgroundColor = .systemPurple
        case .entregada:
            backgroundColor = .systemGreen
        case .cancelada:
            backgroundColor = .systemRed
        }
    }

}
