//
//  SongDetailView.swift
//  MusicSearch_L20231009_Maureen
//
//  Created by 12 on 2024/6/17.
//

import SwiftUI

struct SongDetailView: View {
    @ObservedObject var song: SongViewModel
    @State private var artistInfo: String = ""
    @State private var lyrics: String = ""
    
    @EnvironmentObject var likedSongs: LikedSongsViewModel
    @State private var isLiked: Bool = false

    var body: some View {
        VStack {
            ArtworkView(image: song.artwork)
                .padding()
            Text(song.trackName)
                .font(.title)
                .padding(.bottom, 5)
            Text(song.artistName)
                .font(.headline)
                .padding(.bottom, 20)
            
            if !artistInfo.isEmpty {
                Text("Artist Info")
                    .font(.headline)
                    .padding(.bottom, 5)
                Text(artistInfo)
                    .padding(.bottom, 20)
            }
            
            if !lyrics.isEmpty {
                Text("Lyrics")
                    .font(.headline)
                    .padding(.bottom, 5)
                ScrollView {
                    Text(lyrics)
                }
                .padding(.bottom, 20)
            }
            
            Spacer()
        }
        .padding()
        .navigationBarItems(trailing:
            Button(action: {
                isLiked.toggle()
                if isLiked {
                    likedSongs.add(song)
                    print("Added song to liked songs: \(song.trackName)")
                } else {
                    likedSongs.remove(song)
                    print("Removed song from liked songs: \(song.trackName)")
                }
            }) {
                Image(systemName: isLiked ? "heart.fill" : "heart")
                    .foregroundColor(isLiked ? .red : .gray)
//                    .font(.title)
                    .font(.system(size: 24))
                    .padding()
            }
        )
        .onAppear {
            isLiked = likedSongs.likedSongs.contains(where: { $0.id == song.id })
            fetchArtistInfo()
            fetchLyrics()
        }
    }

    private func fetchArtistInfo() {
        guard let artistNameEncoded = song.artistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        let urlString = "http://ws.audioscrobbler.com/2.0/?method=artist.getinfo&artist=\(artistNameEncoded)&api_key=YOUR_LAST_FM_API_KEY&format=json"
        
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching artist info: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let artist = json["artist"] as? [String: Any],
                   let bio = artist["bio"] as? [String: Any],
                   let summary = bio["summary"] as? String {
                    DispatchQueue.main.async {
                        self.artistInfo = summary
                    }
                }
            } catch {
                print("Error parsing artist info JSON: \(error.localizedDescription)")
            }
        }.resume()
    }


    private func fetchLyrics() {
        guard let artistNameEncoded = song.artistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let trackNameEncoded = song.trackName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        let urlString = "https://api.lyrics.ovh/v1/\(artistNameEncoded)/\(trackNameEncoded)"
        
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching lyrics: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let lyrics = json["lyrics"] as? String {
                    DispatchQueue.main.async {
                        self.lyrics = lyrics
                    }
                }
            } catch {
                print("Error parsing lyrics JSON: \(error.localizedDescription)")
            }
        }.resume()
    }
}
