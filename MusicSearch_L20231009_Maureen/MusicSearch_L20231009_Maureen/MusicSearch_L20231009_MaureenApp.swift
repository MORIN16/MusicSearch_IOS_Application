//
//  MusicSearch_L20231009_MaureenApp.swift
//  MusicSearch_L20231009_Maureen
//
//  Created by 12 on 2024/6/14.
//

import SwiftUI

@main
struct MusicSearch_L20231009_MaureenApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: SongListViewModel())
                .environmentObject(LikedSongsViewModel())
        }
    }
}
