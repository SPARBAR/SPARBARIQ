//
//  SPARBARIQApp.swift
//  SPARBARIQ
//
//  Created by Angelina Gill on 15/02/2026.
//

import SwiftUI
import SwiftData

@main
struct SPARBARIQApp: App {
    
    @State private var isLoading = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                
                if isLoading {
                    LaunchLoadingView()
                        .transition(.opacity)
                } else {
                    HomeView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.9), value: isLoading)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    isLoading = false
                }
            }
        }
    }
}
