//
//  RegisterView.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import SwiftUI

struct RegisterView: View {

    @State private var email = ""
    @State private var password = ""

    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {

        ZStack {

            Color(red: 0.90, green: 0.96, blue: 1.0)
                .ignoresSafeArea()

            VStack(spacing: 24) {

                VStack(spacing: 8) {
                    Text("Create Account")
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
                authVM.register(email: email, password: password)
            }) {
                Text("Sign Up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

                Spacer()
            }
            .padding()
        }
    }
}
#Preview {
    RegisterView()
        .environmentObject(AuthViewModel())
}
