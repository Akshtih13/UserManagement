//
//  UserManagementRepository.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

protocol UserManagementRepository {
    func fetchUsers(page: Int) async throws -> UserListResponse
    func fetchUserDetails(userid: Int) async throws -> UserListResponse
    func updateUserData(request: CreateUserRequest, userId: Int) async throws -> CreateUserResponse
    func createNewUser(request: CreateUserRequest) async throws -> CreateUserResponse
}
