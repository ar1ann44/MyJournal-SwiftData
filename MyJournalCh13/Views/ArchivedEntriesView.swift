//
//  ArchivedEntriesView.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 26/11/26.
//

import SwiftUI
import SwiftData

struct ArchivedEntriesView:View {
    @Environment(\.modelContext) var context

    // only the archived letters, newest first
    @Query(filter: #Predicate<JournalEntry> { $0.isArchived == true }, sort: \JournalEntry.date, order: .reverse) var archivedEntries:[JournalEntry]

    var body: some View {
        List{
            if archivedEntries.isEmpty {
                ContentUnavailableView(
                    "No archived letters",
                    systemImage: "archivebox",
                    description: Text("Swipe left on a letter and tap Archive.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(archivedEntries) { entry in
                    NavigationLink{
                        EntryDetailView(entry: entry)
                    }label: {
                        EntryRowView(entry: entry)
                    }
                    // swipe left: delete or send back to the list
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive){
                            context.delete(entry)
                            try? context.save()
                        }label: {
                            Label("Delete", systemImage: "trash")
                        }

                        Button{
                            entry.isArchived = false
                            try? context.save()
                        }label: {
                            Label("Unarchive", systemImage: "tray.and.arrow.up")
                        }
                        .tint(.green)
                    }
                }
            }
        }
        // paper color background
        .scrollContentBackground(.hidden)
        .background(Color.orange.opacity(0.1))
        .navigationTitle("Archived letters")
    }
}

#Preview {
    NavigationStack{
        ArchivedEntriesView()
    }
    // the preview needs its own container to save
    .modelContainer(for: JournalEntry.self, inMemory: true)
}
