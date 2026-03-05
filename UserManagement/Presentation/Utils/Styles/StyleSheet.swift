//
//  StyleSheet.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//
import UIKit

enum StyleSheet {
    
    enum Font {
        enum Weight: String, CaseIterable {
            case regular
            case medium, mediumItalic
            case black, blackItalic
            case bold, boldItalic
            case semiBold, semiBoldItalic
        }

        static func textLable() -> UIFont {
            return .systemFont(ofSize: 16, weight: .regular)
        }
        
        static func textLableSemiBold() -> UIFont {
            return .systemFont(ofSize: 16, weight: .semibold)
        }

        static func labelMedium() -> UIFont {
            return .systemFont(ofSize: 16, weight: .medium)
        }

        static func labelSmall() -> UIFont {
            return .systemFont(ofSize: 12, weight: .medium)
        }

        static func largeSemiBold() -> UIFont {
            return .systemFont(ofSize: 16, weight: .semibold)
        }

        static func mediumSemiBold() -> UIFont {
            return .systemFont(ofSize: 14, weight: .semibold)
        }
    }
    
}

