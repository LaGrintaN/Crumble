//
//  HomeView.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeFoldersViewModel()
    @State private var showCreateFolderSheet = false
    @State private var showImportContent = false
    @State private var showImportToast = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top Bar
                    HStack {
                        // Left: Search icon
                        Button(action: {
                            // TODO: Implement search
                        }) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.crumbleTextPrimary)
                        }
                        .frame(width: 44, height: 44)
                        
                        Spacer()
                        
                        // Center: Logo
                        Image("logo 1")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 40)
                        
                        Spacer()
                        
                        // Right: Profile icon
                        Button(action: {
                            // TODO: Implement profile
                        }) {
                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.crumbleTextPrimary)
                        }
                        .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, DesignSystem.Spacing.lg)
                    .padding(.top, DesignSystem.Spacing.md)
                    .padding(.bottom, DesignSystem.Spacing.sm)
                    
                    // Header
                    VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
                        Text("Folders")
                            .font(.custom("Rubik", size: 18))
                            .fontWeight(.semibold)
                            .tracking(-0.6)
                            .foregroundColor(.crumbleTextPrimary)
                        
                        Text("Find all your personal and shared content here.")
                            .font(.rubikBody)
                            .foregroundColor(.crumbleTextSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, DesignSystem.Spacing.lg)
                    .padding(.top, DesignSystem.Spacing.md)
                    .padding(.bottom, DesignSystem.Spacing.sm)
                    
                    // Divider
                    Divider()
                        .background(Color.crumbleTextSecondary.opacity(0.2))
                    
                    // Content Area
                    if viewModel.isLoading && viewModel.folders.isEmpty {
                        // Loading State
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                        Spacer()
                    } else if let errorMessage = viewModel.errorMessage {
                        // Error State
                        Spacer()
                        VStack(spacing: DesignSystem.Spacing.md) {
                            Text(errorMessage)
                                .font(.rubikBody)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, DesignSystem.Spacing.lg)
                            
                            Button(action: {
                                Task {
                                    await viewModel.refresh()
                                }
                            }) {
                                Text("Retry")
                                    .font(.custom("Rubik", size: 17))
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, DesignSystem.Spacing.lg)
                                    .padding(.vertical, DesignSystem.Spacing.sm)
                                    .background(Color.crumblePrimary)
                                    .cornerRadius(DesignSystem.CornerRadius.extraSmall)
                            }
                            .buttonStyle(ScaleButtonStyle())
                        }
                        Spacer()
                    } else if viewModel.folders.isEmpty {
                        // Empty State
                        Spacer()
                        VStack(spacing: DesignSystem.Spacing.lg) {
                            VStack(spacing: DesignSystem.Spacing.sm) {
                                Text("Board is the home for all your folders")
                                    .font(.custom("Rubik", size: 18))
                                    .fontWeight(.semibold)
                                    .tracking(-0.6)
                                    .foregroundColor(.crumbleTextPrimary)
                                    .multilineTextAlignment(.center)
                                
                                Text("Find all your personal and shared folders here. Create a folder to get started.")
                                    .font(.rubikBody)
                                    .foregroundColor(.crumbleTextSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.horizontal, DesignSystem.Spacing.lg)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spacing.xxl)
                        Spacer()
                    } else {
                        // Folders List
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(viewModel.folders) { folder in
                                    FolderRowView(folder: folder) {
                                        // TODO: Navigate to FolderDetailView
                                        print("Tapped folder: \(folder.name)")
                                    }
                                    
                                    if folder.id != viewModel.folders.last?.id {
                                        Divider()
                                            .background(Color.crumbleTextSecondary.opacity(0.1))
                                            .padding(.leading, DesignSystem.Spacing.lg + 24 + DesignSystem.Spacing.md)
                                    }
                                }
                            }
                            .padding(.top, DesignSystem.Spacing.sm)
                        }
                    }
                    
                    // Bottom Actions (Always Visible)
                    VStack(spacing: 0) {
                        Divider()
                            .background(Color.crumbleTextSecondary.opacity(0.2))
                        
                        VStack(spacing: DesignSystem.Spacing.md) {
                            // Primary Button: Import Content
                            Button(action: {
                                showImportContent = true
                            }) {
                                HStack(spacing: DesignSystem.Spacing.sm) {
                                    Image(systemName: "link")
                                        .font(.system(size: 18, weight: .medium))
                                    Text("Import Content")
                                        .font(.custom("Rubik", size: 17))
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.crumblePrimary)
                                .cornerRadius(DesignSystem.CornerRadius.extraSmall)
                            }
                            .buttonStyle(ScaleButtonStyle())
                            .accessibilityLabel("Import Content")
                            
                            // Secondary Button: Create New Folder
                            Button(action: {
                                showCreateFolderSheet = true
                            }) {
                                HStack(spacing: DesignSystem.Spacing.sm) {
                                    Image(systemName: "folder.badge.plus")
                                        .font(.system(size: 18, weight: .medium))
                                    Text("Create New Folder")
                                        .font(.custom("Rubik", size: 17))
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.crumblePrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.extraSmall)
                                        .stroke(Color.crumblePrimary, lineWidth: 1)
                                )
                            }
                            .buttonStyle(ScaleButtonStyle())
                            .accessibilityLabel("Create New Folder")
                        }
                        .padding(.horizontal, DesignSystem.Spacing.lg)
                        .padding(.top, DesignSystem.Spacing.md)
                        .padding(.bottom, DesignSystem.Spacing.lg)
                        .background(Color.white)
                    }
                }
            }
            .navigationBarHidden(true)
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                // MVP: Load folders immediately (no auth required)
                print("📂 [HomeView] Loading folders")
                await viewModel.loadFolders()
            }
            .sheet(isPresented: $showCreateFolderSheet) {
                CreateFolderSheetView(isPresented: $showCreateFolderSheet) { folderName in
                    try await viewModel.createFolder(name: folderName)
                }
            }
            .sheet(isPresented: $showImportContent) {
                ImportContentView(isPresented: $showImportContent) {
                    // Show success toast when import completes
                    showImportToast = true
                }
            }
            .toast(isPresented: $showImportToast, message: "Imported!", style: .success)
        }
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview("Empty State") {
    HomeView()
}

#Preview("With Folders") {
    HomeView()
}
