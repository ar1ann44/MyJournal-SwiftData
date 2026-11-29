//
//  JournalEntry.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 25/11/26.
//

import Foundation
import SwiftData


@Model
class JournalEntry {

    var title: String
    var body: String
    var isFavorite: Bool

    // the date of the entry (before it was called createdAt, originalName keeps the old saved data)
    @Attribute(originalName: "createdAt") var date: Date

    // category (tag) of the entry: Work, Personal or School
    var category: String = "Personal"

    // archived entries go to the Archived screen
    var isArchived: Bool = false

    // the categories that the user can choose
    static let categories: [String] = ["Work", "Personal", "School"]

    init(title: String, body: String, isFavorite: Bool = false, date: Date = .now, category: String = "Personal", isArchived: Bool = false) {
        self.title = title
        self.body = body
        self.isFavorite = isFavorite
        self.date = date
        self.category = category
        self.isArchived = isArchived
    }

    // an icon for every category
    static func icon(for category: String) -> String {
        switch category {
        case "Work": return "briefcase.fill"
        case "School": return "graduationcap.fill"
        default: return "person.fill"
        }
    }

}
