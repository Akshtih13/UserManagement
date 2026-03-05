//
//  CreateAccountView.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI

struct CreateAccountView: View {
    @StateObject var viewModel: CreateAccountViewModel = CreateAccountViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Spacer().frame(height: 40)
                // Header
                header()
                
                // Input Fields
                inputFields()
                
                // Login Button
                loginBtn()
                
                // Facebook Button
                facebookBtn()
                
                // Bottom Text
                bottomText()
                Spacer()
                
            }
            .padding(.horizontal, 25)
        }
        .toolbarVisibility(.hidden, for: .navigationBar)
        .onTapGesture {
            UIApplication.shared.hideKeyboard()
        }
    }
    
}

extension CreateAccountView {
    
    func inputFields() -> some View {
        VStack(spacing: 15) {
            
            CustomTextField(
                title: "Full Name",
                placeholder: "Please enter your name",
                text: $viewModel.fullName
            )
            
            CustomTextField(
                title: "Email ID",
                placeholder: "Please enter your email",
                text: $viewModel.email
            )
            
            CustomTextField(
                title: "Password",
                placeholder: "Please enter your password",
                isSecureTextEntry: true,
                text: $viewModel.password
            )
            
        }
    }
    
    func header() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Create Account,")
                .font(.system(size: 28, weight: .bold))
            
            Text("Sign up to get started!")
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    func loginBtn() -> some View {
        Button {
            createBtnAction()
        } label: {
            Text(viewModel.isLoading ? "Loading..." : "Login")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background( viewModel.validate() ? Color(#colorLiteral(red: 0.2392156869, green: 0.6745098233, blue: 0.9686274529, alpha: 1)) : Color.gray.opacity(0.7) )
                .foregroundColor(.white)
                .cornerRadius(12)
        }
    }
    
    func facebookBtn() -> some View {
        Button {
            print("Facebook login")
        } label: {
            HStack {
                Image(systemName: "f.square.fill")
                Text("Connect with Facebook")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.gray.opacity(0.2))
            .cornerRadius(12)
        }
    }
    
    func bottomText() -> some View {
        HStack {
            Text("I'm already a member,")
            
            Button("Sign In") {
                print("Navigate to login")
            }
            .fontWeight(.semibold)
        }
        .padding(.bottom, 20)
        .font(.footnote)
    }
}

extension CreateAccountView {
    func createBtnAction() {
        Task {
            guard await viewModel.createUser() else { return }
            dismiss()
        }
    }
}
