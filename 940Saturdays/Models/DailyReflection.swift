import Foundation
import SwiftData

@Model
final class DailyReflection {
    @Attribute(.unique) var id: UUID
    var childId: UUID
    var date: Date
    var presenceRating: Int
    var memory: String?
    @Attribute(.externalStorage) var photoData: Data?
    var conversationPromptUsed: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        childId: UUID,
        date: Date,
        presenceRating: Int,
        memory: String? = nil,
        photoData: Data? = nil,
        conversationPromptUsed: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.childId = childId
        self.date = date
        self.presenceRating = presenceRating
        self.memory = memory
        self.photoData = photoData
        self.conversationPromptUsed = conversationPromptUsed
        self.createdAt = createdAt
    }
}
