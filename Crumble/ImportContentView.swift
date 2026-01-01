//
//  ImportContentView.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import SwiftUI

struct ImportContentView: View {
    @Binding var isPresented: Bool
    let onImportSuccess: () -> Void
    
    @State private var linkText: String = ""
    @State private var isImporting = false
    @State private var showPasteError = false
    @State private var pasteErrorMessage = ""
    @FocusState private var isTextFieldFocused: Bool
    
    private var isLinkValid: Bool {
        let trimmed = linkText.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && (trimmed.contains(".") || trimmed.hasPrefix("http"))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Content
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
                        // Section Header
                        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
                            Text("Import content")
                                .font(.custom("Rubik", size: 24))
                                .fontWeight(.bold)
                                .foregroundColor(.crumblePrimary)
                            
                            Text("Got a post you want to save? Copy the link and paste it here to add it to your Crumbs collection.")
                                .font(.rubikBody)
                                .foregroundColor(.crumbleTextSecondary)
                        }
                        .padding(.horizontal, DesignSystem.Spacing.lg)
                        .padding(.top, DesignSystem.Spacing.lg)
                        
                        // Link Input Field
                        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
                            Text("Link")
                                .font(.custom("Rubik", size: 14))
                                .foregroundColor(.crumbleTextSecondary)
                            
                            TextField("Link", text: $linkText)
                                .textFieldStyle(EnhancedTextFieldStyle())
                                .focused($isTextFieldFocused)
                                #if os(iOS)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.URL)
                                #endif
                                .disabled(isImporting)
                        }
                        .padding(.horizontal, DesignSystem.Spacing.lg)
                        
                        // Paste Link Button
                        Button(action: handlePasteLink) {
                            Text("Paste Link")
                                .font(.custom("Rubik", size: 14))
                                .fontWeight(.medium)
                                .foregroundColor(.crumblePrimary)
                        }
                        .disabled(isImporting)
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, DesignSystem.Spacing.lg)
                        
                        // Paste Error Message
                        if showPasteError {
                            Text(pasteErrorMessage)
                                .font(.custom("Rubik", size: 12))
                                .foregroundColor(.red)
                                .padding(.horizontal, DesignSystem.Spacing.lg)
                                .padding(.top, -DesignSystem.Spacing.sm)
                        }
                    }
                    .padding(.bottom, DesignSystem.Spacing.lg)
                }
                
                // Primary Import Button
                VStack(spacing: 0) {
                    Divider()
                        .background(Color.crumbleTextSecondary.opacity(0.2))
                    
                    Button(action: handleImport) {
                        HStack(spacing: DesignSystem.Spacing.sm) {
                            if isImporting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 18, weight: .medium))
                            }
                            Text("Import content")
                                .font(.custom("Rubik", size: 17))
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(isLinkValid && !isImporting ? Color.crumblePrimary : Color.crumblePrimary.opacity(0.5))
                        .cornerRadius(DesignSystem.CornerRadius.extraSmall)
                    }
                    .disabled(!isLinkValid || isImporting)
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.horizontal, DesignSystem.Spacing.lg)
                    .padding(.top, DesignSystem.Spacing.md)
                    .padding(.bottom, DesignSystem.Spacing.lg)
                }
                .background(Color.white)
            }
            .background(Color.white)
            .navigationTitle("Import content")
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
                    .disabled(isImporting)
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
    
    private func handlePasteLink() {
        #if os(iOS)
        let pasteboard = UIPasteboard.general
        if let clipboardString = pasteboard.string?.trimmingCharacters(in: .whitespacesAndNewlines),
           !clipboardString.isEmpty {
            linkText = clipboardString
            showPasteError = false
            pasteErrorMessage = ""
        } else {
            showPasteError = true
            pasteErrorMessage = "No link found in clipboard."
            // Hide error after 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showPasteError = false
            }
        }
        #else
        // macOS fallback - not implemented for MVP
        showPasteError = true
        pasteErrorMessage = "Paste functionality not available."
        #endif
    }
    
    private func handleImport() {
        guard isLinkValid && !isImporting else { return }
        
        isImporting = true
        showPasteError = false
        
        Task {
            // Simulate network call
            try? await Task.sleep(nanoseconds: UInt64.random(in: 600_000_000...1_000_000_000))
            
            // TODO: Parse link and create Content item, then attach to selected folder.
            
            await MainActor.run {
                isImporting = false
                isPresented = false
                onImportSuccess()
            }
        }
    }
}

#Preview {
    ImportContentView(isPresented: .constant(true), onImportSuccess: {})
}

