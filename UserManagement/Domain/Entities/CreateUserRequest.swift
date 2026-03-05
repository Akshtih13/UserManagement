//
//  CreateUserRequest.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

struct CreateUserRequest: Codable {
    var name: String?
    var email: String?
    var job: String?
}
