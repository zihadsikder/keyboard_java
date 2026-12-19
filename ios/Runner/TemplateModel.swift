import Foundation

struct TemplateModel: Codable {
    let id: String
    let userId: String? // Add userId to match Flutter model
    let name: String
    let description: String
    let createdAt: Date? // Make optional to handle parsing failures

    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case name
        case description
        case createdAt = "created_at"
    }

    static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    static let fallbackFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ" // Fallback for variations of ISO 8601
        formatter.timeZone = TimeZone(identifier: "Asia/Dhaka") // +06 timezone
        return formatter
    }()

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decodeIfPresent(String.self, forKey: .userId)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)

        // Decode createdAt with fallback
        if let dateString = try container.decodeIfPresent(String.self, forKey: .createdAt) {
            if let date = Self.isoFormatter.date(from: dateString) {
                createdAt = date
            } else if let date = Self.fallbackFormatter.date(from: dateString) {
                createdAt = date
            } else {
                createdAt = nil // Set to nil if parsing fails
                NSLog("Warning: Failed to parse createdAt: \(dateString)")
            }
        } else {
            createdAt = nil
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userId, forKey: .userId)
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        if let createdAt = createdAt {
            try container.encode(Self.isoFormatter.string(from: createdAt), forKey: .createdAt)
        } else {
            try container.encodeNil(forKey: .createdAt)
        }
    }
}

// struct TemplateModel: Codable {
//     let id: String
//     let name: String
//     let description: String
//     let createdAt: String
// }