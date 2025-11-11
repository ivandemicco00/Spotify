//
//  Logica.swift
//  SpotifyTest with code
//
//  Created by Ivan De Micco on 11/11/25.
//
import Foundation

// -----------------------------
// Model: Song
// -----------------------------
struct Song: Identifiable, Equatable {
    let id: UUID
    let title: String
    let artist: String
    let genre: String
    var likes: Int            // numero di "like" dell'utente (o popolarità simulata)
    var totalPlayDuration: Double // totale minuti ascoltati dall'utente (o simulazione)
    
    init(title: String, artist: String, genre: String, likes: Int = 0, totalPlayDuration: Double = 0) {
        self.id = UUID()
        self.title = title
        self.artist = artist
        self.genre = genre
        self.likes = likes
        self.totalPlayDuration = totalPlayDuration
    }
}

// -----------------------------
// Model: PlaylistModel (per la logica, non la tua View Playlist)
// -----------------------------
struct PlaylistModel: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
    var songs: [Song]
}

// -----------------------------
// MusicRecommender (singleton)
// -----------------------------
final class MusicRecommender {
    static let shared = MusicRecommender()
    
    // --- Database simulato di canzoni ---
    private(set) var allSongs: [Song] = [
        Song(title: "Summer Lights",  artist: "Neon Dream", genre: "Pop",   likes: 40, totalPlayDuration: 120),
        Song(title: "Ocean Air",      artist: "Blue Waves", genre: "Chill", likes: 25, totalPlayDuration: 80),
        Song(title: "Midnight Flow",  artist: "DJ Pulse",   genre: "Rap",   likes: 15, totalPlayDuration: 60),
        Song(title: "Energize",       artist: "The Sparks", genre: "Workout", likes: 30, totalPlayDuration: 100),
        Song(title: "Dreamscape",     artist: "Echo Minds", genre: "Chill", likes: 60, totalPlayDuration: 200),
        Song(title: "Thunder Road",   artist: "Rocklane",   genre: "Rock",  likes: 50, totalPlayDuration: 180),
        Song(title: "Night Drive",    artist: "Synth City", genre: "Pop",   likes: 20, totalPlayDuration: 90),
        Song(title: "Calm Waters",    artist: "Quiet Isle", genre: "Chill", likes: 10, totalPlayDuration: 40)
    ]
    
    // --- Playlists predefinite (catalogo) ---
    private(set) var catalogPlaylists: [PlaylistModel] = []
    
    // --- Daily Mix personale (viene popolato automaticamente) ---
    private(set) var dailyMix: PlaylistModel
    
    private init() {
        // Crea alcune playlist catalogo (in base a generi)
        catalogPlaylists = [
            PlaylistModel(title: "Pop Favorites", subtitle: "Top Pop Hits", imageName: "music.note.list", songs: allSongs.filter { $0.genre == "Pop" }),
            PlaylistModel(title: "Chill Vibes", subtitle: "Relax & Chill", imageName: "music.quarternote.3", songs: allSongs.filter { $0.genre == "Chill" }),
            PlaylistModel(title: "Rock Classics", subtitle: "Best of Rock", imageName: "guitars", songs: allSongs.filter { $0.genre == "Rock" }),
            PlaylistModel(title: "Rap Caviar", subtitle: "Fresh Hip-Hop", imageName: "music.mic", songs: allSongs.filter { $0.genre == "Rap" })
        ]
        
        // Daily mix iniziale: i top 5 canzoni calcolate
        let initialDailySongs = Self.computeTopSongs(from: allSongs, count: 5)
        dailyMix = PlaylistModel(title: "Your Daily Mix", subtitle: "Personalized for you", imageName: "star.fill", songs: initialDailySongs)
    }
    
    // -----------------------------
    // Scoring e raccomandazioni
    // -----------------------------
    /// Calcola uno score semplice per ogni canzone: 70% likes + 30% durata totale
    private static func score(for song: Song) -> Double {
        return Double(song.likes) * 0.7 + song.totalPlayDuration * 0.3
    }
    
    /// Restituisce le N canzoni migliori in base allo score
    private static func computeTopSongs(from songs: [Song], count: Int) -> [Song] {
        return songs
            .map { ($0, score(for: $0)) }
            .sorted { $0.1 > $1.1 }
            .prefix(count)
            .map { $0.0 }
    }
    
    /// Public: ottieni canzoni raccomandate (top N)
    func getRecommendedSongs(count: Int = 5) -> [Song] {
        return Self.computeTopSongs(from: allSongs, count: count)
    }
    
