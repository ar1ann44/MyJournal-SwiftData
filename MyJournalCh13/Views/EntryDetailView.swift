//
//  EntryDetailView.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 26/11/26.
//

import SwiftUI
import SwiftData

struct EntryDetailView:View {

    @Environment(\.modelContext) var context
    @Environment(\.dismiss) var dismiss

    let entry:JournalEntry
    @State var showingEdit:Bool = false

    var body: some View {
        ScrollView{
            VStack(alignment: .leading, spacing: 16){

                HStack(alignment: .top){
                    VStack(alignment: .leading, spacing: 6){
                        Text(entry.title)
                            .font(.title2)
                            .fontDesign(.serif)
                            .bold()

                        // the day the letter was written
                        Text("Written on \(entry.date.formatted(date: .long, time: .shortened))")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        // the category of the letter
                        CategoryTag(category: entry.category)
                    }

                    Spacer()

                    // tap the heart to add or remove from favorites
                    Button{
                        entry.isFavorite.toggle()
                    }label: {
                        Image(systemName: entry.isFavorite ? "heart.fill" : "heart")
                            .font(.title3)
                            .foregroundStyle(.pink)
                    }
                }

                Divider()

                // the letter
                Text(entry.body)
                    .fontDesign(.serif)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
            // paper with a little shadow (white in light mode, dark gray in dark mode)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(radius: 5)
            .padding()
        }
        .background(Color.orange.opacity(0.1))
        .navigationTitle("Letter")
        .navigationBarTitleDisplayMode(.inline)
        // hide the tabs here so the Archive and Delete buttons can be seen
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit"){ showingEdit = true }
            }
            // archive or unarchive the letter
            ToolbarItem(placement: .bottomBar) {
                Button{
                    entry.isArchived.toggle()
                    try? context.save()
                    dismiss()
                }label: {
                    Label(entry.isArchived ? "Unarchive" : "Archive", systemImage: entry.isArchived ? "tray.and.arrow.up" : "archivebox")
                }
            }
            ToolbarItem(placement: .bottomBar) {
                Button(role: .destructive){
                    context.delete(entry)
                    dismiss()
                }label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
        // open the form to edit this letter
        .sheet(isPresented: $showingEdit) {
            NavigationStack{
                AddEntryView(entry: entry)
            }
        }
    }
}

#Preview {
    // first we create the container
    let container = try! ModelContainer(for: JournalEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    
    // then we create the letter and put it inside the container
    let entry = JournalEntry(title: "Hello future me", body: "I hope you finished all your assignments!!")
    container.mainContext.insert(entry)
    
    return NavigationStack{
        EntryDetailView(entry: entry)
    }
    .modelContainer(container)
}
