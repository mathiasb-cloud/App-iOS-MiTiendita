import UIKit
import SwiftUI

class ScannerBridgeVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let scannerView = ScannerScreen()
        let host = UIHostingController(rootView: scannerView)

        addChild(host)
        host.view.frame = view.bounds
        view.addSubview(host.view)
        host.didMove(toParent: self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tabBarController?.tabBar.isHidden = true
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        tabBarController?.tabBar.isHidden = false
    }
}
