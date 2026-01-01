//
//  FolderRowView.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import SwiftUI

struct FolderRowView: View {
    let folder: FolderListItem
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: DesignSystem.Spacing.md) {
                // Folder icon
                Image(systemName: "folder.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.crumblePrimary)
                    .frame(width: 24, height: 24)
                
                // Folder info
                VStack(alignment: .leading, spacing: 4) {
                    Text(folder.name)
                        .font(.custom("Rubik", size: 17))
                        .fontWeight(.semibold)
                        .foregroundColor(.crumbleTextPrimary)
                    
                    Text("\(folder.itemCount) Items")
                        .font(.custom("Rubik", size: 14))
                        .foregroundColor(.crumbleTextSecondary)
                }
                
                Spacer()
                
                // Last added label
                Text("Last added: \(folder.lastAddedLabel)")
                    .font(.custom("Rubik", size: 14))
                    .foregroundColor(.crumbleTextSecondary)
            }
            .padding(.horizontal, DesignSystem.Spacing.lg)
            .padding(.vertical, DesignSystem.Spacing.md)
            .background(Color.white)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Folder \(folder.name), \(folder.itemCount) items, last added \(folder.lastAddedLabel)")
    }
}

#Preview {
    VStack {
        FolderRowView(
            folder: FolderListItem(from: Folder(
                id: UUID(),
                ownerId: UUID(),
                name: "My Documents",
                createdAt: Date(),
                itemCount: 5,
                lastAddedAt: Date()
            )),
            onTap: {}
        )
        
        FolderRowView(
            folder: FolderListItem(from: Folder(
                id: UUID(),
                ownerId: UUID(),
                name: "Photos",
                createdAt: Date().addingTimeInterval(-86400),
                itemCount: 12,
                lastAddedAt: Date().addingTimeInterval(-3600)
            )),
            onTap: {}
        )
    }
    .padding()
}

