//
//  UserListNavigationBar.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI

struct UserListNavigationBar: View {
    var onBack: () -> Void = {}
    var onAdd: () -> Void = {}
    var onSearch: () -> Void = {}
    var onNotification: () -> Void = {}
    var onMenu: () -> Void = {}
    var isMyprofile: Bool = false
    
    var body: some View {
        HStack {
            
            // Back Button
            Button(action: onBack) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 18, weight: .medium))
            }
            if isMyprofile {
                Spacer()
                StyledLabel(text: "My Profile", font: StyleSheet.Font.largeSemiBold())
            }
            Spacer()
            
            // Right Icons
            HStack(spacing: 20) {
                if !isMyprofile {
                    Button(action: onAdd) {
                        Image(systemName: "plus")
                    }
                    
                    Button(action: onSearch) {
                        Image(systemName: "magnifyingglass")
                    }
                    
                    Button(action: onNotification) {
                        Image(systemName: "bell")
                    }
                }
                Button(action: onMenu) {
                    Image(systemName: "ellipsis")
                        .rotationEffect(Angle(degrees: 90))
                }
            }
        }
        .padding()
        .foregroundColor(Color(UIColor.label))
        .background(Color(UIColor.systemBackground))
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}

#Preview {
    UserListNavigationBar()
}
