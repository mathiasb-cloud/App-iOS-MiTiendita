//
//  AppDelegate.swift
//  MiTiendita
//
//  Created by DAMII on 27/11/25.
//

import UIKit

import FirebaseCore
import SwiftUI
import FirebaseFirestore

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        FirebaseApp.configure()

        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = UIHostingController(
            rootView: WelcomeView()
        )
        window?.makeKeyAndVisible()

        return true
    }
}
