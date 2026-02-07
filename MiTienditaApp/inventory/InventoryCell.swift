import UIKit

final class InventoryCell: UITableViewCell {
    @IBOutlet weak var productImageView: UIImageView!
    
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var subLabel: UILabel!
    
    @IBOutlet weak var stockLabel: UILabel!
    
    @IBOutlet weak var unitLabel: UILabel!
    
    


    func configure(product: Product, stock: Double) {
            nameLabel.text = product.name
            subLabel.text = product.category

            stockLabel.text = String(format: "%.0f", stock)
            unitLabel.text = product.unitType.lowercased() == "peso" ? "Kg" : "Unidades"
            subLabel.text = String(format: "S/. %.2f", product.price)

            setImage(from: product.imageUrl)
        }

        private func setImage(from urlString: String) {
            productImageView.image = UIImage(systemName: "photo")

            guard let url = URL(string: urlString), !urlString.isEmpty else { return }

            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                guard let self, let data, let img = UIImage(data: data) else { return }
                DispatchQueue.main.async {
                    self.productImageView.image = img
                }
            }.resume()
        }
    }
