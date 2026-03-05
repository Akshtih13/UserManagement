//
//  NetworkService.swift
//  UserManagement
//
//  Created by akshith kumar on 03/03/26.
//

import Foundation

// MARK: - NetworkError
/// Represents possible errors that can occur during network requests.
public enum NetworkError: Error {
    case error(statusCode: Int, data: Data?)
    case notConnected
    case cancelled
    case generic(Error)
    case urlGeneration
}

// MARK: - NetworkCancellable
/// Protocol used to cancel network requests.
/// URLSessionTask already supports cancel(), so we extend it.
public protocol NetworkCancellable {
    func cancel()
}

extension URLSessionTask: NetworkCancellable {}

// MARK: - NetworkService Protocol
/// Defines operations for performing network requests.
/// This is the main abstraction used by higher layers
/// like DataTransferService.
public protocol NetworkService {
    typealias CompletionHandler = (Result<Data, NetworkError>) -> Void
    
    func request(endpoint: Requestable, completion: @escaping CompletionHandler) -> NetworkCancellable?
    func upload(endpoint: Requestable, data: Data, completion: @escaping CompletionHandler) -> NetworkCancellable?
}

// MARK: - NetworkSessionManager
/// Abstraction around URLSession.
/// Helps make the network layer testable by allowing mock sessions.
public protocol NetworkSessionManager {
    typealias CompletionHandler = (Data?, URLResponse?, Error?) -> Void

    func request(_ request: URLRequest, completion: @escaping CompletionHandler) -> NetworkCancellable
    func upload(_ request: URLRequest, data: Data, completion: @escaping CompletionHandler) -> NetworkCancellable
}

// MARK: - Network Logger
/// Protocol used for logging network activity.
/// Useful for debugging API requests.
public protocol NetworkErrorLogger {
    func log(request: URLRequest)
    func log(responseData data: Data?, response: URLResponse?)
    func log(error: Error)
}

// MARK: - Default Network Logger
/// Logs requests, responses, and errors to console.
final class DefaultNetworkErrorLogger: NetworkErrorLogger {
    
    public init() {}
    
    func log(request: URLRequest) {
        print("-------------")
        if let httpBody = request.httpBody,
           let result = ((try? JSONSerialization.jsonObject(with: httpBody,
                options: []) as? [String: AnyObject]) as [String: AnyObject]??) {
            print("body: \(String(describing: result))")
        } else if let httpBody = request.httpBody, let resultString = String(data: httpBody, encoding: .utf8) {
            print("body: \(String(describing: resultString))")
        }
    }
    
    func log(responseData data: Data?, response: URLResponse?) {
        guard let data = data else { return }
        if let dataDict = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            print("responseData: \(String(describing: dataDict))")
        }
    }
    
    func log(error: any Error) {
        print("\(error)")
    }
}

// MARK: - Default Network Session Manager
/// Concrete implementation using URLSession.
final class DefaultNetworkSessionManager: NetworkSessionManager {
    
    let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 90
        session = URLSession(configuration: config)
    }
    
    func request(_ request: URLRequest, completion: @escaping CompletionHandler) ->  NetworkCancellable {
        let task = session.dataTask(with: request, completionHandler: completion)
        task.resume()
        return task
    }
    
    func upload(_ request: URLRequest, data: Data, completion: @escaping CompletionHandler) -> NetworkCancellable {
        let task = session.uploadTask(with: request, from: data, completionHandler: completion)
        task.resume()
        return task
    }
}

// MARK: - DefaultNetworkService
/// Core implementation responsible for executing API requests.
final class DefaultNetworkService {
    
    private let config: NetworkConfig
    private let sessionManager: NetworkSessionManager
    private let logger: NetworkErrorLogger
    
    init(config: NetworkConfig, sessionManager: NetworkSessionManager = DefaultNetworkSessionManager(), logger: NetworkErrorLogger = DefaultNetworkErrorLogger()) {
        self.config = config
        self.sessionManager = sessionManager
        self.logger = logger
    }
    
    private func resolve(error: Error) -> NetworkError {
        let code = URLError.Code(rawValue: (error as NSError).code)
        switch code {
        case .notConnectedToInternet:
            return .notConnected
        case .cancelled:
            return .cancelled
        default:
            return .generic(error)
        }
    }
    
    
    // MARK: - Request Execution
    /// Executes the request using URLSession
    private func request(_ request: URLRequest, completion: @escaping CompletionHandler) -> NetworkCancellable {
        let task = sessionManager.request(request) { data, response, error in
            // Error path
            if let error = error {
                let networkError: NetworkError
                if let httpResponse = response as? HTTPURLResponse {
                    networkError = .error(statusCode: httpResponse.statusCode, data: data)
                } else {
                    networkError = self.resolve(error: error)
                }
                self.logger.log(error: error)
                completion(.failure(networkError))
                return
            }

            // Success path: check HTTP status code and data
            if let httpResponse = response as? HTTPURLResponse {
                let statusCode = httpResponse.statusCode
                if (200...299).contains(statusCode) {
                    if let data = data {
                        completion(.success(data))
                    }
                } else {
                    completion(.failure(.error(statusCode: statusCode, data: data)))
                }
            } else {
                completion(.failure(.urlGeneration))
            }
        }
        return task
    }
    
    /// Executes upload requests
    private func upload(_ request: URLRequest, data: Data, completion: @escaping CompletionHandler) -> NetworkCancellable {
        let sessionUplaodTask = sessionManager.upload(request, data: data) { data, response, requestError in

            if let requestError = requestError {
                var error: NetworkError
                if let response = response as? HTTPURLResponse {
                    error = .error(statusCode: response.statusCode, data: data)
                } else {
                    error = self.resolve(error: requestError)
                }
                self.logger.log(error: error)
                completion(.failure(error))
            } else {
                self.logger.log(responseData: data, response: response)
                if let data = data {
                    completion(.success(data))
                }
            }
        }
        logger.log(request: request)
        return sessionUplaodTask
    }
    
}

// MARK: - NetworkService Implementation
extension DefaultNetworkService: NetworkService {
    public func upload(endpoint: Requestable, data: Data, completion: @escaping CompletionHandler) -> NetworkCancellable? {
        do {
            let urlRequest = try endpoint.urlRequest(with: config)
            return upload(urlRequest, data: data, completion: completion)
        } catch {
            completion(.failure(.urlGeneration))
            return nil
        }
    }

    public func request(endpoint: Requestable, completion: @escaping `CompletionHandler`) -> NetworkCancellable? {
        do {
            let urlRequest = try endpoint.urlRequest(with: config)
            return request(urlRequest, completion: completion)
        } catch {
            completion(.failure(.urlGeneration))
            return nil
        }
    }
}

// MARK: - NetworkError Helpers
extension NetworkError {
    public var isNotFoundError: Bool { return hasStatusCode(404) }
    public var isNoContent: Bool { return hasStatusCode(204) }
    public var isUnAuthorizedAction: Bool { return hasStatusCode(401) }
    public var isCriticalError: Bool { return hasStatusCode(500) }
    

    public func hasStatusCode(_ codeError: Int) -> Bool {
        switch self {
        case let .error(code, _):
            return code == codeError
        default:
            return false
        }
    }
    
    public func getData() -> Data? {
        switch self {
        case let .error(_, data):
            return data
        default:
            return nil
        }
    }
}
