import Foundation
import Supabase

enum AuthState {
    case loading
    case authenticated
    case unauthenticated
}

class SupabaseManager: ObservableObject {
    static let shared = SupabaseManager()
    
    private(set) var client: SupabaseClient?
    
    @Published var authState: AuthState = .loading
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private init() {
        setupClient()
    }
    
    private func setupClient() {
        print("🔍 [Auth] Setting up Supabase client...")
        print("   URL: \(SupabaseConfig.supabaseURL)")
        print("   Key length: \(SupabaseConfig.supabaseAnonKey.count)")
        
        guard SupabaseConfig.isValid else {
            print("❌ [Auth] Supabase configuration is invalid!")
            return
        }
        
        guard let url = URL(string: SupabaseConfig.supabaseURL) else {
            print("❌ [Auth] Invalid Supabase URL!")
            return
        }
        
        client = SupabaseClient(
            supabaseURL: url,
            supabaseKey: SupabaseConfig.supabaseAnonKey
        )
        
        print("✅ [Auth] Supabase client initialized successfully!")
        print("   Note: Sessions are automatically persisted to Keychain by Supabase SDK")
    }
    
    private func setupAuthStateListener(client: SupabaseClient) {
        // Listen for auth state changes in the background
        Task {
            for await (event, session) in client.auth.authStateChanges {
                await MainActor.run {
                    switch event {
                    case .initialSession, .signedIn:
                        if let session = session {
                            self.currentUser = session.user
                            self.isAuthenticated = true
                            self.authState = .authenticated
                            print("✅ [Auth] Auth state changed: signed in")
                        }
                    case .signedOut:
                        self.currentUser = nil
                        self.isAuthenticated = false
                        self.authState = .unauthenticated
                        print("ℹ️ [Auth] Auth state changed: signed out")
                    case .tokenRefreshed:
                        print("🔄 [Auth] Token refreshed")
                    case .userUpdated:
                        if let session = session {
                            self.currentUser = session.user
                            print("🔄 [Auth] User updated")
                        }
                    @unknown default:
                        break
                    }
                }
            }
        }
    }
    
    // MARK: - Session Management
    
    @MainActor
    func restoreSession() async {
        print("🔄 [Auth] Starting session restoration...")
        authState = .loading
        
        guard let client = client else {
            print("❌ [Auth] Client not initialized, cannot restore session")
            authState = .unauthenticated
            isAuthenticated = false
            currentUser = nil
            return
        }
        
        do {
            // Supabase SDK automatically persists sessions to Keychain
            // This call retrieves the persisted session if it exists
            let session = try await client.auth.session
            
            print("✅ [Auth] Session restored successfully")
            print("   User ID: \(session.user.id)")
            print("   Email: \(session.user.email ?? "N/A")")
            let expiresAtDate = Date(timeIntervalSince1970: session.expiresAt)
            print("   Session expires at: \(expiresAtDate)")
            
            authState = .authenticated
            isAuthenticated = true
            currentUser = session.user
            
            // Set up auth state change listener
            setupAuthStateListener(client: client)
        } catch {
            print("ℹ️ [Auth] No existing session to restore")
            print("   Error: \(error.localizedDescription)")
            authState = .unauthenticated
            isAuthenticated = false
            currentUser = nil
        }
    }
    
    // MARK: - Authentication Methods
    
    func signUp(email: String, password: String) async throws {
        guard let client = client else { throw AuthError.network }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await client.auth.signUp(
                email: email,
                password: password
            )
            
            await MainActor.run {
                self.currentUser = response.user
                self.isAuthenticated = true
                self.authState = .authenticated
                print("✅ [Auth] User signed up successfully!")
                print("   User ID: \(response.user.id)")
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
            }
            throw error
        }
    }
    
    func signIn(email: String, password: String) async throws {
        guard let client = client else { throw AuthError.network }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await client.auth.signIn(
                email: email,
                password: password
            )
            
            await MainActor.run {
                self.currentUser = response.user
                self.isAuthenticated = true
                self.authState = .authenticated
                print("✅ [Auth] User signed in successfully!")
                print("   User ID: \(response.user.id)")
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
            }
            throw error
        }
    }
    
    func signOut() async {
        #if DEBUG
        print("⚠️ [Auth] signOut() called - disabled in Debug builds to preserve session")
        return
        #endif
        
        guard let client = client else { return }
        
        do {
            try await client.auth.signOut()
            
            await MainActor.run {
                self.currentUser = nil
                self.isAuthenticated = false
                self.authState = .unauthenticated
                print("✅ [Auth] User signed out successfully")
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                print("❌ Sign out error: \(error.localizedDescription)")
            }
        }
    }
    
    func checkCurrentUser() async {
        guard let client = client else { return }
        
        do {
            let session = try await client.auth.session
            await MainActor.run {
                self.currentUser = session.user
                self.isAuthenticated = true
                print("✅ Current user session found")
            }
        } catch {
            await MainActor.run {
                self.currentUser = nil
                self.isAuthenticated = false
                print("ℹ️ No active session")
            }
        }
    }
    
    // MARK: - Social Sign-In Methods
    @MainActor
    func signInWithApple() async throws {
        guard let client = client else { throw AuthError.network }
        try await client.auth.signInWithOAuth(
            provider: .apple,
            redirectTo: URL(string: "com.nicole.Crumble://auth-callback")
        )
    }
    
    @MainActor
    func signInWithGoogle() async throws {
        guard let client = client else { throw AuthError.network }
        try await client.auth.signInWithOAuth(
            provider: .google,
            redirectTo: URL(string: "com.nicole.Crumble://auth-callback"),
            scopes: "email profile"
        )
    }
    
    @MainActor
    func signInWithFacebook() async throws {
        guard let client = client else { throw AuthError.network }
        try await client.auth.signInWithOAuth(
            provider: .facebook,
            redirectTo: URL(string: "com.nicole.Crumble://auth-callback"),
            scopes: "email public_profile"
        )
    }
    
    // MARK: - URL Handling
    func handleURL(_ url: URL) {
        client?.handle(url)
    }
}

// MARK: - Auth Errors
enum AuthError: Error, LocalizedError {
    case network
    case userCancelled
    case invalidEmailFormat
    case wrongEmailOrPassword
    case userNotFound
    case weakPassword
    case emailAlreadyUsed
    case timeout
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .network:
            return "Network error. Please check your connection."
        case .userCancelled:
            return "Sign-in was cancelled."
        case .invalidEmailFormat:
            return "That doesn't look like an email."
        case .wrongEmailOrPassword:
            return "Wrong email or password."
        case .userNotFound:
            return "No account with this email."
        case .weakPassword:
            return "Password is too weak."
        case .emailAlreadyUsed:
            return "This email is already in use."
        case .timeout:
            return "This is taking too long. Try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
    
    var localizedDescription: String {
        return errorDescription ?? "Unknown error occurred"
    }
}
