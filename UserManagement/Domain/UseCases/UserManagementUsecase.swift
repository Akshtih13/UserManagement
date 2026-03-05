//
//  UserManagementUsecase.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

protocol UserManagementUsecase {
    func fetchUsers(page: Int) async throws -> UserListResponse
    func fetchUserDetails(userid: Int) async throws -> UserListResponse
    func updateUserData(request: CreateUserRequest, userId: Int) async throws -> CreateUserResponse
    func createNewUser(request: CreateUserRequest) async throws -> CreateUserResponse
}

final class DefaultUserManagementUsecase: UserManagementUsecase {
   
    private let repostiory: UserManagementRepository
    
    init(repostiory: UserManagementRepository = DefaultUserManagementRepository(dataTransferService: DefaultDataTransferService())) {
        self.repostiory = repostiory
    }
}

extension DefaultUserManagementUsecase {
    func fetchUsers(page: Int) async throws -> UserListResponse {
        try await repostiory.fetchUsers(page: page)
    }
    
    func fetchUserDetails(userid: Int) async throws -> UserListResponse {
        try await repostiory.fetchUserDetails(userid: userid)
    }
    
    func updateUserData(request: CreateUserRequest, userId: Int) async throws -> CreateUserResponse {
        try await repostiory.updateUserData(request: request, userId: userId)
    }
    
    func createNewUser(request: CreateUserRequest) async throws -> CreateUserResponse {
        try await repostiory.createNewUser(request: request)
    }
}
