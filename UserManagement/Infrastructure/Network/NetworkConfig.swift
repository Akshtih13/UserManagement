//
//  NetworkConfig.swift
//  UserManagement
//
//  Created by akshith kumar on 03/03/26.
//

import Foundation

// MARK: - NetworkConfig Protocol
/// Defines the configuration required for all network requests.
/// This protocol allows the networking layer to remain flexible
/// and easily configurable for different environments such as:
/// - Development
/// - Staging
/// - Production
public protocol NetworkConfig {
    var baseURL: URL { get }
    var headers: [String: String] { get }
    var queryParameters: [String: String] { get }
}

// MARK: - Default Network Configuration
/// Default implementation of NetworkConfig.
/// This struct provides a basic configuration used by the
/// networking layer to build requests.
public struct DefaultNetworkConfig: NetworkConfig {
    public var baseURL: URL
    public var headers: [String : String]
    public var queryParameters: [String : String]
    
    init(baseURL: URL, headers: [String : String] = [:], queryParameters: [String : String] = [:]) {
        self.baseURL = baseURL
        self.headers = headers
        self.queryParameters = queryParameters
    }
}
