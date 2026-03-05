//
//  CreateUserResponse.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

struct CreateUserResponse {
    var name, email, job, id: String?
    var createdAt: String?
    var meta: MetaData?

    enum CodingKeys: String, CodingKey {
        case name, email, job, id, createdAt
        case meta = "_meta"
    }
}
