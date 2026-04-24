import Foundation
import SwiftData

@Model
final class Child {
    @Attribute(.unique) var id: UUID
    var name: String
    var birthday: Date
    var createdAt: Date

    init(id: UUID = UUID(), name: String, birthday: Date, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.birthday = birthday
        self.createdAt = createdAt
    }
}
