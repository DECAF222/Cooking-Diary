//
//  LoginView.swift
//  Cooking Diary
//

import SwiftUI
import FirebaseAuth
import GoogleSignIn
import GoogleSignInSwift

struct LoginView: View {
    
    @State private var username = ""
    @State private var password = ""
    
    @State private var animate = false
    @State private var isLoading = false
    @State private var loginError = ""
    
    @State private var goToSignup = false
    @State private var goToVerify = false
    
    @State private var showToast = false
    @State private var toastMessage = ""
    
    @State private var loggedIn = false
    
    // Keyboard Handling
    @State private var keyboardHeight: CGFloat = 0
    @FocusState private var isFieldFocused: Bool
    
    func showToastMessage(_ msg: String) {
        toastMessage = msg
        withAnimation { showToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showToast = false }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                
                Spacer()
                
                // MARK: EMAIL
                FancyField(placeholder: "Email", text: $username)
                    .focused($isFieldFocused)
                    .offset(x: animate ? 0 : -40)
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.1), value: animate)
                
                // MARK: PASSWORD
                FancySecureField(placeholder: "Password", text: $password)
                    .focused($isFieldFocused)
                    .offset(x: animate ? 0 : -40)
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.25), value: animate)
                
                // MARK: LOGIN BUTTON
                Button(action: loginUser) {
                    HStack {
                        if isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Login")
                                .fontWeight(.semibold)
                        }
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.orange)
                    .cornerRadius(16)
                }
                .disabled(isLoading)
                .padding(.horizontal)
                .scaleEffect(animate ? 1 : 0.9)
                .opacity(animate ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.35), value: animate)
                
                // MARK: FORGOT PASSWORD
                HStack {
                    Text("Forgot Password?")
                        .foregroundColor(.gray)
                    
                    Button("Reset Here!") {
                        goToVerify = true
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.semibold)
                }
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 0.3).delay(0.45), value: animate)
                
                // MARK: OR
                Text("OR")
                    .foregroundColor(.gray)
                    .font(.system(size: 16, weight: .medium))
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.55), value: animate)
                
                // MARK: GOOGLE BUTTON
                Button(action: signInWithGoogle) {
                    HStack(spacing: 12) {
                        Image("Google")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 26, height: 26)
                        
                        Text("Sign in with Google")
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            .background(Color.white.cornerRadius(16))
                    )
                }
                .padding(.horizontal)
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                .offset(y: animate ? 0 : 20)
                .opacity(animate ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.65), value: animate)
                
                Spacer()
                
                // MARK: SIGNUP REDIRECT
                HStack {
                    Text("Don't have an account?")
                        .foregroundColor(.gray)
                    
                    Button("Sign Up") {
                        goToSignup = true
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.semibold)
                }
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 0.3).delay(0.75), value: animate)
                
            }
            .padding()
            .offset(y: -keyboardHeight * 0.20) // move view + title up when keyboard appears
            .animation(.easeInOut(duration: 0.25), value: keyboardHeight)
            
            .navigationTitle("Login")
            
            // Keyboard Toolbar (Down Arrow)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button {
                        hideKeyboard()
                        isFieldFocused = false
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.title2)
                    }
                }
            }
            
            // Toast
            .toast(isShowing: $showToast, message: toastMessage)
            
            .onAppear { animate = true }
            
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { value in
                if let frame = value.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    keyboardHeight = frame.height
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                keyboardHeight = 0
            }
            
            // MARK: NAVIGATION DESTINATIONS
            .fullScreenCover(isPresented: $goToSignup) {
                SignupView()
            }
            .navigationDestination(isPresented: $goToVerify) {
                ResetPass()
            }
            
            .fullScreenCover(isPresented: $loggedIn){
                HomeScreen()
            }
        }
    }
}

extension LoginView {
    
    // MARK: LOGIN USER
    func loginUser() {
        guard !username.isEmpty, !password.isEmpty else {
            showToastMessage("Please fill all fields")
            return
        }
        
        isLoading = true
        
        Auth.auth().signIn(withEmail: username, password: password) { _, error in
            
            DispatchQueue.main.async {
                isLoading = false
            }
            
            if let error = error {
                showToastMessage(error.localizedDescription)
                return
            }
            
            showToastMessage("Logged in successfully!")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                loggedIn = true
            }
        }
    }
    
    
    // MARK: GOOGLE LOGIN
    func signInWithGoogle() {
        guard let rootVC = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first?.rootViewController else { return }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootVC) { result, error in
            
            if let error = error {
                showToastMessage(error.localizedDescription)
                return
            }
            
            guard
                let idToken = result?.user.idToken?.tokenString,
                let accessToken = result?.user.accessToken.tokenString
            else { return }
            
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: accessToken
            )
            
            Auth.auth().signIn(with: credential) { _, error in
                if let error = error {
                    showToastMessage(error.localizedDescription)
                    return
                }
                
                showToastMessage("Google Login Successful!")
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    loggedIn = true
                }
            }
        }
    }
}


#Preview {
    LoginView()
}
