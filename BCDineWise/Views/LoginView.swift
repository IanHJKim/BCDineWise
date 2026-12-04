//
//  LoginView.swift
//  Hackathon
//
//  Created by Ian Kim on 11/23/26.
//

import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var alertMessage = ""
    @State private var alertIsPresented = false

    var body: some View {
        VStack {
            Image("logo")
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .shadow(radius: 15)
            
            Text("BC DineWise")
                .font(.largeTitle)
                .fontWeight(.black)

            TextField("email", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("password (6 or more characters)", text: $password)

            HStack {
                Button("Sign Up") {
                    signUp()
                }
                Button("Log In") {
                    logIn()
                }
            }
            .buttonStyle(.glassProminent)
            .disabled(email.isEmpty || password.count < 6)
            .padding(.top)
        }
        .textFieldStyle(.roundedBorder)
        .font(.title2)
        .padding()
        .alert(alertMessage, isPresented: $alertIsPresented) {
            Button("OK") { }
        }
    }

    func signUp() {
        Task {
            do {
                try await Auth.auth().createUser(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Sign up failed for \(email). \(error.localizedDescription)")
                alertMessage = "Sign up failed. \(error.localizedDescription)"
                alertIsPresented = true
            }
        }
    }

    func logIn() {
        Task {
            do {
                try await Auth.auth().signIn(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Log in failed for \(email). \(error.localizedDescription)")
                alertMessage = "Log in failed. \(error.localizedDescription)"
                alertIsPresented = true
            }
        }
    }
}

#Preview {
    LoginView()
}
