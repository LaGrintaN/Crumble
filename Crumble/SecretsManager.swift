//
//  SecretsManager.swift
//  Crumble
//
//  Created by Nicole Rosolin on 24/08/25.
//

import Foundation

#if DEBUG
class SecretsManager {
    static let shared = SecretsManager()
    
    private let secrets: [String: Any]?
    
    private init() {
        // Load Secrets.plist from bundle
        guard let path = Bundle.main.path(forResource: "Secrets", ofType: "plist"),
              let plist = NSDictionary(contentsOfFile: path) as? [String: Any] else {
            print("⚠️ [SecretsManager] Secrets.plist not found. Create it in the project root with devEmail and devPassword keys.")
            self.secrets = nil
            return
        }
        self.secrets = plist
    }
    
    var devEmail: String? {
        return secrets?["devEmail"] as? String
    }
    
    var devPassword: String? {
        return secrets?["devPassword"] as? String
    }
    
    var hasCredentials: Bool {
        return devEmail != nil && devPassword != nil
    }
}
#endif

