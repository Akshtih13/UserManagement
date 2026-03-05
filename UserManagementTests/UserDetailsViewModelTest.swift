//
//  UserDetailsViewModelTest.swift
//  UserManagementTests
//
//  Created by akshith kumar on 05/03/26.
//

import XCTest
@testable import UserManagement

@MainActor
final class UserDetailsViewModelTest: XCTestCase {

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
    
    var viewModel: UserDetailsViewModel!
    var mockUsecase: MockUserManagementUsecase!

    override func setUp() {
        super.setUp()

        mockUsecase = MockUserManagementUsecase()
        let user = User(
                    id: 1,
                    email: "test@test.com",
                    first_name: "John",
                    last_name: "Doe",
                    avatar: ""
                )
        viewModel = UserDetailsViewModel(usercase: mockUsecase, user: user)
    }

    override func tearDown() {
        viewModel = nil
        mockUsecase = nil
        super.tearDown()
    }

    func testToggleEdit() {

        XCTAssertFalse(viewModel.isEditing)

        viewModel.toggleEdit()

        XCTAssertTrue(viewModel.isEditing)
    }
    
    func testSaveUserSuccess() async {

        mockUsecase.shouldSucceed = true

        let result = await viewModel.saveUser()

        XCTAssertTrue(result)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testSaveUserFailure() async {

        mockUsecase.shouldSucceed = false
        mockUsecase.mockError = NSError(domain: "UpdateError", code: 500)

        let result = await viewModel.saveUser()

        XCTAssertFalse(result)
        XCTAssertNotNil(viewModel.errorMessage)
    }
    
    func testFetchUserDetailsSuccess() async {

        let user = User(
            id: 1,
            email: "john@test.com",
            first_name: "John",
            last_name: "Doe",
            avatar: "avatar.png"
        )

        let response = UserListResponse(
            page: 1,
            per_page: 1,
            total: 1,
            total_pages: 1,
            data: .dataObject(user),
            support: SupportData(
                url: "https://example.com",
                text: "Member since 2020"
            )
        )

        mockUsecase.mockUserDetails = response

        await viewModel.fetchUserDetails()

        XCTAssertEqual(viewModel.name, "John Doe")
        XCTAssertEqual(viewModel.email, "john@test.com")
        XCTAssertEqual(viewModel.avatar, "avatar.png")
    }
    
    func testBindUserDetails() {

        let user = User(
            id: 1,
            email: "john@test.com",
            first_name: "John",
            last_name: "Doe",
            avatar: "avatar.png"
        )

        let response = UserListResponse(
            page: 1,
            per_page: 1,
            total: 1,
            total_pages: 1,
            data: .dataObject(user),
            support: SupportData(
                url: "https://example.com",
                text: "Member since 2020"
            )
        )

        viewModel.bindUserDetails(response)

        XCTAssertEqual(viewModel.name, "John Doe")
        XCTAssertEqual(viewModel.email, "john@test.com")
        XCTAssertEqual(viewModel.username, "John")
        XCTAssertEqual(viewModel.accountURL, "https://example.com")
    }
    
}
