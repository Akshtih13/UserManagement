//
//  DataTransferService.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

// MARK: - DataTransferError
/// Represents all possible errors that can occur during data transfer
/// This is a wrapper around network and decoding errors
public enum DataTransferError: Error {
    case noResponse
    case parsing(Error)
    case networkFailure(NetworkError)
    case resolvedNetworkFailure(Error)
    case badRequest(String)
    case noContent
    case unAuthorizedAction(String)
    case criticalError
}

// MARK: - DataTransferService Protocol
/// Abstraction layer for performing API requests
/// This sits on top of the NetworkService and handles decoding & error mapping
public protocol DataTransferService {
    
    func request<T: Decodable, E: ResponseRequestable> (with endpoint: E) async throws -> T where E.Response == T
    
    func request<E: ResponseRequestable>(with endpoint: E) async throws where E.Response == Void
    
    func upload<T: Decodable, E: ResponseRequestable>(with endpoint: E, data: Data) async throws -> T where E.Response == T
    
    func upload<E: ResponseRequestable>(with endpoint: E, data: Data) async throws where E.Response == Void
}

// MARK: - Error Resolver
/// Responsible for converting NetworkError into a more meaningful domain error
public protocol DataTransferErrorResolver {
    /// Resolves network layer errors
    func resolve(error: NetworkError) -> Error
}

/// Default implementation which simply returns the same error
public class DefaultDataTransferErrorResolver: DataTransferErrorResolver {
    public init() {}
    public func resolve(error: NetworkError) -> Error {
        return error
    }
}

// MARK: - Response Decoder
/// Protocol used for decoding response data
/// This allows us to support different decoders (JSON, XML, etc.)
public protocol ResponseDecoder {
    func decode<T: Decodable>(_ data: Data) throws -> T
}

// MARK: - Logger
public protocol DataTransferErrorLogger {
    func log(error: Error)
}

/// Default logger implementation that prints errors
public final class DefaultDataTransferErrorLogger: DataTransferErrorLogger {
    
    public init() {}
    
    public func log(error: Error) {
        print("-------------")
        print("\(error)")
    }
}

// MARK: - Authorization Monitor
/// Used to monitor unauthorized API responses (like token expiry)
protocol AuthorizationMonitor: AnyObject {
    /// Called when user session becomes unauthorized
    func unauthorizedError()
}

// MARK: - DefaultDataTransferService
/// Concrete implementation of DataTransferService
/// Responsible for:
/// - Making network calls
/// - Decoding responses
/// - Mapping errors
/// - Handling authorization issues
public final class DefaultDataTransferService {
    
    /// Network layer dependency
    private let networkService: NetworkService
    /// Resolves network errors
    private let errorResolver: DataTransferErrorResolver
    /// Logs errors
    private let errorLogger: DataTransferErrorLogger
    /// Observer for authorization failures
    weak var authorizationMonitor: AuthorizationMonitor?
    
    /// Initializes the service with default network configuration
    public init(errorResolver: DataTransferErrorResolver = DefaultDataTransferErrorResolver(), errorLogger: DataTransferErrorLogger = DefaultDataTransferErrorLogger()) {
        let config = DefaultNetworkConfig(baseURL: URL(string: "https://reqres.in/api/")!)
        let apiDataNetwork = DefaultNetworkService(config: config)
        self.networkService = apiDataNetwork
        self.errorResolver = errorResolver
        self.errorLogger = errorLogger
    }
}

