
//  SongListViewModel.swift
//  MusicSearch_L20231009_Maureen
//
//  Created by 12 on 2024/6/15.
//

import Combine
import Foundation
import SwiftUI

class SongListViewModel : ObservableObject {
    @Published var searchTerm : String = ""
    @Published public private(set ) var songs : [SongViewModel] = []
    
    private let dataModel : MusicModel = MusicModel()
    private let artworkLoader : ArtworkLoader = ArtworkLoader()
    private var disposable = Set<AnyCancellable>()
    
    init(){
        $searchTerm
            .sink(receiveValue: loadSongs(searchTerm:))
            .store(in: &disposable)
    }
    
    private func loadSongs(searchTerm: String){
        songs.removeAll()
        artworkLoader.reset()
        
        dataModel.loadSongs(searchTerm: searchTerm){ songs in
            songs.forEach {
                self.appendSong(song: $0)
            }
        }
    }
    
    private func appendSong(song : Song){
        let songViewModel = SongViewModel(song : song)
        DispatchQueue.main.async {
            self.songs.append(songViewModel)
        }
        
        artworkLoader.loadArtwork(forSong: song){ image in
            DispatchQueue.main.async {
                songViewModel.artwork = image
            }
        }
    }
}

class SongViewModel : Identifiable, ObservableObject {
    let id : Int
    let trackName : String
    let artistName : String
    @Published var artwork : Image?
    @Published var liked: Bool = false
    
    init(song: Song){
        self.id = song.id
        self.trackName = song.trackName
        self.artistName = song.artistName
    }
}

class LikedSongsViewModel: ObservableObject {
    @Published var likedSongs: [SongViewModel] = []
    
    func add(_ song: SongViewModel) {
        if !likedSongs.contains(where: { $0.id == song.id }) {
            likedSongs.append(song)
            print("Liked song added: \(song.trackName)")
        }
    }
    
    func remove(_ song: SongViewModel) {
        likedSongs.removeAll { $0.id == song.id }
        print("Liked song removed: \(song.trackName)")
    }
}
