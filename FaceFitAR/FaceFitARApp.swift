//
//  FaceFitARApp.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import SwiftUI
import Firebase

@main
struct FaceFitARApp: App {

    init() {
        FirebaseApp.configure()
    }

    @StateObject var authVM = AuthViewModel()

    var body: some Scene {

        WindowGroup {

            if authVM.isLoggedIn {
                CameraView()
                    .environmentObject(authVM)
            } else {
                LoginView()
                    .environmentObject(authVM)
            }

        }
    }
}
