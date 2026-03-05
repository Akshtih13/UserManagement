//
//  UserListViewModel.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation
import SwiftUI
internal import Combine

class UserListViewModel: ObservableObject {
    
    // MARK: Published State
    @Published var users: [User] = []
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String?
    @Published var hasReachedEnd: Bool = false

    // MARK: Pagination State
    private var currentPage: Int  = 1
    private var totalPages: Int   = 1

    
    let usercase: UserManagementUsecase
    init(usercase: UserManagementUsecase) {
        self.usercase = usercase
    }
    
    func fetchUserList() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        currentPage  = 1
        do {
            let response = try await usercase.fetchUsers(page: currentPage)
            if let data = response.data {
                switch data {
                case .arrayObject(let array):
                    users = array
                case .dataObject(_):
                    break
                }
            }
            totalPages = response.total_pages ?? 0
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
