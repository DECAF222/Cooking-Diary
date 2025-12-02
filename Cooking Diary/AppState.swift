//
//  AppState.swift
//  Cooking Diary
//
//  Created by Nitish M on 02/12/25.
//

import Foundation
import SwiftUI
import FirebaseAuth
internal import Combine

final class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    
    init(){
        self.isLoggedIn = Auth.auth().currentUser != nil
    }
}
