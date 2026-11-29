//
//  ProfileView.swift
//  MyJournalCh13
//
//  Created by Ariana Osuna  on 26/11/26.
//

import SwiftUI
import SwiftData

struct ProfileView:View {

    // settings saved with @AppStorage (they stay after closing the app)
    @AppStorage("userName") var userName: String = ""
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    @AppStorage("showPreview") var showPreview: Bool = true
    @AppStorage("defaultCategory") var defaultCategory: String = "Personal"

    // all the letters, to show a small summary
    @Query var entries: [JournalEntry]

    // number of favorite letters
    var favoritesCount: Int {
        entries.filter { $0.isFavorite }.count
    }

    var body: some View {
        Form{

            // header with the first letter of the name
            Section{
                HStack(spacing: 16){
                    Text(userName.isEmpty ? "?" : String(userName.prefix(1)).uppercased())
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                        .frame(width: 64, height: 64)
                        .background(Color.orange.gradient)
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 4){
                        Text(userName.isEmpty ? "Your name" : userName)
                            .font(.title3)
                            .bold()
                            .fontDesign(.serif)
                        Label("\(entries.count) letters", systemImage: "envelope.fill")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Label("\(favoritesCount) favorites", systemImage: "heart.fill")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
            }

            Section("Profile"){
                TextField("Your name", text: $userName)
            }

            Section("Preferences"){
                Toggle(isOn: $isDarkMode){
                    Label("Dark mode", systemImage: "moon.fill")
                }

                Toggle(isOn: $showPreview){
                    Label("Show letter preview", systemImage: "text.alignleft")
                }

                // the category that new letters start with
                Picker(selection: $defaultCategory){
                    ForEach(JournalEntry.categories, id: \.self) { c in
                        Text(c).tag(c)
                    }
                }label: {
                    Label("Default category", systemImage: "tag.fill")
                }
            }

            Section("About"){
                Label("Settings saved with @AppStorage", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .tint(.orange)
        // paper color background
        .scrollContentBackground(.hidden)
        .background(Color.orange.opacity(0.1))
        .navigationTitle("Profile")
    }
}

#Preview {
    NavigationStack{
        ProfileView()
    }
    // the preview needs its own container
    .modelContainer(for: JournalEntry.self, inMemory: true)
}