// MARK: - Request Implementation
extension DefaultDataTransferService: DataTransferService {
    /// Executes API request and decodes response model
    public func request<T: Decodable, E: ResponseRequestable>(with endpoint: E) async throws -> T where T : Decodable, T == E.Response, E : ResponseRequestable {
        /// Convert completion-based API into async/await
        let data: Data = try await withCheckedThrowingContinuation { continuation in
            _ = networkService.request(endpoint: endpoint) { result in
                continuation.resume(with: result)
            }
        }
        
        /// Check if server returned an error in response body
        let isSuccess = self.decodeSuccessError(data: data)
        
        if isSuccess.0 {
            throw DataTransferError.badRequest(isSuccess.1 ?? "bad request")
        }
        
        /// Decode response into expected model
        let result: Result<T, DataTransferError> = self.decode(
            data: data,
            decoder: endpoint.responseDecoder
        )
        
        switch result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
    
    /// Executes request where response body is empty
    public func request<E: ResponseRequestable>(with endpoint: E) async throws where E : ResponseRequestable, E.Response == () {
        
        do {
            _ = try await withCheckedThrowingContinuation { continuation in
                _ =   networkService.request(endpoint: endpoint) { result in
                    continuation.resume(with: result)
                }
            }
        } catch {
            
            self.errorLogger.log(error: error)
            
            /// Convert NetworkError to DataTransferError
            if let error = error as? NetworkError {
                
                if error.hasStatusCode(401) {
                    throw DataTransferError.networkFailure(error)
                }
                
                if error.hasStatusCode(400) {
                    if let data = error.getData(),
                       let message = parseErrorMessage(data) {
                        throw DataTransferError.badRequest(message)
                    }
                    throw DataTransferError.badRequest("Bad Request")
                }
                
                if error.hasStatusCode(204) {
                    throw DataTransferError.noContent
                }
                if error.hasStatusCode(403) {
                    if let data = error.getData(),
                       let message = parseErrorMessage(data) {
                        throw DataTransferError.unAuthorizedAction(message)
                    }
                    throw DataTransferError.unAuthorizedAction("unAuthorizedAction")
                }
                
                if error.hasStatusCode(500) {
                    throw DataTransferError.criticalError
                }
                /// Resolve remaining network errors
                throw resolve(networkError: error)
            }
            
            throw error
        }
    }
    
    /// Upload request with response body
    public func upload<T: Decodable, E: ResponseRequestable>(with endpoint: E, data: Data) async throws -> T where T : Decodable, T == E.Response, E : ResponseRequestable {
        let responseData: Data = try await withCheckedThrowingContinuation { continuation in
            _ = networkService.upload(endpoint: endpoint, data: data) { result in
                continuation.resume(with: result)
            }
        }
        
        /// Decode upload response
        let result: Result<T, DataTransferError> =
        self.decode(data: responseData, decoder: endpoint.responseDecoder)
        
        switch result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
    
    /// Upload request without response body
    public func upload<E: ResponseRequestable>(with endpoint: E, data: Data) async throws where E : ResponseRequestable, E.Response == () {
        do {
            _ = try await withCheckedThrowingContinuation { continuation in
                _ = networkService.upload(endpoint: endpoint, data: data) { result in
                    continuation.resume(with: result)
                }
            }
        } catch {
            self.errorLogger.log(error: error)
            
            if let error = error as? NetworkError {
                let resolved = resolve(networkError: error)
                
                if resolved.unauthorizedError {
                    authorizationMonitor?.unauthorizedError()
                }
                
                throw resolved
            }
            
            throw error
        }
    }
}

// MARK: - Private Helper Methods
extension DefaultDataTransferService {
    /// Resolves network errors into DataTransferError
    private func resolve(networkError error: NetworkError) -> DataTransferError {
        let resolvedError = errorResolver.resolve(error: error)
        return resolvedError is NetworkError ? .networkFailure(error) : .resolvedNetworkFailure(resolvedError)
    }
    
    /// Decodes response data into a model
    private func decode<T: Decodable>(data: Data?, decoder: ResponseDecoder) -> Result<T, DataTransferError> {
        do {
            guard let data = data else { return .failure(.noResponse) }
            let result: T = try decoder.decode(data)
            return .success(result)
        } catch {
            errorLogger.log(error: error)
            return .failure(.parsing(error))
        }
    }
    
    /// Checks API response if backend returned success or failure
    func decodeSuccessError(data: Data?) -> (Bool, String?)  {
        guard let data = data else {
            return (false, nil)
        }
        if let jsonData = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            if let code = jsonData["code"] as? Int {
                if code == 200 {
                    return (false, nil)
                } else {
                    return (true, jsonData["message"] as? String)
                }
            }
        }
        return (false, nil)
    }
    
    /// Parses error message from server response
    private func parseErrorMessage(_ data: Data) -> String? {
        do {
            if let dictionary = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                if let message = dictionary["message"] as? String {
                    return message
                }
                if let status = dictionary["statusMessage"] as? String {
                    return status
                }
                if let errorDict = dictionary["error"] as? [String: Any],
                   let message = errorDict["message"] as? String {
                    return message
                }
            }
        } catch { }
        
        return nil
    }
}

// MARK: - JSON Response Decoder
/// Default JSON decoder implementation
public class JSONResponseDecoder: ResponseDecoder {
    private let jsonDecoder = JSONDecoder()
    public init() {}
    /// Decodes JSON response into Decodable model
    public func decode<T: Decodable>(_ data: Data) throws -> T {
        return try jsonDecoder.decode(T.self, from: data)
    }
}
