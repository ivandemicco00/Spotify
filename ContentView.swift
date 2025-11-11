//
//  ContentView.swift
//  SpotifyTest with code
//
//  Created by Ivan De Micco on 11/11/25.
//

import SwiftUI


struct Playlist: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
}


struct ContentView: View {
    
    @State private var recommendedSongs: [Song] = []
    @State private var dailyMixSongs: [Song] = []
    
    init() {
        _recommendedSongs = State(initialValue: MusicRecommender.shared.getRecommendedSongs())
        _dailyMixSongs = State(initialValue: MusicRecommender.shared.getDailyMix().songs)

        
        let recommendedPlaylists = [
            Playlist(title: "Daily Mix 1", subtitle: "Pop Hits", imageName: "music.note.list"),
            Playlist(title: "Daily Mix 2", subtitle: "Chill Vibes", imageName: "music.mic"),
            Playlist(title: "Daily Mix 3", subtitle: "Workout Energy", imageName: "flame.fill"),
            Playlist(title: "Discover Weekly", subtitle: "New Songs", imageName: "star.fill")
        ]
        
        let otherPlaylists = [
            Playlist(title: "Rap Caviar", subtitle: "Top Rap Songs", imageName: "music.note"),
            Playlist(title: "Peaceful Piano", subtitle: "Relaxing Piano", imageName: "music.quarternote.3"),
            Playlist(title: "Rock Classics", subtitle: "Best of Rock", imageName: "guitars")
        ]
    }
    var body: some View {
        
        TabView {
            NavigationView {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Made For Ivan")
                            .font(.largeTitle)
                            .bold()
                            .padding(.horizontal)
                            .padding(.top)
                        
                      
                        }
                        
                        Text("Your Daily Mix")
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(recommendedSongs) { song in
                                    VStack(alignment: .leading) {
                                        Image(systemName: "music.note")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 120, height: 120)
                                            .background(Color.gray)
                                            .cornerRadius(10)
                                        Text(song.title)
                                            .foregroundColor(.white)
                                            .bold()
                                            .lineLimit(1)
                                        Text(song.artist)
                                            .foregroundColor(.gray)
                                            .font(.subheadline)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 130)
                                }
                            }
                            .padding(.horizontal)
                        }
                        // Scroll orizzontale consigliati
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(recommendedPlaylists())
                                { playlist in
                                    VStack(alignment: .leading) {
                                        Image(systemName: playlist.imageName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 150, height: 150)
                                            .background(Color.gray)
                                            .cornerRadius(10)
                                        Text(playlist.title)
                                            .foregroundColor(.white)
                                            .bold()
                                            .lineLimit(1)
                                        Text(playlist.subtitle)
                                            .foregroundColor(.gray)
                                            .font(.subheadline)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 150)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Altre playlist verticali
                        VStack(alignment: .leading, spacing: 15) {
                            ForEach(otherPlaylists) { playlist in
                                HStack {
                                    Image(systemName: playlist.imageName)
                                        .resizable()
                                        .frame(width: 60, height: 60)
                                        .background(Color.gray)
                                        .cornerRadius(6)
                                    VStack(alignment: .leading) {
                                        Text(playlist.title)
                                            .foregroundColor(.white)
                                            .bold()
                                        Text(playlist.subtitle)
                                            .foregroundColor(.gray)
                                            .font(.subheadline)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        Spacer(minLength: 80) // spazio per mini player
                    }
                }
                .background(Color.black)
                .navigationBarHidden(true)
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }
            
            Text("Search")
                .foregroundColor(.white)
                .background(Color.black)
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Search")
                }
            
            Text("Your Library")
                .foregroundColor(.white)
                .background(Color.black)
                .tabItem {
                    Image(systemName: "books.vertical.fill")
                    Text("Library")
                }
            
                    Text("Your Library")
                        .foregroundColor(.white)
                        .background(Color.black)
                        .tabItem {
                            Image(systemName: "plus")
                            Text("Create")
                }
        }
        .accentColor(.green)
        .background(Color.black)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .preferredColorScheme(.dark)
    }
}
