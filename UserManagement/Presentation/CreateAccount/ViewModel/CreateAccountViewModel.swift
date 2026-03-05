//
//  CreateAccountViewModel.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation
internal import Combine

class CreateAccountViewModel: ObservableObject {
    
    @Published var fullName: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    let usercase: UserManagementUsecase
    init(usercase: UserManagementUsecase = DefaultUserManagementUsecase()) {
        self.usercase = usercase
    }
    
    func validate() -> Bool {

         var isValid = true

         // Name Validation
         if fullName.trimmingCharacters(in: .whitespaces).isEmpty {
             isValid = false
         }
         // Email Validation
         if email.isEmpty {
             isValid = false
         } else if !isValidEmail(email) {
             isValid = false
         }

         // Password Validation
         if password.isEmpty {
             isValid = false
         } else if password.count < 6 {
             isValid = false
         }

         return isValid
     }

     func isValidEmail(_ email: String) -> Bool {
         let emailRegex =
         "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"

         let predicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
         return predicate.evaluate(with: email)
     }
    
    func createUser() async -> Bool {
        guard validate() else { return false }
        guard !isLoading else { return false }
        isLoading = true
        errorMessage = nil
        let request = CreateUserRequest(name: fullName, email: email, job: "Developer")
        do {
           _ = try await usercase.createNewUser(request: request)
            return true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
        return false
    }
}
