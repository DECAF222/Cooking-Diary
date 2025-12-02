//
//  Cooking_DiaryApp.swift
//  Cooking Diary
//
//  Created by Nitish M on 27/11/25.
//

import SwiftUI
import SwiftData
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()

    return true
  }
}

@main
struct Cooking_DiaryApp: App {
    @StateObject private var appState = AppState()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene {
        WindowGroup {
            
            Group{
                if appState.isLoggedIn {
                    HomeScreen()
                }
                else{
                    LoginView()
                }
            }
                .environmentObject(appState)
        }
        .modelContainer(for: [Recipe.self, UserData.self])
    }
}
