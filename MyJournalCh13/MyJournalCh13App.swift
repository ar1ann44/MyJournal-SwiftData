//
//  MyJournalCh13App.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 25/11/26.
//

import SwiftUI
import SwiftData

@main
struct MyJournalCh13App: App {

    // dark mode from the profile settings
    @AppStorage("isDarkMode") var isDarkMode: Bool = false

    var body: some Scene {
        WindowGroup {

            // tabs: one for every category and one for the profile
            TabView{
                Tab("All", systemImage: "tray.full") {
                    NavigationStack{
                        EntryListView(selectedCategory: "All")
                    }
                }

                Tab("Work", systemImage: JournalEntry.icon(for: "Work")) {
                    NavigationStack{
                        EntryListView(selectedCategory: "Work")
                    }
                }

                Tab("Personal", systemImage: JournalEntry.icon(for: "Personal")) {
                    NavigationStack{
                        EntryListView(selectedCategory: "Personal")
                    }
                }

                Tab("School", systemImage: JournalEntry.icon(for: "School")) {
                    NavigationStack{
                        EntryListView(selectedCategory: "School")
                    }
                }

                Tab("Profile", systemImage: "person.crop.circle") {
                    NavigationStack{
                        ProfileView()
                    }
                }
            }
            .tint(.orange)
            .preferredColorScheme(isDarkMode ? .dark : .light)


        }.modelContainer(for:JournalEntry.self)
    }
}
