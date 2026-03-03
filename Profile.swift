// Profile.swift
import Foundation

struct Profile: Codable, Identifiable {
    let id: UUID
    let emergencyEmail: String?
    let lastActiveAt: Date?
    let status: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case emergencyEmail = "emergency_email"
        case lastActiveAt = "last_active_at"
        case status
    }
}
