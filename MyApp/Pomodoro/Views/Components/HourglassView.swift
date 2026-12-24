//
//  HourglassView.swift
//  Pomodoro feature
//
//  The animated hourglass, and the "slot" system that lets one hourglass live
//  across the focus, break and completion screens.
//
//  HourglassView only draws. Its inputs:
//    • progress:  0 = start of the phase, 1 = time is up.
//    • isBreak:   when it changes, the glass flips over (focus ↔ break).
//    • isRunning: the falling stream and grains show only while the timer runs.
//    • outline / glass: frame color and the color inside the glass
//      (use a light outline and a faint glass on dark cards).
//  The timer logic knows nothing about how it is drawn.
//

import SwiftUI

struct HourglassView: View {
    var progress: Double
    var outline: Color = .appInk
    var glass: Color = .white.opacity(0.7)
    var isBreak: Bool = false
    var isRunning: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // What is drawn right now. Kept apart from the inputs so a flip can finish
    // before the new phase's sand appears. nil until the view first appears.
    // settle: 0 right after a flip, 1 once the sand rests on the neck.
    // flow: 1 while pouring, 0 when paused (fades the stream out).
    @State private var shownProgress: Double?
    @State private var shownBreak: Bool?
    @State private var rotation = 0.0
    @State private var settle = 1.0
    @State private var sandOpacity = 1.0
    @State private var flow = 1.0
    @State private var isFlipping = false

    private var clamped: Double { min(max(progress, 0), 1) }

    var body: some View {
        let shown = shownProgress ?? clamped
        let pouring = shown > 0.001 && shown < 0.999

        // Redraws 60 times a second only while grains are falling; otherwise it is still.
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: !isRunning || !pouring || reduceMotion)) { context in
            HourglassDrawing(progress: shown,
                             settle: settle,
                             sandOpacity: sandOpacity,
                             inverted: shownBreak ?? isBreak,
                             flow: flow,
                             time: context.date.timeIntervalSinceReferenceDate,
                             showsGrains: !reduceMotion,
                             ink: outline,
                             glass: glass)
                .rotationEffect(.degrees(rotation))
        }
        .accessibilityHidden(true)   // the time text next to it is what VoiceOver reads
        .onAppear {
            shownProgress = clamped
            shownBreak = isBreak
            flow = isRunning ? 1 : 0
        }
        .onChange(of: clamped) { old, new in follow(from: old, to: new) }
        .onChange(of: isBreak) { flip() }
        .onChange(of: isRunning) { _, running in
            withAnimation(.easeInOut(duration: 0.35)) { flow = running ? 1 : 0 }
        }
    }

    // MARK: Following the timer

    /// Moves the sand to match the timer's progress.
    private func follow(from old: Double, to new: Double) {
        // During a flip, or when a phase change is about to start one, the flip handles the sand.
        guard !isFlipping, isBreak == (shownBreak ?? isBreak) else { return }
        if new < old {
            // Reset within the same phase: show it right away, never rewind sand upwards.
            instantly { shownProgress = new }
        } else {
            // The session redraws once a second, so glide over that second instead of jumping.
            withAnimation(reduceMotion ? nil : .linear(duration: 1)) { shownProgress = new }
        }
    }

    /// Applies a change with no animation, even inside an animated update.
    private func instantly(_ change: () -> Void) {
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t, change)
    }

    // MARK: Flip
    // The trick: turn the glass 180°, then in one frame turn it back to 0° and redraw the
    // fallen sand as the new top sand. Posts, caps and shine are the same top and bottom,
    // so that swap is invisible, and the sand keeps its colors (break colors = focus reversed).

    private func flip() {
        guard !isFlipping, isBreak != shownBreak else { return }
        isFlipping = true
        if (shownProgress ?? 1) < 0.999 {
            // Phase skipped early: pour the rest of the sand quickly first.
            withAnimation(.easeIn(duration: 0.4)) { shownProgress = 1 } completion: { turn() }
        } else {
            turn()
        }
    }

    private func turn() {
        // 1. Turn the glass (with Reduce Motion: fade the sand out instead).
        withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 1.1)) {
            if reduceMotion { sandOpacity = 0 } else { rotation = 180 }
        } completion: {
            // 2. In one frame: turn back to 0 and switch to the other phase's colors.
            //    The upside-down pile is drawn as the new top sand, so the picture is identical.
            instantly {
                rotation = 0
                settle = reduceMotion ? 1 : 0
                shownBreak = isBreak
                shownProgress = 0
            }
            // 3. Let the sand slide onto the neck (or fade back in)…
            withAnimation(reduceMotion ? .easeIn(duration: 0.3) : .easeInOut(duration: 0.8)) {
                settle = 1
                sandOpacity = 1
            } completion: {
                isFlipping = false
                if isBreak != shownBreak {
                    flip()                                   // the phase changed again meanwhile
                } else {
                    withAnimation(reduceMotion ? nil : .linear(duration: 1)) {
                        shownProgress = clamped              // …then catch up with the timer
                    }
                }
            }
        }
    }
}

