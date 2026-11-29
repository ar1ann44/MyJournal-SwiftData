//
//  AddEntryView.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 25/11/26.
//

import SwiftUI
import SwiftData

// this view is used to add a new entry and also to edit one
struct AddEntryView:View {
    
    @Environment(\.modelContext) var context
    @Environment(\.dismiss) var dismiss
    
    
    @State var title: String = ""
    @State var entryBody: String = ""
    @State var isFavorite:Bool = false
    @State var category:String = "Personal"

    // setting from the profile: category for new letters
    @AppStorage("defaultCategory") var defaultCategory: String = "Personal"
    
    let entry:JournalEntry?
    
    private func save(){
        
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let b = entryBody.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !t.isEmpty else { return }
        
        if let entry {
            entry.title = t
            entry.body = b
            entry.isFavorite = isFavorite
            entry.category = category
        } else {

            context.insert(JournalEntry(title: t, body: b, isFavorite: isFavorite, category: category)
            )
        }
        
        // save the changes right now so they are not lost if the app closes
        try? context.save()
        
        // close the screen after saving
        dismiss()
    }
    
    var body: some View {
        Form{
            
            Section ("Title"){
                TextField("Letter title...", text: $title)
                    .fontDesign(.serif)
            }
            
            Section("Dear future me..."){
                TextEditor(text: $entryBody)
                    .fontDesign(.serif)
                    .frame(height: 200)
            }
            
            // choose the category (tag) of the letter
            Section("Category"){
                Picker("Category", selection: $category) {
                    ForEach(JournalEntry.categories, id: \.self) { c in
                        Text(c).tag(c)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Preferences"){
                Toggle(isOn: $isFavorite){
                    Label{
                        Text("Mark as Favorite")
                    } icon: {
                        Image(systemName: "heart.fill").foregroundStyle(.pink)
                    }
                }
                .tint(.pink)
            }
        }
        // paper color background
        .scrollContentBackground(.hidden)
        .background(Color.orange.opacity(0.1))
        .onAppear{
            // new letter: start with the default category from the profile
            guard let entry else {
                category = defaultCategory
                return
            }
            
            title = entry.title
            entryBody = entry.body
            isFavorite = entry.isFavorite
            category = entry.category
            
        }
        
        .navigationTitle(entry == nil ? "New letter" : "Edit letter")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button{
                    dismiss()
                }label: {
                    Image(systemName: "xmark")
                }
            }
                
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save"){
                    save()
                }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            
        }
    }
}

#Preview {
    // first we create the container 
    let container = try! ModelContainer(for: JournalEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    
    // then we create the letter and put it inside the container
    let entry = JournalEntry(title: "Hello", body: "This is my body!!")
    container.mainContext.insert(entry)
    
    return NavigationStack{
        AddEntryView(entry: entry)
    }
    .modelContainer(container)
}
