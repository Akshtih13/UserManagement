//
//  UserListResponseDTO.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

struct UserListResponseDTO: Decodable {
    var page: Int?
    var per_page: Int?
    var total: Int?
    var total_pages: Int?
    var data: UserDataEnumDTO?
    var support: SupportDataDTO?
    var meta: MetaDataDTO?
    
    enum CodingKeys: String, CodingKey {
        case page
        case per_page
        case total
        case total_pages
        case data, support
        case meta = "_meta"
    }
}

extension UserListResponseDTO {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        page = try container.decodeIfPresent(Int.self, forKey: .page)
        per_page = try container.decodeIfPresent(Int.self, forKey: .per_page)
        total = try container.decodeIfPresent(Int.self, forKey: .total)
        total_pages = try container.decodeIfPresent(Int.self, forKey: .total_pages)
        support = try container.decodeIfPresent(SupportDataDTO.self, forKey: .support)
        meta = try container.decodeIfPresent(MetaDataDTO.self, forKey: .meta)
        if let objectData = try? container.decode(UserDTO.self, forKey: .data) {
            data = .dataObject(objectData)
        } else if let arrayObject = try? container.decodeIfPresent([UserDTO].self, forKey: .data) {
            data = .arrayObject(arrayObject)
        }
    }
}

enum UserDataEnumDTO: Decodable {
    case arrayObject([UserDTO])
    case dataObject(UserDTO)
}

struct UserDTO: Codable, Identifiable {
    var id: Int
    var email: String
    var first_name: String
    var last_name: String
    var avatar: String
}

struct MetaDataDTO: Codable {
    var poweredBy: String
    var docsURL, upgradeURL, exampleURL: String
    var variant, message: String
    var cta: CtaDTO
    var context: String

    enum CodingKeys: String, CodingKey {
        case poweredBy = "powered_by"
        case docsURL = "docs_url"
        case upgradeURL = "upgrade_url"
        case exampleURL = "example_url"
        case variant, message, cta, context
    }
}

struct CtaDTO: Codable {
    var label: String
    var url: String
}

struct SupportDataDTO: Codable {
    var url: String
    var text: String
}

extension UserListResponseDTO {
    func toDomain() -> UserListResponse {
        let data = data?.toDomain()
        return UserListResponse(page: page, per_page: per_page, total: total, total_pages: total_pages, data: data, support: support?.toDomain(), meta: meta?.toDomain())
    }
}

extension UserDataEnumDTO {
    func toDomain() -> UserDataEnum {
        switch self {
        case .arrayObject(let array):
            return .arrayObject(array.compactMap { $0.toDomain() })
        case .dataObject(let userDTO):
            return .dataObject(userDTO.toDomain())
        }
    }
}

extension UserDTO {
    func toDomain() -> User {
        return User(id: id, email: email, first_name: first_name, last_name: last_name, avatar: avatar)
    }
}

extension SupportDataDTO {
    func toDomain() -> SupportData {
        return SupportData(url: url, text: text)
    }
}

extension MetaDataDTO {
    func toDomain() -> MetaData {
        return MetaData(poweredBy: poweredBy, docsURL: docsURL, upgradeURL: upgradeURL, exampleURL: exampleURL, variant: variant, message: message, cta: cta.toDomain(), context: context)
    }
}

extension CtaDTO {
    func toDomain() -> Cta {
        return Cta(label: label, url: url)
    }
}
