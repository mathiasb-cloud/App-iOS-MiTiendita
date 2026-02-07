import UIKit

final class InventoryViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchBar: UISearchBar!

    // MARK: - Props
    private let refreshControl = UIRefreshControl()
    private let vm = InventoryViewModel()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        searchBar.delegate = self

        refreshControl.addTarget(
            self,
            action: #selector(refreshData),
            for: .valueChanged
        )
        tableView.refreshControl = refreshControl

        loadInventory()
    }

    // MARK: - Data
    private func loadInventory() {
        vm.load { [weak self] in
            DispatchQueue.main.async {
                self?.tableView.reloadData()
                self?.refreshControl.endRefreshing()
            }
        }
    }

    @objc private func refreshData() {
        loadInventory()
    }

    // MARK: - Actions
    @IBAction func agregarProducto(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let nuevoVC = storyboard.instantiateViewController(
            identifier: "NuevoProductoViewController"
        )
        present(nuevoVC, animated: true)
    }

    @IBAction func categoryTapped(_ sender: UIButton) {
        vm.selectedCategory = sender.currentTitle?.lowercased() ?? "todos"
        vm.applyFilters()
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource & Delegate
extension InventoryViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        vm.filtered.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "InventoryCell",
            for: indexPath
        ) as! InventoryCell

        let product = vm.filtered[indexPath.row]
        let stock = vm.stockPorProducto[product.id] ?? 0

        cell.configure(product: product, stock: stock)
        return cell
    }

    // 🔥 Al tocar una celda → editar producto
    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let productoSeleccionado = vm.filtered[indexPath.row]

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let editarVC = storyboard.instantiateViewController(
            withIdentifier: "EditarProductoViewController"
        ) as! EditarProductoViewController

        editarVC.producto = productoSeleccionado

        navigationController?.pushViewController(
            editarVC,
            animated: true
        )
    }
}

// MARK: - UISearchBarDelegate
extension InventoryViewController: UISearchBarDelegate {

    func searchBar(_ searchBar: UISearchBar,
                   textDidChange searchText: String) {

        vm.searchText = searchText
        vm.applyFilters()
        tableView.reloadData()
    }
}
