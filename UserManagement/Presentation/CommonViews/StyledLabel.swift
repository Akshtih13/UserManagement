//
//  StyledLabel.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI

struct StyledLabel: View {
   @State var text: String
    var font: UIFont = StyleSheet.Font.labelMedium()
    var alignment: TextAlignment = .leading
    var numberofLines: Int = 0
    
    var body: some View {
       Text(text)
            .font(Font(font))
            .multilineTextAlignment(alignment)
            .lineLimit(numberofLines)
    }
}

#Preview {
    StyledLabel(text: "Sample", font: .systemFont(ofSize: 16, weight: .medium), alignment: .leading)
        .padding()
}

