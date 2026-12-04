//
//  ProfileView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore

struct ProfileView: View {
    @FirestoreQuery(collectionPath: "reviews") private var reviews: [Review]
    @FirestoreQuery(collectionPath: "profiles") private var profiles: [Profile]
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var viewModel = ProfileViewModel()

    var myPhotoURL: String {
        let myProfile = profiles.first { $0.id == Auth.auth().currentUser?.uid }
        return myProfile?.photoURL ?? ""
    }

    var myReviews: [Review] {
        let mine = reviews.filter { $0.ownerUID == Auth.auth().currentUser?.uid }
        return mine.sorted { $0.postedOn > $1.postedOn }
    }

    var email: String {
        return Auth.auth().currentUser?.email ?? ""
    }

    var username: String {
        let parts = email.split(separator: "@")
        return String(parts.first ?? "")
    }

    var body: some View {
        NavigationStack {
            List {
                VStack {
                    if viewModel.isUploading {
                        ProgressView("Uploading photo…")
                            .frame(width: 120, height: 120)
                    } else if let url = URL(string: myPhotoURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 120, height: 120)
                        .clipShape(.circle)
                        .accessibilityLabel("Profile photo")
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .foregroundStyle(.secondary)
                    }

                    PhotosPicker("Change Photo", selection: $selectedPhoto, matching: .images)
                        .buttonStyle(.glassProminent)
                        .disabled(viewModel.isUploading)

                    Text(username)
                        .font(.title)
                    Text(email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(myReviews.count) \(myReviews.count == 1 ? "Review" : "Reviews")")
                        .font(.headline)
                        .padding(.top)
                }
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)

                if myReviews.isEmpty {
                    Text("You haven't written any reviews yet. Rate a dish or a dining hall and it will show up here.")
                        .foregroundStyle(.secondary)
                }

                ForEach(myReviews) { review in
                    NavigationLink {
                        AddReviewView(review: review)
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(review.dishName)
                                    .font(.headline)
                                if !review.comment.isEmpty {
                                    Text(review.comment)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("⭐️ \(review.stars)")
                                    .font(.subheadline)
                                Text(review.postedOn.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            Task {
                                await viewModel.deleteData(review)
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedPhoto) {
                Task {
                    await viewModel.saveImage(selectedPhoto)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Sign Out") {
                        viewModel.signOut()
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
}