// MARK: - Colors (from the Sketch design)

private enum Sand {
    static func hex(_ v: UInt32) -> Color {
        Color(red: Double(v >> 16 & 0xFF) / 255, green: Double(v >> 8 & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
    static let periwinkle = hex(0xA5A2ED), lilac = hex(0x9A8FD8), violet = hex(0x8C76B9), purple = hex(0x7C5C9A)
    static let grape = hex(0x63407F), mulberry = hex(0x572A5E), plum = hex(0x4E204A)

    // Focus: top sand runs surface → neck, bottom pile runs peak → base.
    // The break uses the same lists reversed, so the sand keeps its colors through the flip.
    static let focusTop = [periwinkle, lilac, violet, purple]
    static let focusBottom = [violet, purple, grape, mulberry, plum]
}

// MARK: - Geometry (everything is drawn in a 100 × 140 design box)

// Plain numbers and paths with no UI state, so the `@Sendable` path builders below can use them
// (marked nonisolated to avoid main-actor warnings).
nonisolated private enum G {
    static let neck: CGFloat = 70, base: CGFloat = 126, top: CGFloat = 14

    static let glass: Path = {
        var p = Path()   // narrow neck: x 48…52, leaving a 2-unit gap inside the edge line
        p.move(to: CGPoint(x: 27, y: 14))
        p.addCurve(to: CGPoint(x: 48, y: 70), control1: CGPoint(x: 27, y: 46), control2: CGPoint(x: 48, y: 58))
        p.addCurve(to: CGPoint(x: 27, y: 126), control1: CGPoint(x: 48, y: 82), control2: CGPoint(x: 27, y: 94))
        p.addLine(to: CGPoint(x: 73, y: 126))
        p.addCurve(to: CGPoint(x: 52, y: 70), control1: CGPoint(x: 73, y: 94), control2: CGPoint(x: 52, y: 82))
        p.addCurve(to: CGPoint(x: 73, y: 14), control1: CGPoint(x: 52, y: 58), control2: CGPoint(x: 73, y: 46))
        p.closeSubpath()
        return p
    }()

    static func pile(_ amount: Double) -> CGFloat { 42 * CGFloat(pow(amount, 0.8)) }
    static func mix(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }
}

/// Any path drawn in the design box, scaled to fit the view.
private struct D: Shape {
    var build: @Sendable (inout Path) -> Void
    func path(in r: CGRect) -> Path {
        var p = Path()
        build(&p)
        return p.applying(CGAffineTransform(translationX: r.minX, y: r.minY).scaledBy(x: r.width / 100, y: r.height / 140))
    }
}

private let glassShape = D { $0 = G.glass }
private let posts = D {
    $0.addRoundedRect(in: CGRect(x: 18, y: 14, width: 3.5, height: 112), cornerSize: CGSize(width: 1.75, height: 1.75))
    $0.addRoundedRect(in: CGRect(x: 78.5, y: 14, width: 3.5, height: 112), cornerSize: CGSize(width: 1.75, height: 1.75))
}
private let caps = D {
    $0.addRoundedRect(in: CGRect(x: 14, y: 5, width: 72, height: 10), cornerSize: CGSize(width: 5, height: 5))
    $0.addRoundedRect(in: CGRect(x: 14, y: 125, width: 72, height: 10), cornerSize: CGSize(width: 5, height: 5))
}
private let shine = D {   // top-left and bottom-right, so the glass looks the same after a flip
    $0.move(to: CGPoint(x: 32, y: 20))
    $0.addCurve(to: CGPoint(x: 41, y: 51), control1: CGPoint(x: 32, y: 36), control2: CGPoint(x: 37, y: 45))
    $0.move(to: CGPoint(x: 68, y: 120))
    $0.addCurve(to: CGPoint(x: 59, y: 89), control1: CGPoint(x: 68, y: 104), control2: CGPoint(x: 63, y: 95))
}

private func vgrad(_ colors: [Color], _ y0: CGFloat, _ y1: CGFloat) -> LinearGradient {
    LinearGradient(colors: colors, startPoint: UnitPoint(x: 0.5, y: y0 / 140),
                   endPoint: UnitPoint(x: 0.5, y: max(y1, y0 + 0.5) / 140))
}

// MARK: - Drawing

private struct HourglassDrawing: View, Animatable {
    var progress: Double              // 0 = top full, 1 = all fallen
    var settle: Double                // 0 right after a flip → 1 once the sand rests on the neck
    var sandOpacity: Double
    var inverted: Bool                // false = focus colors, true = break colors
    var flow: Double                  // 1 while pouring, 0 when paused
    var time: Double                  // drives the moving grains
    var showsGrains: Bool
    var ink: Color
    var glass: Color

    // Shapes and their gradients animate together, so colors never drift from the sand.
    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, Double> {
        get { AnimatablePair(AnimatablePair(progress, settle), flow) }
        set { progress = newValue.first.first; settle = newValue.first.second; flow = newValue.second }
    }

    var body: some View {
        let remaining = 1 - progress, t = CGFloat(settle)
        let topH = G.pile(remaining), pileTop = G.base - G.pile(progress)
        let surface = G.mix(0, G.neck - 38 * CGFloat(pow(remaining, 0.7)), t)
        let pouring = progress > 0.001 && progress < 0.999
        let topColors = inverted ? Array(Sand.focusBottom.reversed()) : Sand.focusTop
        let bottomColors = inverted ? Array(Sand.focusTop.reversed()) : Sand.focusBottom
        // Funnel dip in the top surface while pouring, easing away as the sand runs out.
        let dip = pouring ? 3 * CGFloat(flow) * t * CGFloat(min(1, remaining / 0.05)) : 0

        // Top sand: right after a flip it is the old pile upside down (t = 0), then it slides onto the neck.
        let topSand = D { p in
            guard remaining > 0.002 else { return }
            let side = G.mix(G.top + 0.6 * topH, G.neck, t), tip = G.mix(G.top + 1.4 * topH, G.neck, t)
            var r = Path()
            r.move(to: CGPoint(x: 0, y: surface))
            r.addQuadCurve(to: CGPoint(x: 100, y: surface), control: CGPoint(x: 50, y: surface + 2 * dip))
            r.addLine(to: CGPoint(x: 100, y: side))
            r.addQuadCurve(to: CGPoint(x: 0, y: side), control: CGPoint(x: 50, y: tip))
            p = G.glass.intersection(r)
        }
        let bottomSand = D { p in
            guard progress > 0.002 else { return }
            let h = G.base - pileTop
            var r = Path()
            r.move(to: CGPoint(x: 0, y: G.base))
            r.addLine(to: CGPoint(x: 0, y: G.base - 0.6 * h))
            r.addQuadCurve(to: CGPoint(x: 100, y: G.base - 0.6 * h), control: CGPoint(x: 50, y: G.base - 1.4 * h))
            r.addLine(to: CGPoint(x: 100, y: G.base))
            p = G.glass.intersection(r)
        }
        // The pour: wider at the neck, thinner as it falls, rounded where it lands.
        let stream = { (w0: CGFloat, w1: CGFloat, y0: CGFloat) in
            D { p in
                guard pileTop > y0 else { return }
                p.move(to: CGPoint(x: 50 - w0 / 2, y: y0))
                p.addLine(to: CGPoint(x: 50 + w0 / 2, y: y0))
                p.addLine(to: CGPoint(x: 50 + w1 / 2, y: pileTop))
                p.addQuadCurve(to: CGPoint(x: 50 - w1 / 2, y: pileTop), control: CGPoint(x: 50, y: pileTop + w1))
                p.closeSubpath()
            }
        }

        GeometryReader { geo in
            let s = geo.size.width / 100
            ZStack {
                posts.fill(ink)
                glassShape.fill(glass)

                ZStack {
                    topSand.fill(vgrad(topColors, G.mix(G.top, surface, t), G.mix(G.top + topH, G.neck, t)))
                    bottomSand.fill(vgrad(bottomColors, pileTop, G.base))
                    if pouring {
                        ZStack {
                            stream(3.6, 2.6, G.neck + 3).fill(Sand.purple).opacity(0.22)   // soft glow
                            stream(2.0, 1.2, G.neck - 3).fill(Sand.purple)
                            if showsGrains { grains(pileTop: pileTop, color: bottomColors[0]) }
                        }
                        .opacity(flow)
                    }
                }
                .opacity(sandOpacity)

                shine.stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: 2.4 * s, lineCap: .round))
                glassShape.stroke(ink, lineWidth: 2 * s)
                caps.fill(ink)
            }
        }
        .aspectRatio(100 / 140, contentMode: .fit)
    }

    /// Grains sliding down the stream, and a few hopping off the pile where it lands.
    private func grains(pileTop: CGFloat, color: Color) -> some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / 100, y: size.height / 140)
            let c = ctx
            func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ fill: Color) {
                c.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(fill))
            }
            let start = G.neck - 2, length = max(1, pileTop - start)
            for i in 0..<9 {
                let travel = time * 55 / Double(length) + Double(i) / 9     // 55 design units per second
                let lap = floor(travel)                                     // each trip wobbles differently
                dot(50 + CGFloat(sin(Double(i) * 12.9898 + lap * 3.1)) * 0.6,
                    start + CGFloat(travel - lap) * length,
                    i % 3 == 0 ? 0.7 : 0.45,
                    i % 2 == 0 ? .white.opacity(0.6) : color)
            }
            for (dx, offset) in [(-3.2, 0.0), (2.8, 0.25), (-1.7, 0.5), (2.0, 0.75)] as [(CGFloat, Double)] {
                let u = (time * 1.6 + offset).truncatingRemainder(dividingBy: 1)
                dot(50 + dx * CGFloat(u), pileTop - CGFloat(sin(u * .pi)) * 2.4 + CGFloat(u) * 1.6,
                    0.5, color.opacity(1 - u))
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Shared hourglass across screens
//
// The focus, break and completion screens are separate views, so each would normally
// create its own hourglass and the flip would never be seen. Instead, inside
// PomodoroSessionView each screen only marks *where* its hourglass goes (HourglassSlot),
// and the session draws ONE HourglassView over that spot. It stays alive when the
// screen changes, so it can flip, glide to the break screen's corner, or fade into the
// completion screen's check mark.
//
// Outside a session (previews, the setup screens) the slot just draws its own hourglass.

struct HourglassSlot: View {
    let progress: Double
    var isBreak: Bool = false
    var isRunning: Bool = true

    @Environment(\.usesSharedHourglass) private var usesSharedHourglass

    var body: some View {
        if usesSharedHourglass {
            // Invisible, same shape as the hourglass; only reports where it is.
            Color.clear
                .aspectRatio(100 / 140, contentMode: .fit)
                .anchorPreference(key: HourglassSlotKey.self, value: .bounds) { $0 }
                .accessibilityHidden(true)
        } else {
            HourglassView(progress: progress, isBreak: isBreak, isRunning: isRunning)
        }
    }
}

extension EnvironmentValues {
    /// True inside a screen that draws one shared hourglass over the slot.
    @Entry var usesSharedHourglass = false
}

/// Where the current screen's hourglass slot is.
struct HourglassSlotKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    // While one screen fades into the next, both may report a slot: the first one wins.
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

extension View {
    /// Draws one hourglass, kept alive across screen changes, over the hourglass
    /// slot of whatever screen is inside. Hidden when that screen has no slot.
    /// With `isFinished`, it shrinks and fades into the completion screen's slot (behind the check mark).
    func sharedHourglass(progress: Double, isBreak: Bool, isRunning: Bool, isFinished: Bool = false) -> some View {
        environment(\.usesSharedHourglass, true)
            .overlayPreferenceValue(HourglassSlotKey.self) { anchor in
                GeometryReader { geo in
                    let rect = anchor.map { geo[$0] } ?? .zero
                    // Always in the tree (never inside an `if`), so its flip state survives.
                    HourglassView(progress: progress, isBreak: isBreak, isRunning: isRunning)
                        .scaleEffect(isFinished ? 0.5 : 1)
                        .opacity(isFinished ? 0 : 1)
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                        // The focus and break screens can place the slot a little differently
                        // (Flexible's are laid out differently), so glide there during the flip.
                        .animation(.smooth(duration: 0.6), value: isBreak)
                        // At the end of the session: glide to the check mark while shrinking and fading.
                        .animation(.easeIn(duration: 0.45), value: isFinished)
                        .opacity(anchor == nil ? 0 : 1)
                }
            }
    }
}

// MARK: - Previews

#Preview("Hourglass stages") {
    VStack(spacing: 24) {
        HStack(spacing: 24) {
            HourglassView(progress: 0)
            HourglassView(progress: 0.5)
            HourglassView(progress: 1)
        }
        HStack(spacing: 24) {
            HourglassView(progress: 0, isBreak: true)
            HourglassView(progress: 0.5, isBreak: true)
            HourglassView(progress: 1, isBreak: true)
        }
        // On a dark card: light outline, faint glass.
        HStack(spacing: 24) {
            HourglassView(progress: 0.3, outline: .white, glass: .white.opacity(0.1))
            HourglassView(progress: 0.7, outline: .white, glass: .white.opacity(0.1), isBreak: true)
        }
        .padding()
        .background(Color.black, in: RoundedRectangle(cornerRadius: 24))
    }
    .frame(height: 520)
    .padding()
    .background(Color.appBackground)
}

#Preview("Flip demo: 10 s phases") {
    struct Demo: View {
        @State private var progress = 0.0
        @State private var isBreak = false
        var body: some View {
            HourglassView(progress: progress, isBreak: isBreak)
                .frame(height: 260)
                .padding()
                .task {
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(1))
                        if progress >= 1 { isBreak.toggle(); progress = 0 } else { progress += 0.1 }
                    }
                }
        }
    }
    return Demo()
}
