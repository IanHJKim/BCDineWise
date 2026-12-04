//
//  ProfileViewModel.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import Observation
import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

@Observable
class ProfileViewModel {
    var isUploading = false

    func deleteData(_ review: Review) async {
        guard let id = review.id else {
            print("😡 ERROR: Tried to delete a review that has no id.")
            return
        }
        do {
            try await Firestore.firestore().collection("reviews").document(id).delete()
        } catch {
            print("😡 ERROR: Could not delete the review of \(review.dishName). \(error.localizedDescription)")
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }

    func saveImage(_ selectedPhoto: PhotosPickerItem?) async {
        guard let selectedPhoto else {
            return
        }
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: No one is signed in, so the profile photo can't be saved.")
            return
        }
        isUploading = true
        do {
            guard let data = try await selectedPhoto.loadTransferable(type: Data.self) else {
                print("😡 ERROR: Could not read the selected profile photo.")
                isUploading = false
                return
            }
            let photoReference = Storage.storage().reference().child("profiles/\(uid).jpg")
            let metadata = StorageMetadata()
            metadata.contentType = "image/jpeg"
            let _ = try await photoReference.putDataAsync(data, metadata: metadata)
            let url = try await photoReference.downloadURL()
            await saveData(Profile(id: uid, photoURL: url.absoluteString))
        } catch {
            print("😡 ERROR: Could not upload the profile photo. \(error.localizedDescription)")
        }
        isUploading = false
    }

    func saveData(_ profile: Profile) async {
        guard let id = profile.id else {
            print("😡 ERROR: Tried to save a profile that has no id.")
            return
        }
        do {
            let document = Firestore.firestore().collection("profiles").document(id)
            let data = try Firestore.Encoder().encode(profile)
            try await document.setData(data)
        } catch {
            print("😡 ERROR: Could not save the profile photo's web address. \(error.localizedDescription)")
        }
    }
}
