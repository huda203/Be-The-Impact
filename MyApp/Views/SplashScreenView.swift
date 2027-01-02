import SwiftUI

// Splash screen: Dotti logo
// 0.0 - 0.5 s : logo pops in
// 0.8 s, 1.25 s : the eyes blink two times
// 1.7 - 2.3 s : the mouth wiggles and gets bigger
// 2.2 - 3.1 s : the mouth opens and fills the whole screen with white
// 3.5 s       : onFinish() is called

struct SplashScreenView: View {

    var onFinish: () -> Void = {}

    // ---- Settings you can change ----
    private let totalTime: Double = 3.5
    private let logoWidthFraction: CGFloat = 0.72     // logo width compared to the screen
    // ---------------------------------

    // Colors from your logo
    //the line down is wrong but cant change it
    private let plum  = Color("BlackC")
    private let white = Color(red: 250/255, green: 249/255, blue: 247/255)

    // Logo size is 433 x 191. These points are inside that size.
    private let aspect: CGFloat = 191.0 / 433.0
    private let leftEyeAnchor  = UnitPoint(x: 52.5 / 433, y: 76 / 191)
    private let rightEyeAnchor = UnitPoint(x: 167 / 433,  y: 93 / 191)
    private let mouthAnchor    = UnitPoint(x: 118 / 433,  y: 175.5 / 191)

    @State private var startDate = Date()

    var body: some View {
        ZStack {
            plum

            TimelineView(.animation) { timeline in
                let elapsed = timeline.date.timeIntervalSince(startDate)

                GeometryReader { geo in
                    content(size: geo.size, t: elapsed)
                }
            }
        }
        .ignoresSafeArea()
        .task {
            try? await Task.sleep(nanoseconds: UInt64(totalTime * 1_000_000_000))
            onFinish()
        }
    }

    // MARK: Everything on screen
    private func content(size: CGSize, t: Double) -> some View {
        let logoW = size.width * logoWidthFraction
        let logoH = logoW * aspect

        // 1. Logo pops in
        let appear = clamp(t / 0.5)
        let logoScale = 0.85 + 0.15 * easeOutBack(appear)
        let logoOpacity = easeOut(appear)

        // 2. Blink two times (1 = open, 0.05 = closed)
        let blinkAmount = max(blink(t, start: 0.8), blink(t, start: 1.25))
        let eyeOpen = 1 - 0.95 * blinkAmount

        // 3. Mouth wiggles and gets bigger
        let m = clamp((t - 1.7) / 0.6)
        let wave = 2 * Double.pi * 2 * m
        let mouthAngle = 12 * sin(wave) * (1 - 0.3 * m)
        let mouthShift = 8 * sin(wave + 1) * logoW / 433
        let mouthScale = 1 + 0.6 * (m * m * (3 - 2 * m))

        // 4. Mouth opens and covers the screen
        let originX = (size.width - logoW) / 2
        let originY = (size.height - logoH) / 2
        let mouthX = originX + logoW * 118 / 433
        let mouthY = originY + logoH * 175.5 / 191

        let farX = max(mouthX, size.width - mouthX)
        let farY = max(mouthY, size.height - mouthY)
        let radius = sqrt(farX * farX + farY * farY) * 1.05

        let grow = clamp((t - 2.2) / 0.9)
        let diameter = 2 * radius * pow(grow, 2.5)

        return ZStack(alignment: .topLeading) {

            // The logo, made of 4 layers
            ZStack {
                Image("dotti_body_white")
                    .resizable()

                Image("dotti_eye_left_plum")
                    .resizable()
                    .scaleEffect(x: 1, y: eyeOpen, anchor: leftEyeAnchor)

                Image("dotti_eye_right_plum")
                    .resizable()
                    .scaleEffect(x: 1, y: eyeOpen, anchor: rightEyeAnchor)

                Image("dotti_mouth_white")
                    .resizable()
                    .scaleEffect(mouthScale, anchor: mouthAnchor)
                    .rotationEffect(.degrees(mouthAngle), anchor: mouthAnchor)
                    .offset(x: mouthShift)
            }
            .frame(width: logoW, height: logoH)
            .scaleEffect(logoScale)
            .opacity(logoOpacity)
            .position(x: size.width / 2, y: size.height / 2)

            // The big white circle growing out of the mouth
            Circle()
                .fill(white)
                .frame(width: max(diameter, 0.1), height: max(diameter, 0.1))
                .position(x: mouthX, y: mouthY)
                .opacity(grow > 0 ? 1 : 0)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    // MARK: Helpers
    private func blink(_ t: Double, start: Double) -> Double {
        let b = clamp((t - start) / 0.28)
        return sin(Double.pi * b)
    }

    private func clamp(_ x: Double) -> Double {
        min(max(x, 0), 1)
    }

    private func easeOut(_ t: Double) -> Double {
        1 - pow(1 - t, 3)
    }

    private func easeOutBack(_ t: Double) -> Double {
        let c1 = 1.70158
        let c3 = c1 + 1
        return 1 + c3 * pow(t - 1, 3) + c1 * pow(t - 1, 2)
    }
}

#Preview {
    SplashScreenView()
}
