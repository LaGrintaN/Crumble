//
//  CreateFolderSheetView.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import SwiftUI

struct CreateFolderSheetView: View {
    @Binding var isPresented: Bool
    let onSave: (String) async throws -> Void
    
    @State private var folderName: String = ""
    @State private var isSaving = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: DesignSystem.Spacing.lg) {
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
                    Text("Folder name")
                        .font(.custom("Rubik", size: 14))
                        .foregroundColor(.crumbleTextSecondary)
                    
                    TextField("Folder name", text: $folderName)
                        .textFieldStyle(EnhancedTextFieldStyle())
                        .focused($isTextFieldFocused)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        #endif
                }
                .padding(.horizontal, DesignSystem.Spacing.lg)
                .padding(.top, DesignSystem.Spacing.lg)
                
                Spacer()
                
                // Save Button
                Button(action: {
                    let trimmedName = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard trimmedName.count >= 2, !isSaving else { return }
                    
                    Task {
                        isSaving = true
                        do {
                            try await onSave(trimmedName)
                            // Only dismiss if save was successful (no error thrown)
                            await MainActor.run {
                                isPresented = false
                                folderName = "" // Reset for next time
                                isSaving = false
                            }
                        } catch {
                            // Error handling is done in ViewModel
                            await MainActor.run {
                                isSaving = false
                            }
                        }
                    }
                }) {
                    if isSaving {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.crumblePrimary)
                            .cornerRadius(DesignSystem.CornerRadius.extraSmall)
                    } else {
                        Text("Create folder")
                            .font(.custom("Rubik", size: 17))
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.crumblePrimary)
                            .cornerRadius(DesignSystem.CornerRadius.extraSmall)
                    }
                }
                .disabled(folderName.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 || isSaving)
                .buttonStyle(ScaleButtonStyle())
                .padding(.horizontal, DesignSystem.Spacing.lg)
                .padding(.bottom, DesignSystem.Spacing.lg)
            }
            .background(Color.white)
            .navigationTitle("Create folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.crumbleTextPrimary)
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .onAppear {
            // Autofocus text field when sheet appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isTextFieldFocused = true
            }
        }
    }
}

#Preview {
    CreateFolderSheetView(isPresented: .constant(true), onSave: { _ in })
}

