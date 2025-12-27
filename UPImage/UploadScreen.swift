//
//  UploadScreen.swift
//  UPImage
//
//  Created by Ricky Vishwas on 27/12/25.
//

import SwiftUI
import PhotosUI

struct UploadScreen: View {

    @StateObject private var viewModel = UploadViewModel()
    @State private var selectedItem: PhotosPickerItem?
    @State private var imageData: Data?

    var body: some View {
        VStack(spacing: 20) {

            PhotosPicker(
                selection: $selectedItem,
                matching: .images
            ) {
                Text("Pick Image")
                    .padding()
                    .background(.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .disabled(viewModel.isLoading)

            if let imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
            }

            if let imageData {
                Button {
                    viewModel.uploadImage(imageData: imageData)
                } label: {
                    Text(viewModel.isLoading ? "Uploading..." : "Upload to Cloudinary")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isLoading)
            }

            if viewModel.isLoading {
                ProgressView()
            }

            if let url = viewModel.uploadedUrl {
                Text("Uploaded URL")
                    .font(.headline)
                Text(url)
                    .font(.caption)
                    .foregroundColor(.blue)
            }

            Spacer()
        }
        .padding()
        .onChange(of: selectedItem) {
            Task {
                if let data = try? await selectedItem?.loadTransferable(type: Data.self) {
                    imageData = data
                }
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
