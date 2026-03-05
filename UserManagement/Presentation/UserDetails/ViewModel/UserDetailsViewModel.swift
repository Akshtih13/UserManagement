//
//  UserDetailsViewModel.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation
internal import Combine

class UserDetailsViewModel: ObservableObject {
    
    @Published var isEditing: Bool = false
    
    @Published var avatar: String = ""
    @Published var name: String = "Salman Saif"
    @Published var email: String = "saif@domain.com"
    @Published var username: String = "choose a username"
    @Published var phone: String = "+8801712345"
    @Published var address: String = "89, South Khilgaon, Dhaka 1217"
    
    @Published var accountURL = "https://example.com"
    @Published var memberSince = "Member Since"
    @Published var userData: User?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    
    let usercase: UserManagementUsecase
    init(usercase: UserManagementUsecase, user: User) {
        self.usercase = usercase
        userData = user
    }
    
    func toggleEdit() {
        isEditing.toggle()
    }
    
    func saveUser() async -> Bool {
        guard let userId = userData?.id else { return false }
        errorMessage = nil
        let request = CreateUserRequest(name: name, email: email, job: "Developer")
        do {
            _ = try await usercase.updateUserData(request: request, userId: userId)
            print("Edited sucessFully")
            return true
        } catch {
            errorMessage = error.localizedDescription
        }
        return false
    }
    
    func fetchUserDetails() async {
        guard let userId = userData?.id else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
        }
        do {
            let response = try await usercase.fetchUserDetails(userid: userId)
            bindUserDetails(response)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func bindUserDetails(_ response: UserListResponse) {
        if let data = response.data {
            switch data {
            case .arrayObject(_):
                break
            case .dataObject(let user):
                avatar = user.avatar
                userData = user
                name = user.first_name + " " + user.last_name
                email = user.email
                username = user.first_name
            }
        }
        accountURL = response.support?.url ?? ""
        memberSince = response.support?.text ?? ""
    }
}
