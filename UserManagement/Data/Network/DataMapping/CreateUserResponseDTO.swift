//
//  CreateUserResponseDTO.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

struct CreateUserResponseDTO: Codable {
    var name, email, job, id: String?
    var createdAt: String?
    var meta: MetaDataDTO?

    enum CodingKeys: String, CodingKey {
        case name, email, job, id, createdAt
        case meta = "_meta"
    }
}

extension CreateUserResponseDTO {
    func toDomain() -> CreateUserResponse {
        return CreateUserResponse(name: name, email: email, job: job, id: id, createdAt: createdAt, meta: meta?.toDomain())
    }
}
