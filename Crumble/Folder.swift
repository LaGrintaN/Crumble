//
//  Folder.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import Foundation

struct Folder: Identifiable, Codable {
    let id: UUID
    let ownerId: UUID
    let name: String
    let createdAt: Date
    var itemCount: Int
    var lastAddedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case ownerId = "owner_id"
        case name
        case createdAt = "created_at"
    }
    
    init(id: UUID = UUID(), ownerId: UUID, name: String, createdAt: Date = Date(), itemCount: Int = 0, lastAddedAt: Date? = nil) {
        self.id = id
        self.ownerId = ownerId
        self.name = name
        self.createdAt = createdAt
        self.itemCount = itemCount
        self.lastAddedAt = lastAddedAt
    }
    
    // Custom decoder to handle Supabase date format
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        ownerId = try container.decode(UUID.self, forKey: .ownerId)
        name = try container.decode(String.self, forKey: .name)
        
        // Supabase returns dates as ISO8601 strings
        let dateString = try container.decode(String.self, forKey: .createdAt)
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        createdAt = formatter.date(from: dateString) ?? Date()
        
        // TODO: Get itemCount from items table join
        itemCount = 0
        // TODO: Get lastAddedAt from items table join
        lastAddedAt = nil
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(ownerId, forKey: .ownerId)
        try container.encode(name, forKey: .name)
        try container.encode(createdAt, forKey: .createdAt)
    }
}

// MARK: - Folder List Item (for display)
struct FolderListItem: Identifiable {
    let id: UUID
    let name: String
    let itemCount: Int
    let lastAddedLabel: String
    
    init(from folder: Folder) {
        self.id = folder.id
        self.name = folder.name
        self.itemCount = folder.itemCount
        
        // Format last added label - for now show "—" since lastAddedAt is not implemented yet
        // TODO: When items table is implemented, use lastAddedAt from most recent item
        if let lastAdded = folder.lastAddedAt {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .abbreviated
            let relativeDate = formatter.localizedString(for: lastAdded, relativeTo: Date())
            
            // Use relative date if recent (within 24 hours), otherwise use day name
            if abs(lastAdded.timeIntervalSinceNow) < 86400 {
                self.lastAddedLabel = relativeDate
            } else {
                let dayFormatter = DateFormatter()
                dayFormatter.dateFormat = "EEEE"
                self.lastAddedLabel = dayFormatter.string(from: lastAdded)
            }
        } else {
            // No items added yet, show "—"
            self.lastAddedLabel = "—"
        }
    }
}

