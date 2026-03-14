//
//  AuthViewModel.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//
import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class AuthViewModel: ObservableObject {

    @Published var isLoggedIn = false
    @Published var errorMessage: String = ""

    private let db = Firestore.firestore()

    init() {
        isLoggedIn = Auth.auth().currentUser != nil
    }

    func register(email: String, password: String) {

        guard validate(email: email, password: password) else { return }

        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in

            guard let self = self else { return }

            if let error = error {
                let nsError = error as NSError
                print("Firebase register error:", nsError)
                print("Code:", nsError.code, "Domain:", nsError.domain, "userInfo:", nsError.userInfo)

                DispatchQueue.main.async {
                    if nsError.domain == AuthErrorDomain,
                        nsError.code == AuthErrorCode.internalError.rawValue {
                        self.errorMessage =
                        "Internal auth error. Please verify Firebase iOS app configuration (bundle ID, GoogleService-Info.plist) and that Email/Password sign-in is enabled."
                    } else {
                        self.errorMessage = nsError.localizedDescription
                    }
                }
                return
            }


            if let user = result?.user {
                let doc = [
                    "email": user.email ?? "",
                    "createdAt": Date()
                ] as [String : Any]

                self.db.collection("users").document(user.uid).setData(doc, merge: true)
            }

            DispatchQueue.main.async {
                self.errorMessage = ""
                self.isLoggedIn = true
            }
        }
    }

    func login(email: String, password: String) {

        guard validate(email: email, password: password) else { return }

        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in

            guard let self = self else { return }

            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
                return
            }

            DispatchQueue.main.async {
                self.errorMessage = ""
                self.isLoggedIn = true
            }
        }
    }

    func logout() {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.isLoggedIn = false
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
            }
        }
    }


    private func validate(email: String, password: String) -> Bool {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Email is required."
            return false
        }

        guard email.contains("@"), email.contains(".") else {
            errorMessage = "Please enter a valid email address."
            return false
        }

        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return false
        }

        errorMessage = ""
        return true
    }
}
