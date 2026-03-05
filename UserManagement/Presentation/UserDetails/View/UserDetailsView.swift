//
//  UserDetailsView.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI

struct UserDetailsView: View {
    
    @StateObject var viewModel: UserDetailsViewModel
    @Environment(\.dismiss) var dismiss
    @State private var updatedSuccessfully: Bool = false
    
    var body: some View {
        ZStack {
            VStack {
                UserListNavigationBar(onBack: { dismiss() }, isMyprofile: true)
                if !viewModel.isLoading {
                    ScrollView {
                        VStack(spacing: 20) {
                            showProfileHeaderView()
                            showProfileDetailsView()
                            showURLSectionView()
                        }
                    }
                    .onTapGesture {
                        UIApplication.shared.hideKeyboard()
                    }
                } else {
                    Spacer()
                }
            }
            if viewModel.isLoading {
                ProgressView("Loading...")
                    .scaleEffect(1.5)
            }
            if updatedSuccessfully {
                updateToast()
            }
        }
        .task {
            await viewModel.fetchUserDetails()
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        
    }
    
}

extension UserDetailsView {
    func showProfileHeaderView() -> some View {
        ZStack {
            Rectangle()
                .fill( Color.gray.opacity(0.3))
                .frame(height: 250)
            AvatarView(image: viewModel.avatar, name: viewModel.username, size: 120, isEditable: true)
        }
    }
    
    func showProfileDetailsView() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            if viewModel.isEditing  {
                Spacer().frame(minHeight: 30)
            }
            EditableRow(
                title: "Name",
                text: $viewModel.name,
                isEditing: viewModel.isEditing
            )
            
            EditableRow(
                title: "Email",
                text: $viewModel.email,
                isEditing: viewModel.isEditing
            )
            
            EditableRow(
                title: "Username",
                text: $viewModel.username,
                isEditing: viewModel.isEditing
            )
            
            EditableRow(
                title: "Phone Number",
                text: $viewModel.phone,
                isEditing: viewModel.isEditing
            )
            
            EditableRow(
                title: "Address",
                text: $viewModel.address,
                isEditing: viewModel.isEditing
            )
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 3)
        .overlay(alignment: .topTrailing) {
            editButton()
        }
        .padding(.horizontal)
        .offset(y: -50)
    }
    
    func editButton() -> some View {
        Button(viewModel.isEditing ? "Save" : "Edit") {
            saveBtnAction()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(Color.gray.opacity(0.3))
        .cornerRadius(12)
        .padding(20)
    }
    
    func showURLSectionView() -> some View {
        URLSectionView(
            url: $viewModel.accountURL,
            text: $viewModel.memberSince, isEditing: viewModel.isEditing
        )
        .padding(.horizontal)
        .offset(y: -50)
    }
    
    func updateToast() -> some View {
        Text("Profile updated successfully!")
            .font(.headline)
            .foregroundStyle(Color(UIColor(#colorLiteral(red: 0.3411764801, green: 0.6235294342, blue: 0.1686274558, alpha: 1))))
            .padding()
            .background(
                Color.gray.opacity(0.3).edgesIgnoringSafeArea(.all)
            )
            .frame(height: 50)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding()
    }
}

extension UserDetailsView {
    func saveBtnAction() {
        if viewModel.isEditing {
            Task {
                if await viewModel.saveUser() {
                    updatedSuccessfully = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        dismiss()
                    }
                }
            }
        }
        viewModel.toggleEdit()
    }
}

extension UIApplication {
    func hideKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder),
                   to: nil, from: nil, for: nil)
    }
}
