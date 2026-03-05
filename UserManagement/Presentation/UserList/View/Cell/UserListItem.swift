//
//  UserListItem.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI

struct UserListItem: View {
    
    var image: String?
    var name: String
    var email: String
    var mobileNumber: String
    
    var body: some View {
        HStack {
            AvatarView(image: image, size: 60, isEditable: false)
            VStack(alignment: .leading) {
                StyledLabel(text: name)
                if !email.isEmpty {
                    StyledLabel(text: "email: \(email)", font: StyleSheet.Font.labelSmall())
                }
                if !mobileNumber.isEmpty {
                    StyledLabel(text: "Mob: \(mobileNumber)", font: StyleSheet.Font.labelSmall())
                }
            }
            .padding(8)
        }
    }
}

    
