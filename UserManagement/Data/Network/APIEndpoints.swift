//
//  APIEndpoints.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

struct APIEndpoints {
    static func fetchUsers(page: Int) -> Endpoint<UserListResponseDTO> {
        return Endpoint(path: "users", method: .get)
    }
    
    static func fetchUserDetails(userid: Int) -> Endpoint<UserListResponseDTO> {
        return Endpoint(path: "users/\(userid)", method: .get)
    }
    
    static func updateUserData(request: CreateUserRequest, userId: Int) -> Endpoint<CreateUserResponseDTO> {
        return Endpoint(path: "users/\(userId)", method: .post, bodyParamatersEncodable: request, bodyEncoding: .jsonSerializationData)
    }
    
    static func createNewUser(request: CreateUserRequest) -> Endpoint<CreateUserResponseDTO> {
        return Endpoint(path: "users", method: .post, bodyParamatersEncodable: request, bodyEncoding: .jsonSerializationData)
    }
}
