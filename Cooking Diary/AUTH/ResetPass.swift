//
//  VerifyView.swift
//  Cooking Diary
//

import SwiftUI
import FirebaseAuth

struct ResetPass: View {
    
    @State private var email: String = ""
    @State private var animated: Bool = false
    
    @State private var showToast = false
    @State private var toastMessage = ""
    
    @State private var goToLogin = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                
                FancyField(placeholder: "Email", text: $email)
                    .offset(y: animated ? -90 : -9000)
                    .opacity(animated ? 1 : 0)
                    .animation(.easeInOut(duration: 0.4).delay(0.3), value: animated)
                
                Button {
                    sendVerificationEmail()
                } label: {
                    Text("Reset Password!")
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.white)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(16)
                }
                .offset(y: animated ? 0 : -9000)
                .opacity(animated ? 1 : 0)
                .animation(.easeInOut(duration: 0.4).delay(0.4), value: animated)

                .navigationDestination(isPresented: $goToLogin) {
                    LoginView()
                }
            }
            .padding(.horizontal)
            .navigationTitle("Password Reset")
            .toast(isShowing: $showToast, message: toastMessage)
            .onAppear {
                animated = true
            }
        }
    }
}

extension ResetPass {
    
    // MARK: - Send Verification Email
    func sendVerificationEmail() {
        
        guard !email.isEmpty else {
            showToast("Please enter an email")
            return
        }
        
        // Firebase's built-in function:
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            
            if let error = error {
                showToast(error.localizedDescription)
                return
            }
            
            // SUCCESS
            showToast("Email sent! Check your inbox.")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                goToLogin = true
            }
        }
    }
    
    func showToast(_ msg: String) {
        toastMessage = msg
        withAnimation { showToast = true }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showToast = false }
        }
    }
}

#Preview {
    ResetPass()
}
