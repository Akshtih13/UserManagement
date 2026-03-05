//
//  ConnectionError.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import Foundation

public protocol ConnectionError: Error {
    var isInternetConnectionError: Bool { get }
}

public extension Error {

    var errorCode: Int {
        if let err = self as? DataTransferError, case .networkFailure(let networkError) = err, case .error(let statusCode, _) = networkError {
            return statusCode
        }

        if let err = self as? DataTransferError, case .noContent = err {
            return 404
        }
        return -1
    }

    var isInternetConnectionError: Bool {
        guard let error = self as? ConnectionError, error.isInternetConnectionError else {
            return false
        }
        return true
    }
    
    var isBadRequest: Bool {
        guard let dtError = self as? DataTransferError else {
            return false
        }
        switch dtError {
        case .badRequest:
            return true
        default:
            return false
        }
    }

    var isNoContent: Bool {
        guard let dtError = self as? DataTransferError else {
            return false
        }
        switch dtError {
        case .noContent:
            return true
        default:
            return false
        }
    }

    var isUnAuthorizedAction: Bool {
        guard let dtError = self as? DataTransferError else {
            return false
        }
        switch dtError {
        case .unAuthorizedAction:
            return true
        default:
            return false
        }
    }

    var isFinishedPaginatingError: Bool {
        errorCode == 404
    }

    var unauthorizedError: Bool {
        errorCode == 401
    }

    var isCriticalError: Bool {
        guard let dtError = self as? DataTransferError else {
            return false
        }
        switch dtError {
        case .criticalError:
            return true
        default:
            return false
        }
    }
}
