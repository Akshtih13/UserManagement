//
//  NetworkServiceTests.swift
//  UserManagementTests
//
//  Created by akshith kumar on 05/03/26.
//

import XCTest
@testable import UserManagement

class MockNetworkSessionManager: NetworkSessionManager {
    
    var mockData: Data?
    var mockResponse: URLResponse?
    var mockError: Error?
    
    func request(_ request: URLRequest, completion: @escaping CompletionHandler) -> NetworkCancellable {
        completion(mockData, mockResponse, mockError)
        return URLSession.shared.dataTask(with: request)
    }
    
    func upload(_ request: URLRequest, data: Data, completion: @escaping CompletionHandler) -> NetworkCancellable {
        completion(mockData, mockResponse, mockError)
        return URLSession.shared.dataTask(with: request)
    }
}

class MockRequestable: Requestable {
    var path: String = ""
    
    var method: UserManagement.HTTPMethodType = .get
    
    var headerParamaters: [String : String] = [:]
    
    var queryParametersEncodable: (any Encodable)? = nil
    
    var queryParameters: [String : Any] = [:]
    
    var bodyParamatersEncodable: (any Encodable)? = nil
    
    var bodyParamaters: [String : Any] = [:]
    
    var bodyEncoding: UserManagement.BodyEncoding = .jsonSerializationData
    
    
    func urlRequest(with config: NetworkConfig) throws -> URLRequest {
        let url = URL(string: "https://mockapi.com/users")!
        return URLRequest(url: url)
    }
}

@MainActor
final class NetworkServiceTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }
    
    var networkService: DefaultNetworkService!
     var mockSessionManager: MockNetworkSessionManager!
     var config: NetworkConfig!

     override func setUp() {
         super.setUp()

         config = DefaultNetworkConfig(
             baseURL: URL(string: "https://mockapi.com")!
         )

         mockSessionManager = MockNetworkSessionManager()

         networkService = DefaultNetworkService(
             config: config,
             sessionManager: mockSessionManager
         )
     }

     override func tearDown() {
         networkService = nil
         mockSessionManager = nil
         config = nil
         super.tearDown()
     }
    
    func testRequestSuccess() {

        let expectation = expectation(description: "Request Success")

        let expectedData = "{\"name\":\"Akshith\"}".data(using: .utf8)

        mockSessionManager.mockData = expectedData
        mockSessionManager.mockResponse = HTTPURLResponse(
            url: URL(string: "https://mockapi.com/users")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let endpoint = MockRequestable()

        _ = networkService.request(endpoint: endpoint) { result in

            switch result {

            case .success(let data):
                XCTAssertEqual(data, expectedData)

            case .failure:
                XCTFail("Expected success but got failure")
            }

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
    
    func testRequestFailure404() {

        let expectation = expectation(description: "404 Error")

        mockSessionManager.mockResponse = HTTPURLResponse(
            url: URL(string: "https://mockapi.com/users")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )

        mockSessionManager.mockData = Data()

        let endpoint = MockRequestable()

        _ = networkService.request(endpoint: endpoint) { result in

            switch result {

            case .success:
                XCTFail("Expected failure")

            case .failure(let error):
                XCTAssertTrue(error.isNotFoundError)
            }

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
    
    func testRequestUnauthorized401() {

        let expectation = expectation(description: "401 Unauthorized")

        mockSessionManager.mockResponse = HTTPURLResponse(
            url: URL(string: "https://mockapi.com/users")!,
            statusCode: 401,
            httpVersion: nil,
            headerFields: nil
        )

        let endpoint = MockRequestable()

        _ = networkService.request(endpoint: endpoint) { result in

            switch result {

            case .success:
                XCTFail("Expected failure")

            case .failure(let error):
                XCTAssertTrue(error.isUnAuthorizedAction)
            }

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
    
    func testRequestNoInternet() {

        let expectation = expectation(description: "No Internet")

        mockSessionManager.mockError = URLError(.notConnectedToInternet)

        let endpoint = MockRequestable()

        _ = networkService.request(endpoint: endpoint) { result in

            switch result {

            case .success:
                XCTFail("Expected failure")

            case .failure(let error):

                if case .notConnected = error {
                    XCTAssertTrue(true)
                } else {
                    XCTFail("Wrong error type")
                }
            }

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
    
    func testRequestCancelled() {

        let expectation = expectation(description: "Cancelled Request")

        mockSessionManager.mockError = URLError(.cancelled)

        let endpoint = MockRequestable()

        _ = networkService.request(endpoint: endpoint) { result in

            switch result {

            case .success:
                XCTFail("Expected cancelled error")

            case .failure(let error):

                if case .cancelled = error {
                    XCTAssertTrue(true)
                } else {
                    XCTFail("Wrong error type")
                }
            }

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
    
    func testUploadSuccess() {

        let expectation = expectation(description: "Upload Success")

        let expectedData = "Upload Success".data(using: .utf8)

        mockSessionManager.mockData = expectedData
        mockSessionManager.mockResponse = HTTPURLResponse(
            url: URL(string: "https://mockapi.com/users")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let endpoint = MockRequestable()

        _ = networkService.upload(endpoint: endpoint, data: Data()) { result in

            switch result {

            case .success(let data):
                XCTAssertEqual(data, expectedData)

            case .failure:
                XCTFail("Expected success")
            }

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
    
    func testNetworkErrorHelpers() {

        let error = NetworkError.error(statusCode: 500, data: nil)

        XCTAssertTrue(error.isCriticalError)
        XCTAssertFalse(error.isNotFoundError)
    }

}

