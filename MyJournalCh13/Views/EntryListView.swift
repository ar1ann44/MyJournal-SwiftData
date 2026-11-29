//
//  EntryListView.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 25/11/26.
//

import SwiftUI
import SwiftData

struct EntryListView:View {
    @Environment(\.modelContext) var context
    // newest first
    @Query(sort:\JournalEntry.date,order: .reverse) var entries:[JournalEntry]

    // the category of this tab (All, Work, Personal or School)
    var selectedCategory: String = "All"

    // search, favorites and sort options
    @State var searchText: String = ""
    @State var showFavoritesOnly: Bool = false
    @State var sortNewestFirst: Bool = true

    // remember if we already added the example letters
    @AppStorage("didAddSampleLetters") var didAddSampleLetters: Bool = false

    // the list that we show after archive, favorites, category, search and sort
    var filteredEntries: [JournalEntry] {
        // archived letters are only in the Archived screen
        var result = entries.filter { !$0.isArchived }

        if showFavoritesOnly {
            result = result.filter { $0.isFavorite }
        }

        // category filter (All shows everything)
        if selectedCategory != "All" {
            result = result.filter { $0.category == selectedCategory }
        }

        // search in the title and in the letter
        let s = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(s) ||
                $0.body.localizedCaseInsensitiveContains(s)
            }
        }

        // newest or oldest first
        result.sort { a, b in
            sortNewestFirst ? (a.date > b.date) : (a.date < b.date)
        }

        return result
    }

    //MARK: - Example letters - only the first time the app opens
    func addSampleLetters(){
        guard !didAddSampleLetters else { return }

        // one day in seconds, so every letter has a different date
        let day: Double = 60 * 60 * 24

        context.insert(JournalEntry(title: "Hello future me", body: "Hi! Today I finished all my assignments for 106. It was a hard week, but I did it. I hope you remember that you can do difficult things.", isFavorite: true, date: .now, category: "School"))
        context.insert(JournalEntry(title: "About this semester", body: "This semester I learned SwiftUI, unit tests, UI tests and SwiftData. Some days I felt lost, but now I understand a lot more. Keep practicing!", date: .now.addingTimeInterval(-day), category: "School"))
        context.insert(JournalEntry(title: "My goals for next year", body: "1. Publish my first app on the App Store.\n2. Learn more about design.\n3. Drink more water and sleep more hours.\nDid you do them?", isFavorite: true, date: .now.addingTimeInterval(-day * 2), category: "Work"))
        context.insert(JournalEntry(title: "A good day", body: "Today was a nice day. I went for coffee with my friends and we talked about our plans after graduation. I hope we are still friends.", date: .now.addingTimeInterval(-day * 3), category: "Personal"))
        context.insert(JournalEntry(title: "When you feel stressed", body: "Remember to take a break, breathe and go step by step. Everything is easier when you do one small thing at a time.", date: .now.addingTimeInterval(-day * 4), category: "Personal"))
        context.insert(JournalEntry(title: "Thank you", body: "Thank you for not giving up, even when it was difficult. I am proud of you.", isFavorite: true, date: .now.addingTimeInterval(-day * 5), category: "Personal"))

        try? context.save()
        didAddSampleLetters = true
    }

    func deleteRow(at offsets:IndexSet){
        // we use filteredEntries because that is the list on the screen
        for i in offsets{
            context.delete(filteredEntries[i])
        }

    }

    var body: some View {
        List{
            // segmented control to sort the letters
            Section{
                Picker("Sort", selection: $sortNewestFirst) {
                    Text("Newest").tag(true)
                    Text("Oldest").tag(false)
                }
                .pickerStyle(.segmented)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())

            if filteredEntries.isEmpty{
                ContentUnavailableView(
                    "No letters yet",
                    systemImage: "envelope.open",
                    description: Text("Tap + to write a letter to your future self.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(filteredEntries) { entry in
                    // tap a letter to read it
                    NavigationLink{
                        EntryDetailView(entry: entry)
                    }label: {
                        EntryRowView(entry: entry)
                    }
                    // swipe right: favorite / unfavorite
                    .swipeActions(edge: .leading) {
                        Button{
                            entry.isFavorite.toggle()
                            try? context.save()
                        }label: {
                            Label(entry.isFavorite ? "Unfavorite" : "Favorite", systemImage: entry.isFavorite ? "heart.slash" : "heart")
                        }
                        .tint(.pink)
                    }
                    // swipe left: delete and archive
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive){
                            context.delete(entry)
                            try? context.save()
                        }label: {
                            Label("Delete", systemImage: "trash")
                        }

                        Button{
                            entry.isArchived = true
                            try? context.save()
                        }label: {
                            Label("Archive", systemImage: "archivebox")
                        }
                        .tint(.indigo)
                    }
                }.onDelete(perform: deleteRow)
            }
        }
        // paper color background
        .scrollContentBackground(.hidden)
        .background(Color.orange.opacity(0.1))
        .navigationTitle(selectedCategory == "All" ? "My Letters" : selectedCategory)
        .onAppear{
            addSampleLetters()
        }
        // the search bar is always visible under the title
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search letters")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }

            // go to the archived letters
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink{
                    ArchivedEntriesView()
                }label: {
                    Image(systemName: "archivebox")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink{
                    AddEntryView(entry:nil)
                }label: {
                    Image(systemName: "plus")
                }
            }

            // menu to show only the favorites (the categories are in the tabs)
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Toggle("Favorites only", isOn: $showFavoritesOnly)
                } label: {
                    Image(systemName: showFavoritesOnly ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                }
            }

        }
    }
}

struct EntryRowView:View {
    let entry:JournalEntry

    // setting from the profile: show a little part of the letter
    @AppStorage("showPreview") var showPreview: Bool = true
    var body: some View {

        HStack(spacing: 12){
            // envelope icon for every letter
            Image(systemName: "envelope.fill")
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 4){
                HStack{
                    Text(entry.title)
                        .font(.headline)
                        .fontDesign(.serif)
                        .lineLimit(1)
                    Spacer()
                    if entry.isFavorite {
                        Image(systemName: "heart.fill").foregroundStyle(.pink)
                    }

                }
                // a little part of the letter
                if showPreview {
                    Text(entry.body)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack{
                    Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    // the category of the letter
                    CategoryTag(category: entry.category)
                }

            }
        }.padding(.vertical, 4)

    }
}

// small colored tag with the category
struct CategoryTag:View {
    let category:String

    // a color for every category
    var color:Color {
        switch category {
        case "Work": return .blue
        case "School": return .purple
        default: return .green
        }
    }

    var body: some View {
        Label(category, systemImage: JournalEntry.icon(for: category))
            .font(.caption)
            .bold()
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

#Preview {

//    EntryRowView(entry: JournalEntry(title: "Hello", body: "My body!!")) .padding(.vertical)
//    EntryRowView(entry: JournalEntry(title: "Hello", body: "My body!!", isFavorite: true))
    NavigationStack{
        EntryListView()
    }
    // the preview needs its own container to save
    .modelContainer(for: JournalEntry.self, inMemory: true)

}
