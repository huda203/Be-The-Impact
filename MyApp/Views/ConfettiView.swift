//
//  ConfettiView.swift
//  MyApp
//
//  Created by Huda Abdelkader on 14/07/1448 AH.
//

import SwiftUI
import AVFoundation

struct ConfettiPiece: Identifiable {
    let id = UUID()
    let dx: CGFloat
    let dy: CGFloat
    let color: Color
    let rotation: Double
    let delay: Double
    
}
struct ConfettiView: View {
    @State private var fall = false
    @State private var burst = false
    @State private var player: AVAudioPlayer?
    @State private var pieces: [ConfettiPiece] = (0..<120).map { _ in
        ConfettiPiece(
            dx: CGFloat.random(in: -220 ... 220),
            dy: CGFloat.random(in: -450 ... 450),
            
            color: [Color.appAccent, Color.appInk, Color("DeepPlum"), Color.appGray].randomElement()!,
            rotation: Double.random(in: 180...720),
            delay: Double.random(in: 0...0.5)
        )
    }
    var body: some View {
        GeometryReader { geo in
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: 2)
                    .fill(piece.color)
                    .frame(width: 12, height: 22)
                    .position(
                        x: geo.size.width / 2 + (burst ? piece.dx : 0),
                        y: geo.size.height / 2 + (burst ? piece.dy : 0) + (fall ? geo.size.height + 200 : 0)
                    )
            }
            
        }
        
        .task {
            if let url = Bundle.main.url(forResource: "success", withExtension: "mp3") {
                player = try? AVAudioPlayer(contentsOf: url)
                player?.play()
            }
            withAnimation(.easeOut(duration: 0.6)) { burst = true }
            try? await Task.sleep(for: .seconds(0.6))
            withAnimation(.easeIn(duration: 1.5)) { fall = true }
        }
    }
}

#Preview {
    ConfettiView()
}
