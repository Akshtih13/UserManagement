//
//  UserManagementApp.swift
//  UserManagement
//
//  Created by akshith kumar on 03/03/26.
//

import SwiftUI

@main
struct UserManagementApp: App {
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                UserList(viewModel: UserListViewModel(usercase: DefaultUserManagementUsecase()))
            }
        }
    }
}
