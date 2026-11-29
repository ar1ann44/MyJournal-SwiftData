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
    var body: some Scene {
        WindowGroup {
            
            NavigationStack{
                EntryListView()
            }

            
        }.modelContainer(for:JournalEntry.self)
    }
}
