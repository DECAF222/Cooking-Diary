//
//  Recipe.swift
//  Cooking Diary
//
//  Created by Nitish M on 28/11/25.
//

import Foundation
import SwiftUI
import SwiftData

@Model
class Recipe{
    var id: UUID = UUID()
    var title: String
    var steps: [String]
    var ingridients: [String]
    var isPublic: Bool
    var imageURL: URL?
    
    init(id: UUID, title: String, steps: [String], ingridients: [String], isPublic: Bool, imageURL: URL? = nil) {
        self.id = id
        self.title = title
        self.steps = steps
        self.ingridients = ingridients
        self.isPublic = isPublic
        self.imageURL = imageURL
    }
}
