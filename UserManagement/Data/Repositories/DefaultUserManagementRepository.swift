//
//  DefaultUserManagementRepository.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

final class DefaultUserManagementRepository {
    private let dataTransferService: DataTransferService
    
    init(dataTransferService: DataTransferService) {
        self.dataTransferService = dataTransferService
    }
}

extension DefaultUserManagementRepository: UserManagementRepository {

    func fetchUsers(page: Int) async throws -> UserListResponse {
        let endPoint = APIEndpoints.fetchUsers(page: page)
        let userResponse = try await dataTransferService.request(with: endPoint)
        return userResponse.toDomain()
    }
    
    func fetchUserDetails(userid: Int) async throws -> UserListResponse {
        let endPoint = APIEndpoints.fetchUserDetails(userid: userid)
        let userResponse = try await dataTransferService.request(with: endPoint)
        return userResponse.toDomain()
    }
    
    func updateUserData(request: CreateUserRequest, userId: Int) async throws -> CreateUserResponse {
        let endPoint = APIEndpoints.updateUserData(request: request, userId: userId)
        let userResponse = try await dataTransferService.request(with: endPoint)
        return userResponse.toDomain()
    }
    
    func createNewUser(request: CreateUserRequest) async throws -> CreateUserResponse {
        let endPoint = APIEndpoints.createNewUser(request: request)
        let userResponse = try await dataTransferService.request(with: endPoint)
        return userResponse.toDomain()
    }
}
