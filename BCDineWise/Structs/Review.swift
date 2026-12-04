//
//  Review.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import FirebaseFirestore

struct Review: Codable, Identifiable {
    @DocumentID var id: String?
    var recipeNumber = ""
    var dishName = ""
    var stars = 0
    var comment = ""
    var reviewerEmail = ""
    var ownerUID: String?
    var postedOn = Date()
    var imageURL = ""

    var username: String {
        let parts = reviewerEmail.split(separator: "@")
        return String(parts.first ?? "BC student")
    }
}
