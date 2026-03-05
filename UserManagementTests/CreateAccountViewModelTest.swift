//
//  CreateAccountViewModelTest.swift
//  UserManagementTests
//
//  Created by akshith kumar on 05/03/26.
//

import XCTest
@testable import UserManagement

class MockUserManagementUsecase: UserManagementUsecase {
        
    var shouldSucceed = true
    var mockError: Error?
    var mockUserDetails: UserListResponse?
    var mockUserList: UserListResponse?
    
    func fetchUsers(page: Int) async throws -> UserManagement.UserListResponse {
        if shouldSucceed {
            return mockUserList!
        } else {
            throw mockError ?? NSError(domain: "ListError", code: 500)
        }
    }
    
    func fetchUserDetails(userid: Int) async throws -> UserManagement.UserListResponse {
        if shouldSucceed {
            return mockUserDetails!
        } else {
            throw mockError ?? NSError(domain: "FetchError", code: 404)
        }
    }
    
    func updateUserData(request: UserManagement.CreateUserRequest, userId: Int) async throws -> UserManagement.CreateUserResponse {
        if shouldSucceed {
            return CreateUserResponse(name: request.name, job: request.job, id: "\(userId)", createdAt: "today")
        } else {
            throw mockError ?? NSError(domain: "UpdateError", code: 500)
        }
    }
    
    func createNewUser(request: CreateUserRequest) async throws -> CreateUserResponse {
        
        if shouldSucceed {
            return CreateUserResponse(name: request.name, job: request.job, id: "1", createdAt: "today")
        } else {
            throw mockError ?? NSError(domain: "TestError", code: 400)
        }
    }
}

@MainActor
final class CreateAccountViewModelTest: XCTestCase {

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
    
    var viewModel: CreateAccountViewModel!
    var mockUsecase: MockUserManagementUsecase!

    override func setUp() {
        super.setUp()

        mockUsecase = MockUserManagementUsecase()
        viewModel = CreateAccountViewModel(usercase: mockUsecase)
    }

    override func tearDown() {
        viewModel = nil
        mockUsecase = nil
        super.tearDown()
    }
    
    func testValidateFailsWhenNameEmpty() {

        viewModel.fullName = ""
        viewModel.email = "test@test.com"
        viewModel.password = "123456"

        let result = viewModel.validate()

        XCTAssertFalse(result)
    }

    func testValidateFailsWhenEmailEmpty() {

        viewModel.fullName = "Akshith"
        viewModel.email = ""
        viewModel.password = "123456"

        let result = viewModel.validate()

        XCTAssertFalse(result)
    }
    
    func testValidateFailsWhenEmailInvalid() {

        viewModel.fullName = "Akshith"
        viewModel.email = "invalidemail"
        viewModel.password = "123456"

        let result = viewModel.validate()

        XCTAssertFalse(result)
    }
    
    func testValidateFailsWhenPasswordTooShort() {

        viewModel.fullName = "Akshith"
        viewModel.email = "test@test.com"
        viewModel.password = "123"

        let result = viewModel.validate()

        XCTAssertFalse(result)
    }
    
    func testValidateSuccess() {

        viewModel.fullName = "Akshith"
        viewModel.email = "test@test.com"
        viewModel.password = "123456"

        let result = viewModel.validate()

        XCTAssertTrue(result)
    }
    
    func testIsValidEmail() {

        let valid = viewModel.isValidEmail("akshith@test.com")
        let invalid = viewModel.isValidEmail("akshithtest.com")

        XCTAssertTrue(valid)
        XCTAssertFalse(invalid)
    }
    
    func testCreateUserSuccess() async {

        viewModel.fullName = "Akshith"
        viewModel.email = "akshith@test.com"
        viewModel.password = "123456"

        mockUsecase.shouldSucceed = true

        let result = await viewModel.createUser()

        XCTAssertTrue(result)
    }
    
    func testCreateUserFailure() async {

        viewModel.fullName = "Akshith"
        viewModel.email = "akshith@test.com"
        viewModel.password = "123456"

        mockUsecase.shouldSucceed = false
        mockUsecase.mockError = NSError(domain: "TestError", code: 500)

        let result = await viewModel.createUser()

        XCTAssertFalse(result)
        XCTAssertNotNil(viewModel.errorMessage)
    }
    
    func testCreateUserWhenAlreadyLoading() async {

        viewModel.fullName = "Akshith"
        viewModel.email = "akshith@test.com"
        viewModel.password = "123456"

        viewModel.isLoading = true

        let result = await viewModel.createUser()

        XCTAssertFalse(result)
    }
}
