// AuthViewModel.swift
import Foundation
import Supabase
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentUserID: UUID?
    @Published var profile: Profile?
    
    // New properties for HealthKit and UI
    @Published var stepCount: Int = 0
    @Published var isSurvivalConfirmationSent: Bool = false
    
    // Onboarding State
    @Published var showOnboarding: Bool = false
    
    private let supabase = SupabaseManager.shared.client
    private let healthKitManager = HealthKitManager.shared
    
    init() {
        Task {
            await checkSession()
            await requestHealthPermission()
        }
    }
    
    func checkSession() async {
        do {
            let session = try await supabase.auth.session
            print("既存のセッションで復帰しました: \(session.user.id)")
            self.currentUserID = session.user.id
            self.isAuthenticated = true
            
            // Fetch existing profile
            await ensureProfileExists(userID: session.user.id)
            await fetchStepCount()
        } catch {
            print("セッションが見つかりません: \(error)")
            await signInAnonymously()
        }
    }
    
    func requestHealthPermission() async {
        do {
            try await healthKitManager.requestAuthorization()
            await fetchStepCount()
        } catch {
            self.errorMessage = "HealthKit permission failed: \(error.localizedDescription)"
        }
    }
    
    func fetchStepCount() async {
        do {
            let steps = try await healthKitManager.queryStepCount()
            self.stepCount = Int(steps)
            
            // Check survival logic
            if self.stepCount > 0 {
                await updateSurvivalStatus()
            }
        } catch {
            print("Failed to fetch step count: \(error.localizedDescription)")
            // Don't show error to user for background fetch unless critical
        }
    }
    
    func updateSurvivalStatus() async {
        guard let userID = currentUserID else { return }
        
        do {
            struct UpdateProfile: Encodable {
                let last_active_at: Date
                let status: String
            }
            
            let updateData = UpdateProfile(last_active_at: Date(), status: "active")
            
            try await supabase
                .from("profiles")
                .update(updateData)
                .eq("id", value: userID)
                .execute()
                
            // Show toast
            self.isSurvivalConfirmationSent = true
            
            // Hide toast after a delay
            try? await Task.sleep(nanoseconds: 3 * 1_000_000_000)
            self.isSurvivalConfirmationSent = false
            
        } catch {
            print("Failed to update survival status: \(error.localizedDescription)")
        }
    }
    
    func signInAnonymously() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // 1. Sign in anonymously
            let session = try await supabase.auth.signInAnonymously()
            let userID = session.user.id
            self.currentUserID = userID
            self.isAuthenticated = true
            
            // 2. Check for existing profile or create one
            await ensureProfileExists(userID: userID)
            
            // 3. Trigger step fetch again after login just in case
            await fetchStepCount()
            
        } catch {
            self.errorMessage = "Login failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Onboarding & Profile Management
    
    private func ensureProfileExists(userID: UUID) async {
        do {
            // Try to fetch existing profile
            let existingProfile: Profile = try await supabase
                .from("profiles")
                .select()
                .eq("id", value: userID)
                .single()
                .execute()
                .value
            
            self.profile = existingProfile
            print("Existing profile found: \(existingProfile.id)")
            
            // Check if onboarding is needed
            checkIfOnboardingNeeded(profile: existingProfile)
            
        } catch {
            // Assume error means not found, create new profile
            print("Profile not found, creating new one...")
            let newProfile = Profile(
                id: userID,
                emergencyEmail: nil,
                lastActiveAt: Date(),
                status: "active"
            )
            
            do {
                let createdProfile: Profile = try await supabase
                    .from("profiles")
                    .insert(newProfile)
                    .select()
                    .single()
                    .execute()
                    .value
                
                self.profile = createdProfile
                print("Created new profile: \(createdProfile.id)")
                
                // New profile needs onboarding
                checkIfOnboardingNeeded(profile: createdProfile)
                
            } catch {
                self.errorMessage = "Failed to create profile: \(error.localizedDescription)"
            }
        }
    }
    
    private func checkIfOnboardingNeeded(profile: Profile) {
        if let email = profile.emergencyEmail, !email.isEmpty {
            self.showOnboarding = false
        } else {
            self.showOnboarding = true
        }
    }
    
    func saveEmergencyEmail(email: String) async {
        guard let userID = currentUserID else { return }
        
        do {
            struct UpdateEmail: Encodable {
                let emergency_email: String
            }
            
            let updateData = UpdateEmail(emergency_email: email)
            
            let updatedProfile: Profile = try await supabase
                .from("profiles")
                .update(updateData)
                .eq("id", value: userID)
                .select()
                .single()
                .execute()
                .value
            
            self.profile = updatedProfile
            self.showOnboarding = false
            
        } catch {
            self.errorMessage = "Failed to save email: \(error.localizedDescription)"
        }
    }
}
