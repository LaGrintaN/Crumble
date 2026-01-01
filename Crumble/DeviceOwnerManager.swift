//
//  DeviceOwnerManager.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import Foundation

/// MVP: Manages the device owner ID stored locally in UserDefaults
/// This allows future migration to multi-user auth without data loss
class DeviceOwnerManager {
    static let shared = DeviceOwnerManager()
    
    private let deviceOwnerIdKey = "deviceOwnerId"
    
    private init() {}
    
    /// Gets or creates a device owner ID stored in UserDefaults
    /// This UUID is used as the owner_id for all folders in MVP mode
    var deviceOwnerId: UUID {
        if let existingId = UserDefaults.standard.string(forKey: deviceOwnerIdKey),
           let uuid = UUID(uuidString: existingId) {
            return uuid
        }
        
        // Generate and store a new UUID for this device
        let newId = UUID()
        UserDefaults.standard.set(newId.uuidString, forKey: deviceOwnerIdKey)
        print("✅ [DeviceOwnerManager] Generated new device owner ID: \(newId)")
        return newId
    }
}

