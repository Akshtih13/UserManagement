//
//  UserListResponse.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

struct UserListResponse: Decodable {
    var page: Int?
    var per_page: Int?
    var total: Int?
    var total_pages: Int?
    var data: UserDataEnum?
    var support: SupportData?
    var meta: MetaData?
    
    enum CodingKeys: String, CodingKey {
        case page
        case per_page
        case total
        case total_pages
        case data, support
        case meta = "_meta"
    }
}

struct User: Codable, Identifiable {
    var id: Int
    var email: String
    var first_name: String
    var last_name: String
    var avatar: String
}

struct MetaData: Codable {
    var poweredBy: String?
    var docsURL, upgradeURL, exampleURL: String?
    var variant, message: String?
    var cta: Cta?
    var context: String?

    enum CodingKeys: String, CodingKey {
        case poweredBy = "powered_by"
        case docsURL = "docs_url"
        case upgradeURL = "upgrade_url"
        case exampleURL = "example_url"
        case variant, message, cta, context
    }
}

struct Cta: Codable {
    var label: String?
    var url: String?
}

struct SupportData: Codable {
    var url: String?
    var text: String?
}

enum UserDataEnum: Decodable {
    case arrayObject([User])
    case dataObject(User)
}

extension UserListResponse {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        page = try container.decodeIfPresent(Int.self, forKey: .page)
        per_page = try container.decodeIfPresent(Int.self, forKey: .per_page)
        total = try container.decodeIfPresent(Int.self, forKey: .total)
        total_pages = try container.decodeIfPresent(Int.self, forKey: .total_pages)
        support = try container.decodeIfPresent(SupportData.self, forKey: .support)
        meta = try container.decodeIfPresent(MetaData.self, forKey: .meta)
        if let objectData = try? container.decode(User.self, forKey: .data) {
            data = .dataObject(objectData)
        } else if let arrayObject = try? container.decodeIfPresent([User].self, forKey: .data) {
            data = .arrayObject(arrayObject)
        }
    }
}

