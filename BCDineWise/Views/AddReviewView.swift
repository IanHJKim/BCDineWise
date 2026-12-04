//
//  AddReviewView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

struct AddReviewView: View {
    @State var review: Review
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isUploading = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            Text(review.dishName)
                .font(.title2)
                .bold()

            HStack {
                ForEach(1...5, id: \.self) { number in
                    Button {
                        review.stars = number
                    } label: {
                        Image(systemName: number <= review.stars ? "star.fill" : "star")
                            .font(.largeTitle)
                            .foregroundStyle(.yellow)
                    }
                    .accessibilityLabel("\(number) stars")
                }
            }
            .padding(.vertical)

            TextField("What did you think?", text: $review.comment, axis: .vertical)
                .textFieldStyle(.roundedBorder)

            PhotosPicker("Choose Photo", selection: $selectedPhoto, matching: .images)
                .buttonStyle(.glassProminent)
                .padding(.top)

            if isUploading {
                ProgressView("Uploading photo…")
            } else if let url = URL(string: review.imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(maxWidth: .infinity)
                .clipShape(.rect(cornerRadius: 12))
            }

            Spacer()
        }
        .padding()
        .navigationBarBackButtonHidden()
        .onChange(of: selectedPhoto) {
            saveImage()
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveData()
                }
                .disabled(review.stars == 0 || isUploading)
            }
        }
    }

    func saveData() {
        if review.ownerUID == nil {
            review.ownerUID = Auth.auth().currentUser?.uid
            review.reviewerEmail = Auth.auth().currentUser?.email ?? ""
        }
        Task {
            do {
                let reviews = Firestore.firestore().collection("reviews")
                var document = reviews.document()
                if let id = review.id {
                    document = reviews.document(id)
                }
                let data = try Firestore.Encoder().encode(review)
                try await document.setData(data)
                dismiss()
            } catch {
                print("😡 ERROR: Could not save the review of \(review.dishName). \(error.localizedDescription)")
            }
        }
    }

    func saveImage() {
        guard let selectedPhoto else {
            return
        }
        isUploading = true
        Task {
            do {
                guard let data = try await selectedPhoto.loadTransferable(type: Data.self) else {
                    print("😡 ERROR: Could not read the selected photo.")
                    isUploading = false
                    return
                }
                let photoReference = Storage.storage().reference().child("reviews/\(UUID().uuidString).jpg")
                let _ = try await photoReference.putDataAsync(data)
                let url = try await photoReference.downloadURL()
                review.imageURL = url.absoluteString
            } catch {
                print("😡 ERROR: Could not upload the photo. \(error.localizedDescription)")
            }
            isUploading = false
        }
    }
}

#Preview {
    NavigationStack {
        AddReviewView(review: Review(recipeNumber: "333110", dishName: "Bao Bun Station"))
    }
}
