//
//  FolderService.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import Foundation
import Supabase

class FolderService {
    static let shared = FolderService()
    
    private init() {}
    
    // Get Supabase client from SupabaseManager
    private func getClient() throws -> SupabaseClient {
        guard let client = SupabaseManager.shared.client else {
            throw FolderError.clientNotInitialized
        }
        return client
    }
    
    // MARK: - Fetch Folders
    
    func fetchFolders(for ownerId: UUID) async throws -> [Folder] {
        // MVP: No auth check - use anon key and filter by owner_id
        let client = try getClient()
        
        do {
            let response: [Folder] = try await client
                .from("folders")
                .select()
                .eq("owner_id", value: ownerId)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            print("✅ [FolderService] Fetched \(response.count) folders for owner \(ownerId)")
            return response
        } catch {
            let errorMessage = error.localizedDescription
            print("❌ [FolderService] Error fetching folders: \(errorMessage)")
            throw FolderError.fetchFailed(errorMessage)
        }
    }
    
    // MARK: - Create Folder
    
    func createFolder(name: String, ownerId: UUID) async throws -> Folder {
        // MVP: No auth check - use anon key and insert with owner_id
        let client = try getClient()
        
        let newFolder = FolderDTO(
            id: UUID(),
            ownerId: ownerId,
            name: name,
            createdAt: Date()
        )
        
        do {
            let response: Folder = try await client
                .from("folders")
                .insert(newFolder)
                .select()
                .single()
                .execute()
                .value
            
            print("✅ [FolderService] Created folder: \(response.name) for owner \(ownerId)")
            return response
        } catch {
            let errorMessage = error.localizedDescription
            print("❌ [FolderService] Error creating folder: \(errorMessage)")
            throw FolderError.createFailed(errorMessage)
        }
    }
    
    // MARK: - Delete Folder
    
    func deleteFolder(id: UUID) async throws {
        let client = try getClient()
        
        do {
            try await client
                .from("folders")
                .delete()
                .eq("id", value: id)
                .execute()
            
            print("✅ Deleted folder: \(id)")
        } catch {
            print("❌ Error deleting folder: \(error)")
            throw FolderError.deleteFailed(error.localizedDescription)
        }
    }
}

// MARK: - Folder DTO for Insert
struct FolderDTO: Codable {
    let id: UUID
    let ownerId: UUID
    let name: String
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case ownerId = "owner_id"
        case name
        case createdAt = "created_at"
    }
}

// MARK: - Folder Errors
enum FolderError: Error, LocalizedError {
    case clientNotInitialized
    case fetchFailed(String)
    case createFailed(String)
    case deleteFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .clientNotInitialized:
            return "Supabase client not initialized"
        case .fetchFailed(let message):
            return "Failed to fetch folders: \(message)"
        case .createFailed(let message):
            return "Failed to create folder: \(message)"
        case .deleteFailed(let message):
            return "Failed to delete folder: \(message)"
        }
    }
}

