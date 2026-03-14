//
//  LoginView.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import SwiftUI

struct LoginView: View {

    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false

    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {

        NavigationView {

            ZStack {

                Color(red: 0.90, green: 0.96, blue: 1.0)
                    .ignoresSafeArea()

                VStack(spacing: 24) {

                    VStack(spacing: 8) {
                        Text(Constants.appName)
                            .font(.largeTitle.weight(.bold))

                        Image("filterIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                            .shadow(radius: 4)
                    }

                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .textFieldStyle(.roundedBorder)

                        SecureField("Password", text: $password)
                            .textFieldStyle(.roundedBorder)
                    }

                if !authVM.errorMessage.isEmpty {
                    Text(authVM.errorMessage)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }

                Button(action: {
                    authVM.login(email: email, password: password)
                }) {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Button(action: {
                    showRegister = true
                }) {
                    Text("Create Account")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.secondary.opacity(0.1))
                        .foregroundColor(.accentColor)
                        .cornerRadius(10)
                }

                Spacer()

                    NavigationLink(
                        destination: RegisterView()
                            .environmentObject(authVM),
                        isActive: $showRegister
                    ) {
                        EmptyView()
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
