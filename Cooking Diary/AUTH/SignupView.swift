//
//  SignupView.swift
//

import SwiftUI
import FirebaseAuth

// MARK: - SIGNUP VIEW
struct SignupView: View {

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    @State private var goToLogin = false

    @State private var showToast = false
    @State private var toastMessage = ""

    @State private var animateForm = false
    @State private var isLoading = false

    @State private var keyboardHeight: CGFloat = 0
    @FocusState private var isFieldFocused: Bool
    
    @State private var emailVerify = false
    // MARK: - Toast
    func showToastMessage(_ msg: String) {
        toastMessage = msg
        withAnimation { showToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showToast = false }
        }
    }

    // MARK: - Firebase Signup + Email Verification
    func signupWithFirebase() {

        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            showToastMessage("All fields are required")
            return
        }

        isLoading = true

        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                DispatchQueue.main.async {
                    isLoading = false
                    showToastMessage(error.localizedDescription)
                }
                return
            }

            if let changeRequest = Auth.auth().currentUser?.createProfileChangeRequest() {
                changeRequest.displayName = self.name
                changeRequest.commitChanges { _ in }
            }

            if emailVerify{
                Auth.auth().currentUser?.sendEmailVerification { error in
                    DispatchQueue.main.async {
                        isLoading = false

                        if let error = error {
                            showToastMessage("Error sending verification email: \(error.localizedDescription)")
                            return
                        }

                        showToastMessage("Verification email sent! Check your inbox.")
                        do {
                            try Auth.auth().signOut()
                        } catch {
                            print("Error signing out after signup: \(error)")
                        }

                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            goToLogin = true
                        }
                    }
                }
            }
            else{
                isLoading = false
                showToastMessage("Skipping email verification (Dev Mode)")

                do { try Auth.auth().signOut() } catch {}

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    goToLogin = true
                }
            }
        }
    }

    // MARK: - UI
    var body: some View {
        NavigationStack {

            VStack(spacing: 30) {

                Spacer()

                FancyField(placeholder: "Name", text: $name)
                    .offset(x: animateForm ? 0 : -40)
                    .opacity(animateForm ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.1), value: animateForm)

                FancyField(placeholder: "Email", text: $email)
                    .offset(x: animateForm ? 0 : -40)
                    .opacity(animateForm ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.3), value: animateForm)

                FancySecureField(placeholder: "Password", text: $password)
                    .offset(x: animateForm ? 0 : -40)
                    .opacity(animateForm ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.5), value: animateForm)

                Button(action: signupWithFirebase) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Sign Up")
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
                .scaleEffect(animateForm ? 1 : 0.9)
                .opacity(animateForm ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.6), value: animateForm)
                
                Text("OR")
                    .foregroundColor(.gray)
                    .font(.system(size: 16, weight: .medium))
                    .opacity(animateForm ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.6), value: animateForm)

                // MARK: GOOGLE BUTTON (placeholder)
                Button(action: {
                    showToastMessage("Google Sign-In coming soon!")
                }) {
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
                            .background(
                                Color.white
                                    .cornerRadius(16)
                            )
                    )
                }
                .padding(.horizontal)
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                .offset(y: animateForm ? 0 : 20)
                .opacity(animateForm ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.45), value: animateForm)

                Spacer()

                // MARK: LOGIN LINK
                HStack {
                    Text("Already have an account?")
                        .foregroundColor(.gray)

                    Button("Login") {
                        goToLogin = true
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.semibold)
                }
                .opacity(animateForm ? 1 : 0)
                .animation(.easeOut(duration: 0.3).delay(0.5), value: animateForm)
            }
            .padding()
            .navigationTitle("Sign Up")
            .toast(isShowing: $showToast, message: toastMessage)
            .onAppear { animateForm = true }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { value in
                if let frame = value.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    keyboardHeight = frame.height
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                keyboardHeight = 0
            }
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
            // NAVIGATION
            .fullScreenCover(isPresented: $goToLogin) {
                LoginView()
            }
        }
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
    func toast(isShowing: Binding<Bool>, message: String) -> some View {
        ZStack {
            self

            if isShowing.wrappedValue {
                Text(message)
                    .font(.system(size: 14))
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.black.opacity(0.85))
                    .cornerRadius(12)
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
    }
}

// MARK: - PREVIEW
#Preview {
    SignupView()
}
