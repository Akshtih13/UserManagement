//
//  URLSectionView.swift
//  UserManagement
//
//  Created by akshith kumar on 05/03/26.
//

import SwiftUI

struct URLSectionView: View {
    
    @Binding var url: String
    @Binding var text: String
    let isEditing: Bool
    @Environment(\.openURL) var openURL
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            accountType()
            membersView()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 3)
    }
    
}

extension URLSectionView {
    
    func accountType() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if isEditing {
                subText(for:"Account Type")
                TextField("Enter URL", text: $url)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
            } else {
                Button {
                    guard let link = URL(string: url) else { return }
                    openURL(link)
                } label: {
                    VStack(alignment: .leading) {
                        Text(url)
                            .multilineTextAlignment(.leading)
                            .font(.headline)
                            .foregroundColor(.blue)
                            .underline()
                        subText(for:"Account Type")
                    }
                }
            }
        }
    }
    
    func membersView() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if isEditing {
                subText(for:"Member Since")
                TextField("Enter text", text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            } else {
                Text(text.isEmpty ? "TEXT" : text)
                    .font(.headline)
                    .foregroundColor(text.isEmpty ? .gray : Color(.label))
                subText(for: "Member Since")
            }
        }
    }
    
    func subText(for text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.gray)
    }
}


