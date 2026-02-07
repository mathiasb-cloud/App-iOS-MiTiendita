import UIKit
import SwiftUI

class ViewController: UIViewController {

    @IBOutlet weak var SalesStatusViewModel: UIView!

    private var avatarButton: UIButton!
    private let statsVM = SalesStatsViewModel()
    private var hostingController: UIHostingController<SalesPieChartView>?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupAvatarButton()
        loadUserAvatar()
        setupChart()
    }

    // --------------------------------------------------
    // MARK: - Avatar
    // --------------------------------------------------

    func setupAvatarButton() {
        avatarButton = UIButton(type: .system)
        avatarButton.frame = CGRect(x: -1, y: 44, width: 55, height: 55)
        avatarButton.layer.cornerRadius = 28
        avatarButton.clipsToBounds = true
        avatarButton.setTitle("US", for: .normal)
        avatarButton.setTitleColor(.white, for: .normal)
        avatarButton.titleLabel?.font = UIFont.systemFont(ofSize: 23, weight: .bold)
        avatarButton.backgroundColor = UIColor(
            red: 0.55,
            green: 0.62,
            blue: 0.75,
            alpha: 1
        )

        avatarButton.addTarget(
            self,
            action: #selector(avatarTapped),
            for: .touchUpInside
        )

        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 56, height: 56))
        containerView.addSubview(avatarButton)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: containerView)
    }

    func loadUserAvatar() {
        UserService.shared.getCurrentUserName { [weak self] name in
            DispatchQueue.main.async {
                self?.setupAvatar(with: name)
            }
        }
    }

    func setupAvatar(with name: String) {
        let initials = getInitials(from: name)
        avatarButton.setTitle(initials, for: .normal)
    }

    func getInitials(from fullName: String) -> String {
        let parts = fullName
            .trimmingCharacters(in: .whitespaces)
            .split(separator: " ")

        let first = parts.first?.first
        let last = parts.count > 1 ? parts.last?.first : nil

        if let f = first, let l = last {
            return "\(f)\(l)".uppercased()
        } else if let f = first {
            return "\(f)".uppercased()
        }
        return "?"
    }

    @objc func avatarTapped() {
        print("Abrir configuración de perfil (pendiente)")
    }

    // --------------------------------------------------
    // MARK: - Scanner
    // --------------------------------------------------

    @IBAction func scanTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let scannerVC = storyboard.instantiateViewController(
            withIdentifier: "ScannerBridgeVC"
        )
        navigationController?.pushViewController(scannerVC, animated: true)
    }

    // --------------------------------------------------
    // MARK: - Chart (UIKit + SwiftUI CORRECTO)
    // --------------------------------------------------

    func setupChart() {

        // Elimina cualquier SwiftUI previo (seguridad)
        hostingController?.willMove(toParent: nil)
        hostingController?.view.removeFromSuperview()
        hostingController?.removeFromParent()

        let chartView = SalesPieChartView(viewModel: statsVM)
        let hosting = UIHostingController(rootView: chartView)
        hostingController = hosting

        hosting.view.backgroundColor = .clear
        hosting.view.translatesAutoresizingMaskIntoConstraints = false

        addChild(hosting)
        SalesStatusViewModel.addSubview(hosting.view)

        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: SalesStatusViewModel.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: SalesStatusViewModel.bottomAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: SalesStatusViewModel.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: SalesStatusViewModel.trailingAnchor)
        ])

        hosting.didMove(toParent: self)

        // 🔥 carga inicial
        statsVM.loadSales(period: .day)
    }
}
