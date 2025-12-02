//
//  UserData.swift
//  Cooking Diary
//
//  Created by Nitish M on 30/11/25.
//

import Foundation
import SwiftUI
import SwiftData

@Model
class UserData {
    @Attribute(.unique) var uid: String
    var username: String
    var password: String
    
    init(uid: String, username: String, password: String) {
        self.uid = uid
        self.username = username
        self.password = password
    }
}