    /// Public: ottieni playlist raccomandate (es. genera playlist in base ai generi più ascoltati)
    func getRecommendedPlaylists(count: Int = 4) -> [PlaylistModel] {
        // Calcola l'importanza dei generi in base alle canzoni ascoltate (somma di duration e likes)
        var genreScores: [String: Double] = [:]
        for s in allSongs {
            let sScore = Self.score(for: s)
            genreScores[s.genre, default: 0.0] += sScore
        }
        // Ordina i generi
        let topGenres = genreScores.sorted { $0.value > $1.value }.map { $0.key }.prefix(count)
        
        // Per ogni genere top, crea una playlist con le top canzoni di quel genere
        var result: [PlaylistModel] = []
        for genre in topGenres {
            let songsOfGenre = allSongs.filter { $0.genre == genre }
            let topSongs = Self.computeTopSongs(from: songsOfGenre, count: 5)
            let playlist = PlaylistModel(title: "\(genre) Mix", subtitle: "\(genre) favorites", imageName: "music.note", songs: topSongs)
            result.append(playlist)
        }
        
        // Se non ci sono abbastanza generi, riempi con le playlist di catalogo esistenti
        if result.count < count {
            for cat in catalogPlaylists where result.count < count {
                result.append(cat)
            }
        }
        return result
    }
    
    // -----------------------------
    // Funzioni per aggiornare l'utente (simulazione)
    // -----------------------------
    /// L'utente mette like a una canzone -> increments likes e aggiorna daily mix
    func likeSong(id: UUID) {
        guard let idx = allSongs.firstIndex(where: { $0.id == id }) else { return }
        allSongs[idx].likes += 1
        refreshDailyMix()
    }
    
    /// Simula che l'utente ha ascoltato una canzone per 'minutes' minuti
    func playSong(id: UUID, minutes: Double) {
        guard let idx = allSongs.firstIndex(where: { $0.id == id }) else { return }
        allSongs[idx].totalPlayDuration += minutes
        refreshDailyMix()
    }
    
    /// Aggiungi una canzone manualmente al Daily Mix
    func addToDailyMix(song: Song) {
        // evita duplicati
        if !dailyMix.songs.contains(where: { $0.id == song.id }) {
            dailyMix.songs.insert(song, at: 0)
            // tieni il Daily Mix entro un massimo (es. 20)
            if dailyMix.songs.count > 20 {
                dailyMix.songs.removeLast()
            }
        }
    }
    
    /// Rimuovi canzone dal Daily Mix
    func removeFromDailyMix(songID: UUID) {
        if let idx = dailyMix.songs.firstIndex(where: { $0.id == songID }) {
            dailyMix.songs.remove(at: idx)
        }
    }
    
    /// Ottieni il daily mix corrente
    func getDailyMix() -> PlaylistModel {
        return dailyMix
    }
    
    // -----------------------------
    // Aggiorna il daily mix automaticamente (semplice logica)
    // -----------------------------
    private func refreshDailyMix() {
        // Ricrea il daily mix prendendo:
        // - top 3 globali
        // - top 2 del genere più ascoltato
        // - mantiene eventuali aggiunte manuali (senza duplicati)
        
        // top 3 globali
        let topGlobal = Self.computeTopSongs(from: allSongs, count: 3)
        
        // trova genere più importante
        var genreScores: [String: Double] = [:]
        for s in allSongs {
            let sScore = Self.score(for: s)
            genreScores[s.genre, default: 0.0] += sScore
        }
        let topGenre = genreScores.sorted { $0.value > $1.value }.first?.key
        
        var topOfGenre: [Song] = []
        if let genre = topGenre {
            topOfGenre = Self.computeTopSongs(from: allSongs.filter { $0.genre == genre }, count: 2)
        }
        
        // costruisci nuovo array senza duplicati
        var combined: [Song] = []
        func appendUnique(_ list: [Song]) {
            for s in list where !combined.contains(where: { $0.id == s.id }) {
                combined.append(s)
            }
        }
        appendUnique(topGlobal)
        appendUnique(topOfGenre)
        // aggiungi le canzoni che l'utente ha inserito manualmente all'inizio (preservandole)
        for s in dailyMix.songs {
            if !combined.contains(where: { $0.id == s.id }) {
                combined.append(s)
            }
        }
        
        // mantieni un massimo (es. 10)
        if combined.count > 10 {
            combined = Array(combined.prefix(10))
        }
        
        dailyMix = PlaylistModel(title: "Your Daily Mix", subtitle: "Personalized for you", imageName: "star.fill", songs: combined)
    }
}
