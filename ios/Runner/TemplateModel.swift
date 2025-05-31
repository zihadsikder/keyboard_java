// import Foundation
//
// struct TemplateModel: Codable {
//     let id: String
//     let name: String
//     let description: String
//     let createdAt: Date // Change to Date
//
//     // Define coding keys to map JSON keys to struct properties
//     enum CodingKeys: String, CodingKey {
//         case id
//         case name
//         case description
//         case createdAt = "created_at" // Match JSON key from AppDelegate
//     }
//
//     // Custom date formatter for encoding/decoding
//     static let dateFormatter: ISO8601DateFormatter = {
//         let formatter = ISO8601DateFormatter()
//         formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
//         return formatter
//     }()
//
//     // Custom decoding
//     init(from decoder: Decoder) throws {
//         let container = try decoder.container(keyedBy: CodingKeys.self)
//         id = try container.decode(String.self, forKey: .id)
//         name = try container.decode(String.self, forKey: .name)
//         description = try container.decode(String.self, forKey: .description)
//
//         // Decode createdAt from string to Date
//         let dateString = try container.decode(String.self, forKey: .createdAt)
//         guard let date = TemplateModel.dateFormatter.date(from: dateString) else {
//             throw DecodingError.dataCorruptedError(forKey: .createdAt, in: container, debugDescription: "Date string does not match expected format")
//         }
//         createdAt = date
//     }
//
//     // Custom encoding
//     func encode(to encoder: Encoder) throws {
//         var container = encoder.container(keyedBy: CodingKeys.self)
//         try container.encode(id, forKey: .id)
//         try container.encode(name, forKey: .name)
//         try container.encode(description, forKey: .description)
//         try container.encode(TemplateModel.dateFormatter.string(from: createdAt), forKey: .createdAt)
//     }
// }
// TemplateModel.swift
import Foundation

struct TemplateModel: Codable {
    let id: String
    let name: String
    let description: String
    let createdAt: String
}