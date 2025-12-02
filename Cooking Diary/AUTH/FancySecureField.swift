//
//  FancySecureField.swift
//  Cooking Diary
//
//  Created by Nitish M on 30/11/25.
//

import Foundation
import SwiftUI

struct FancySecureField: View {
    var placeholder: String
    @Binding var text: String
    @FocusState private var focused: Bool
    
    private var shouldFloat: Bool {
        focused || !text.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            Text(placeholder)
                .font(.caption)
                .foregroundColor(shouldFloat ? .orange : .gray)
                .offset(y: shouldFloat ? 0 : 12)
                .animation(.easeInOut(duration: 0.2), value: shouldFloat)

            SecureField("", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .focused($focused)
                .padding(.bottom, 3)

            Rectangle()
                .frame(height: focused ? 2 : 1)
                .foregroundColor(focused ? .orange : .gray.opacity(0.4))
                .animation(.easeInOut(duration: 0.2), value: focused)
        }
    }
}
