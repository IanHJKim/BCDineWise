//
//  Profile.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import FirebaseFirestore

struct Profile: Codable, Identifiable {
    @DocumentID var id: String?
    var photoURL = ""
}
