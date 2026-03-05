//
//  CustomTextField.swift
//  UserManagement
//
//  Created by akshith kumar on 05/03/26.
//

import SwiftUI


struct CustomTextField: View {
    
    let title: String
    let placeholder: String
    var isSecureTextEntry: Bool = false
    @Binding var text: String
    @State var toggleMasking: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            if isSecureTextEntry {
                showMashedTextField()
            } else {
                TextField(placeholder, text: $text)
                    .padding()
                    .background( roundedRectangle() )
            }
        }
    }
    
    func showMashedTextField() -> some View {
        HStack {
            if toggleMasking {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
            Button {
                toggleMasking.toggle()
            } label: {
                Image(systemName: toggleMasking ? "eye.slash" : "eye")
                    .tint(Color.gray)
            }
        }
        .padding()
        .background( roundedRectangle() )
    }
    
    func roundedRectangle() -> some View {
        RoundedRectangle(cornerRadius: 10)
            .stroke(Color.gray.opacity(0.3))
    }
}
