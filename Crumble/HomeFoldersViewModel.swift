//
//  HomeFoldersViewModel.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import Foundation
import SwiftUI

@MainActor
class HomeFoldersViewModel: ObservableObject {
    @Published var folders: [FolderListItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let folderService = FolderService.shared
    
    // MARK: - Load Folders
    
    func loadFolders() async {
        // MVP: Use device owner ID (no auth required)
        let ownerId = DeviceOwnerManager.shared.deviceOwnerId
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let fetchedFolders = try await folderService.fetchFolders(for: ownerId)
            await MainActor.run {
                folders = fetchedFolders.map { FolderListItem(from: $0) }
                isLoading = false
                errorMessage = nil
                print("✅ [HomeFoldersViewModel] Loaded \(folders.count) folders")
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to load folders. Please try again."
                isLoading = false
                print("❌ [HomeFoldersViewModel] Error loading folders: \(error)")
            }
        }
    }
    
    // MARK: - Create Folder
    
    func createFolder(name: String) async throws {
        // MVP: Use device owner ID (no auth required)
        let ownerId = DeviceOwnerManager.shared.deviceOwnerId
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let newFolder = try await folderService.createFolder(name: name, ownerId: ownerId)
            // Optimistically add to list
            await MainActor.run {
                let listItem = FolderListItem(from: newFolder)
                folders.insert(listItem, at: 0)
                isLoading = false
                print("✅ Created folder: \(newFolder.name)")
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
                print("❌ Error creating folder: \(error)")
            }
            throw error
        }
    }
    
    // MARK: - Refresh
    
    func refresh() async {
        await loadFolders()
    }
}

