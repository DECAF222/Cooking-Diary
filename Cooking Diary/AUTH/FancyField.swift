//
//  FancyField.swift
//  Cooking Diary
//
//  Created by Nitish M on 30/11/25.
//

import Foundation
import SwiftUI

struct FancyField: View{
    
    var placeholder: String = ""
    @Binding var text: String
    @FocusState private var isFocused: Bool
    
    private var shouldFloat: Bool {
        isFocused || !text.isEmpty
    }
    
    var body: some View{
        VStack(alignment: .leading, spacing: 6){
            
            Text(placeholder)
                .font(.caption)
                .foregroundColor(shouldFloat ? .orange : .gray)
                .offset(y: shouldFloat ? 0 : 12)
                .animation(.easeInOut(duration: 0.2), value: shouldFloat)

            TextField("", text: $text)
                .textInputAutocapitalization(.never)
                .focused($isFocused)
                .padding(.bottom, 3)

            Rectangle()
                .frame(height: isFocused ? 2 : 1)
                .foregroundColor(isFocused ? .orange : .gray.opacity(0.4))
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}
