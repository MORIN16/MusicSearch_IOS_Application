//  ContentView.swift
//  MusicSearch_L20231009_Maureen
//
//  Created by 12 on 2024/6/14.
//

import SwiftUI
import UIKit

struct ContentView: View {
    
    @ObservedObject var viewModel: SongListViewModel
    @StateObject private var likedSongs = LikedSongsViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(searchTerm: $viewModel.searchTerm)
                
                if viewModel.songs.isEmpty {
                    EmptyStateView()
                } else {
                    List(viewModel.songs) { song in
                        SongView(song: song)
                            .environmentObject(likedSongs)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationBarTitle("Music Search", displayMode: .inline)
            .navigationBarItems(trailing: NavigationLink(destination: LikedSongsView().environmentObject(likedSongs)) {
                Image(systemName: "heart.circle")
                    .resizable()
                    .frame(width: 30, height: 30)
                    .padding()
            })
        }
        .environmentObject(likedSongs)
    }
}

struct LikedSongsView: View {
    @EnvironmentObject var likedSongs: LikedSongsViewModel
    
    var body: some View {
        List(likedSongs.likedSongs) { song in
            SongView(song: song)
                .environmentObject(likedSongs)
        }
        .navigationTitle("Liked Songs")
    }
}

struct SongView : View {
    @ObservedObject var song : SongViewModel
    @EnvironmentObject var likedSongs: LikedSongsViewModel
    
    var body: some View {
        NavigationLink(destination: SongDetailView(song: song)) {
            HStack {
                ArtworkView(image: song.artwork)
                    .padding(.trailing)
                VStack(alignment: .leading) {
                    Text(song.trackName)
                    Text(song.artistName)
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
                Spacer()
//                Button(action: {
//                    song.liked.toggle()
//                    if song.liked {
//                        likedSongs.add(song)
//                        print("Added song: \(song.trackName)")
//                    } else {
//                        likedSongs.remove(song)
//                        print("Removed song: \(song.trackName)")
//                    }
//                }) {
//                    Image(systemName: song.liked ? "heart.fill" : "heart")
//                        .foregroundColor(song.liked ? .red : .gray)
//                }
            }
            .padding()
        }
    }
}

struct ArtworkView : View {
    let image : Image?
    var body: some View {
        ZStack {
            if image != nil {
                image
            } else {
                Color(.systemIndigo)
                Image(systemName: "music.note")
                    .font(.largeTitle)
                    .foregroundColor(.white)
            }
        }
        .frame(width: 50, height: 50)
        .shadow(radius: 5)
        .padding(.trailing, 5)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack {
            Spacer()
            Image(systemName: "music.note")
                .font(.system(size: 85))
                .padding(.bottom)
            Text("Start searching for music...")
                .font(.title)
            Spacer()
        }
        .padding()
        .foregroundColor(Color(.systemIndigo))
    }
}

struct SearchBar: UIViewRepresentable {
    typealias UIViewType = UISearchBar
    
    @Binding var searchTerm : String
    
    func makeUIView(context: Context) -> UISearchBar {
        let searchBar = UISearchBar(frame: .zero)
        searchBar.delegate = context.coordinator
        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = "Type a song, artist, or album name..."
        return searchBar
    }
    
    func updateUIView(_ uiView: UISearchBar, context: Context) {
    }
    
    func makeCoordinator() -> SearchBarCoordinator {
        return SearchBarCoordinator(searchTerm: $searchTerm)
    }
    
    class SearchBarCoordinator: NSObject, UISearchBarDelegate {
        @Binding var searchTerm : String
        
        init(searchTerm: Binding<String>){
            self._searchTerm = searchTerm
        }
        
        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchTerm = searchBar.text ?? ""
            UIApplication.shared.windows.first { $0.isKeyWindow }?.endEditing(true)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(viewModel: SongListViewModel())
    }
}
