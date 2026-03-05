//
//  EditableRow.swift
//  UserManagement
//
//  Created by akshith kumar on 05/03/26.
//

import SwiftUI

struct EditableRow: View {
    
    let title: String
    @Binding var text: String
    let isEditing: Bool
        
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if isEditing {
                subText(for: title)
                
                TextField(title, text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            } else {
                Text(text)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(text.isEmpty ? .gray : Color(.label))
                
                subText(for: title)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    func subText(for text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.gray)
    }
}
