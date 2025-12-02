//
//  HomeScreen.swift
//  Cooking Diary
//
//  Created by Nitish M on 02/12/25.
//

import Foundation
import SwiftUI
import FirebaseAuth

struct HomeScreen: View {
    
    @State private var logout = false
    @State private var showToast = false;
    @State private var toastMessage = ""
    func logOut(){
        do{
            try Auth.auth().signOut()
            toastMessage = "Logged out successfully!"
            withAnimation { showToast = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation { showToast = false }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    logout = true
                }
            }
        } catch {
            toastMessage = "Logout failed"
            withAnimation { showToast = true }
        }
    }
    
    func showToastMessage(_ msg: String){
        toastMessage = msg
        withAnimation{
            showToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            withAnimation{
                showToast = false
            }
        })
    }
    
    var body: some View {
        VStack{
            Text("Welomce to Home Screen!")
                .fontWeight(.bold)
                .font(.title)
                .padding()
            
            Button{
                logOut()
            } label: {
                Text("Log out!")
                    .foregroundColor(.red)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.5))
                    .cornerRadius(16)
                    .padding(.horizontal)
            }
        }
        .fullScreenCover(isPresented: $logout){
            LoginView()
        }
        .toast(isShowing:$showToast, message: toastMessage)
    }

}


#Preview {
    HomeScreen()
}
