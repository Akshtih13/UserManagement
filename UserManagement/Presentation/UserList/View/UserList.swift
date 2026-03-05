//
//  UserList.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI

struct UserList: View {
    
    @StateObject var viewModel: UserListViewModel
    @State var showCreateScreen: Bool = false
    @State var showDetailsScreen: Bool = false
    @State var selectedUser: User?
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                UserListNavigationBar(onAdd: {
                    showCreateScreen = true
                })
                List {
                    ForEach(viewModel.users) { user in
                        setupCell(user)
                    }
                }
                .listStyle(.plain)
                .listSectionSeparator(.hidden)
            }
            if viewModel.isLoading {
                ProgressView("Loading...")
                    .scaleEffect(1.5)
            }
            
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task {
            await viewModel.fetchUserList()
        }
        .navigationDestination(isPresented: $showCreateScreen) {
            showCreatAccountScren()
        }
        .navigationDestination(isPresented: $showDetailsScreen) {
            if let data = selectedUser {
                showUserDetails(data)
            }
        }
    }
}

extension UserList {
    func setupCell(_ user: User) -> some View {
        UserListItem(image: user.avatar,name: "\(user.first_name) \(user.last_name)", email: user.email, mobileNumber: "")
            .onTapGesture {
                selectedUser = user
                showDetailsScreen = true
            }
    }
    
    func showCreatAccountScren() -> some View {
        CreateAccountView(viewModel: CreateAccountViewModel(usercase: viewModel.usercase))
    }
    
    func showUserDetails(_ data: User) -> some View {
        UserDetailsView(viewModel: UserDetailsViewModel(usercase: viewModel.usercase, user: data))
    }
}
