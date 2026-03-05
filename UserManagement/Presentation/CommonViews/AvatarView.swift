//
//  AvatarView.swift
//  UserManagement
//
//  Created by akshith kumar on 04/03/26.
//

import SwiftUI
import SDWebImageSwiftUI

struct AvatarView: View {
    
    @State var image: String?
    @State var name: String = ""
    @State var size: CGFloat = 100
    @State var isEditable: Bool = true
    
    @State private var showOptions = false
    @State private var showPicker = false
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
    @State private var selectedImage: UIImage?
    
    private var initials: String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }
    
    var body: some View {
        ZStack {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else if let image = image {
                if let urlImg = URL(string: image) {
                    WebImage(url: urlImg)
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                        .clipShape(Circle())
                } else {
                    createImageView(named:"person.circle")
                        .frame(width: size, height: size)
                        .clipShape(Circle())
                }
            } else {
                Text(initials)
                    .font(.system(size: size / 2, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: size, height: size)
                    .background(Color.blue)
                    .clipShape(Circle())
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if isEditable {
                showCameraBtn()
            }
        }
        .confirmationDialog("Select Image", isPresented: $showOptions) {
            
            Button("Camera") {
                sourceType = .camera
                showPicker = true
            }
            
            Button("Photo Library") {
                sourceType = .photoLibrary
                showPicker = true
            }
            
        }
        
        .sheet(isPresented: $showPicker) {
            ImagePickerView(sourceType: sourceType, selectedImage: $selectedImage)
        }
    }
 
}

extension AvatarView {
    func showCameraBtn() -> some View {
        Button {
            showOptions = true
        } label: {
            createImageView(named: "camera.fill")
                .tint(Color.white)
                .frame(width: 20, height: 20)
                .padding(5)
                .background(.gray)
                .clipShape(Circle())
            
        }
    }
    
    func createImageView(named: String) -> some View {
        Image(systemName: named)
            .resizable()
            .scaledToFit()
    }
}

#Preview {
    AvatarView()
}
