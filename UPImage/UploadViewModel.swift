//
//  UploadViewModel.swift
//  UPImage
//
//  Created by Ricky Vishwas on 27/12/25.
//

import Foundation
import SwiftUI
internal import Combine


extension Data {
    mutating func append(_ string: String) {
        self.append(string.data(using: .utf8)!)
    }
}


@MainActor
class UploadViewModel: ObservableObject {

    @Published var uploadedUrl: String?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func uploadImage(imageData: Data) {
        isLoading = true
        errorMessage = nil
        uploadedUrl = nil

        let boundary = UUID().uuidString
        let url = URL(string: "http://192.168.29.136:3000/api/upload")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        var body = Data()

        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n")
        body.append("Content-Type: image/jpeg\r\n\r\n")
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n")

        request.httpBody = body

        Task {
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                let result = try JSONDecoder().decode(UploadResponse.self, from: data)
                uploadedUrl = result.url
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

struct UploadResponse: Decodable {
    let url: String
}
