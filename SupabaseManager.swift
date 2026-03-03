// SupabaseManager.swift
import Foundation
import Supabase

final class SupabaseManager {
    static let shared = SupabaseManager()
    
    // Replace these with your actual Supabase details
    let client = SupabaseClient(
        supabaseURL: URL(string: "https://lzhhjttjpjcvbvwyxtys.supabase.co")!,
        supabaseKey: "sb_publishable_3qrdN-of2zIe9trJor2xJQ_OmCExDxX"
    )
    
    private init() {}
}
