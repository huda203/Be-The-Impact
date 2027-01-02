//
//  BreakActivity.swift
//  Pomodoro feature
//
//  The activity shown during a break: a stick figure doing jumping jacks, a stretch,
//  squats, walking or jogging in place. Drawn in code (no images), in the same plum
//  colors as the hourglass. With Reduce Motion it shows one still pose and no waves.
//
//  How it moves: each activity is a short loop of poses. Every frame works out where
//  we are in the loop and blends the two nearest poses, so the figure moves smoothly
//  without any animation files. To add an activity: define its poses, add it to `all`.
//

import SwiftUI

// MARK: - Colors (same plum palette as the hourglass's sand)

private let periwinkle = Color(red: 0xA5 / 255, green: 0xA2 / 255, blue: 0xED / 255)
private let lavender = Color(red: 0x8C / 255, green: 0x76 / 255, blue: 0xB9 / 255)   // motion waves

/// Dark plum at the head, light periwinkle at the feet.
private let figureGradient = Gradient(stops: [
    .init(color: Color(red: 0x4E / 255, green: 0x20 / 255, blue: 0x4A / 255), location: 0),
    .init(color: Color(red: 0x63 / 255, green: 0x40 / 255, blue: 0x7F / 255), location: 0.28),
    .init(color: Color(red: 0x8C / 255, green: 0x76 / 255, blue: 0xB9 / 255), location: 0.5),
    .init(color: Color(red: 0x9A / 255, green: 0x8F / 255, blue: 0xD8 / 255), location: 0.7),
    .init(color: periwinkle, location: 1),
])

// MARK: - Poses

/// Joint positions in a 200 × 240 drawing space.
/// Head, neck, shoulders and hips never move, so only arms and legs are stored.
struct Pose {
    var leftElbow, leftHand, rightElbow, rightHand: CGPoint
    var leftKnee, leftFoot, rightKnee, rightFoot: CGPoint
    var lift: CGFloat = 0   // negative = whole body in the air
    var drop: CGFloat = 0   // positive = head, arms and hips lowered, feet stay on the floor (squats)

    /// Blends toward `other`. t = 0 is self, t = 1 is other.
    func mixed(with other: Pose, _ t: CGFloat) -> Pose {
        func mix(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
            CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        }
        return Pose(
            leftElbow: mix(leftElbow, other.leftElbow), leftHand: mix(leftHand, other.leftHand),
            rightElbow: mix(rightElbow, other.rightElbow), rightHand: mix(rightHand, other.rightHand),
            leftKnee: mix(leftKnee, other.leftKnee), leftFoot: mix(leftFoot, other.leftFoot),
            rightKnee: mix(rightKnee, other.rightKnee), rightFoot: mix(rightFoot, other.rightFoot),
            lift: lift + (other.lift - lift) * t,
            drop: drop + (other.drop - drop) * t
        )
    }

    static let standing = Pose(
        leftElbow: CGPoint(x: 92, y: 104), leftHand: CGPoint(x: 88, y: 128),
        rightElbow: CGPoint(x: 108, y: 104), rightHand: CGPoint(x: 112, y: 128),
        leftKnee: CGPoint(x: 96, y: 180), leftFoot: CGPoint(x: 93, y: 220),
        rightKnee: CGPoint(x: 104, y: 180), rightFoot: CGPoint(x: 107, y: 220)
    )

    static let armsOut = Pose(
        leftElbow: CGPoint(x: 74, y: 78), leftHand: CGPoint(x: 48, y: 74),
        rightElbow: CGPoint(x: 126, y: 78), rightHand: CGPoint(x: 152, y: 74),
        leftKnee: CGPoint(x: 94, y: 180), leftFoot: CGPoint(x: 88, y: 220),
        rightKnee: CGPoint(x: 106, y: 180), rightFoot: CGPoint(x: 112, y: 220)
    )

    static let jump = Pose(
        leftElbow: CGPoint(x: 78, y: 54), leftHand: CGPoint(x: 62, y: 26),
        rightElbow: CGPoint(x: 122, y: 54), rightHand: CGPoint(x: 138, y: 26),
        leftKnee: CGPoint(x: 84, y: 180), leftFoot: CGPoint(x: 68, y: 220),
        rightKnee: CGPoint(x: 116, y: 180), rightFoot: CGPoint(x: 132, y: 220),
        lift: -10
    )

    /// Arms go around the head and the hands meet above it.
    static let reachUp = Pose(
        leftElbow: CGPoint(x: 74, y: 38), leftHand: CGPoint(x: 97, y: 4),
        rightElbow: CGPoint(x: 126, y: 38), rightHand: CGPoint(x: 103, y: 4),
        leftKnee: CGPoint(x: 96, y: 180), leftFoot: CGPoint(x: 93, y: 220),
        rightKnee: CGPoint(x: 104, y: 180), rightFoot: CGPoint(x: 107, y: 220)
    )

    /// Bottom of a squat: body lowered 36, knees bent out, hands together in front of the chest.
    /// Arm points are given before the drop; knees and feet are where they really are.
    static let squat = Pose(
        leftElbow: CGPoint(x: 80, y: 98), leftHand: CGPoint(x: 97, y: 100),
        rightElbow: CGPoint(x: 120, y: 98), rightHand: CGPoint(x: 103, y: 100),
        leftKnee: CGPoint(x: 74, y: 190), leftFoot: CGPoint(x: 86, y: 220),
        rightKnee: CGPoint(x: 126, y: 190), rightFoot: CGPoint(x: 114, y: 220),
        drop: 36
    )

    /// Walking in place: left knee up a little, right arm swings forward.
    static let walkLeft = Pose(
        leftElbow: CGPoint(x: 90, y: 104), leftHand: CGPoint(x: 87, y: 128),
        rightElbow: CGPoint(x: 110, y: 100), rightHand: CGPoint(x: 107, y: 114),
        leftKnee: CGPoint(x: 95, y: 168), leftFoot: CGPoint(x: 94, y: 204),
        rightKnee: CGPoint(x: 104, y: 180), rightFoot: CGPoint(x: 107, y: 220)
    )

    static let walkRight = Pose(
        leftElbow: CGPoint(x: 90, y: 100), leftHand: CGPoint(x: 93, y: 114),
        rightElbow: CGPoint(x: 110, y: 104), rightHand: CGPoint(x: 113, y: 128),
        leftKnee: CGPoint(x: 96, y: 180), leftFoot: CGPoint(x: 93, y: 220),
        rightKnee: CGPoint(x: 105, y: 168), rightFoot: CGPoint(x: 106, y: 204)
    )

    /// Jogging in place: bent arms, both feet down.
    static let jogDown = Pose(
        leftElbow: CGPoint(x: 84, y: 104), leftHand: CGPoint(x: 92, y: 86),
        rightElbow: CGPoint(x: 116, y: 104), rightHand: CGPoint(x: 108, y: 86),
        leftKnee: CGPoint(x: 96, y: 180), leftFoot: CGPoint(x: 93, y: 220),
        rightKnee: CGPoint(x: 104, y: 180), rightFoot: CGPoint(x: 107, y: 220)
    )

    /// Left knee high, right hand pumps up, small hop.
    static let jogLeft = Pose(
        leftElbow: CGPoint(x: 84, y: 106), leftHand: CGPoint(x: 88, y: 118),
        rightElbow: CGPoint(x: 116, y: 100), rightHand: CGPoint(x: 106, y: 80),
        leftKnee: CGPoint(x: 94, y: 156), leftFoot: CGPoint(x: 96, y: 192),
        rightKnee: CGPoint(x: 104, y: 180), rightFoot: CGPoint(x: 107, y: 220),
        lift: -4
    )

    static let jogRight = Pose(
        leftElbow: CGPoint(x: 84, y: 100), leftHand: CGPoint(x: 94, y: 80),
        rightElbow: CGPoint(x: 116, y: 106), rightHand: CGPoint(x: 112, y: 118),
        leftKnee: CGPoint(x: 96, y: 180), leftFoot: CGPoint(x: 93, y: 220),
        rightKnee: CGPoint(x: 106, y: 156), rightFoot: CGPoint(x: 104, y: 192),
        lift: -4
    )
}

// MARK: - Activities

struct BreakActivity {
    let name: String
    let tip: String
    /// Each pose, and how many seconds it takes to move to the next one. The last pose moves back to the first.
    let keyframes: [(pose: Pose, seconds: Double)]
    /// The pose shown when Reduce Motion is on.
    let stillPose: Int

    func pose(at time: TimeInterval) -> Pose {
        let total = keyframes.reduce(0) { $0 + $1.seconds }
        var t = time.truncatingRemainder(dividingBy: total)
        for (index, frame) in keyframes.enumerated() {
            if t < frame.seconds {
                let f = t / frame.seconds
                let eased = f * f * (3 - 2 * f)   // ease in and out
                let next = keyframes[(index + 1) % keyframes.count].pose
                return frame.pose.mixed(with: next, CGFloat(eased))
            }
            t -= frame.seconds
        }
        return keyframes[0].pose
    }

    /// One jack is about 1.4 seconds.
    static let jumpingJacks = BreakActivity(
        name: String(localized: "Jumping jacks"),
        tip: String(localized: "Jump, arms up, then back. Keep it easy."),
        keyframes: [(Pose.standing, 0.35), (Pose.armsOut, 0.35), (Pose.jump, 0.35), (Pose.armsOut, 0.35)],
        stillPose: 2
    )

    /// One slow loop is 6 seconds: breathe in, arms out, reach up, hold and breathe out.
    static let reachUpTall = BreakActivity(
        name: String(localized: "Reach up tall"),
        tip: String(localized: "Stretch your arms up and breathe in slowly."),
        keyframes: [(Pose.standing, 1.5), (Pose.armsOut, 1.5), (Pose.reachUp, 1.5), (Pose.reachUp, 1.5)],
        stillPose: 2
    )

    /// 4 seconds: go down slowly, hold, come up, pause.
    static let squats = BreakActivity(
        name: String(localized: "Squats"),
        tip: String(localized: "Sit back like there's a chair, then stand up."),
        keyframes: [(Pose.standing, 1.2), (Pose.squat, 0.8), (Pose.squat, 1.2), (Pose.standing, 0.8)],
        stillPose: 1
    )

    /// One step every half second.
    static let walking = BreakActivity(
        name: String(localized: "Walk in place"),
        tip: String(localized: "Lift your feet and swing your arms gently."),
        keyframes: [(Pose.walkLeft, 0.5), (Pose.standing, 0.5), (Pose.walkRight, 0.5), (Pose.standing, 0.5)],
        stillPose: 0
    )

    /// Quicker steps, higher knees.
    static let jogging = BreakActivity(
        name: String(localized: "Jog in place"),
        tip: String(localized: "Light, quick steps. Keep it easy."),
        keyframes: [(Pose.jogLeft, 0.22), (Pose.jogDown, 0.22), (Pose.jogRight, 0.22), (Pose.jogDown, 0.22)],
        stillPose: 0
    )

    static let all: [BreakActivity] = [.jumpingJacks, .reachUpTall, .squats, .walking, .jogging]

    /// A random activity from `all`, never the one at `current`.
    static func randomIndex(otherThan current: Int?) -> Int {
        all.indices.filter { $0 != current }.randomElement() ?? 0
    }
}

// MARK: - Stick figure

struct StickFigureView: View {
    let activity: BreakActivity
    @State private var start = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSince(start)
            let pose = reduceMotion
                ? activity.keyframes[activity.stillPose].pose
                : activity.pose(at: time)
            // Where the figure was a moment ago, to see which hands and feet are moving. No waves with Reduce Motion.
            // Looking 0.15 s back (not less) keeps the waves steady instead of flickering.
            let before: Pose? = reduceMotion ? nil : activity.pose(at: time - 0.15)

            Canvas { context, size in
                // Fit the 200 × 252 drawing space (12 extra on top for raised hands) into the view.
                let s = min(size.width / 200, size.height / 252)
                let ox = (size.width - 200 * s) / 2
                let oy = (size.height - 252 * s) / 2 + 12 * s
                func p(_ q: CGPoint) -> CGPoint {
                    CGPoint(x: ox + q.x * s, y: oy + (q.y + pose.lift) * s)
                }
                // Moves a point down by a squat's drop. Used for everything above the knees.
                func lowered(_ q: CGPoint, by drop: CGFloat) -> CGPoint {
                    CGPoint(x: q.x, y: q.y + drop)
                }

                // Floor shadow stays on the ground and shrinks while jumping.
                let shadowWidth = 70 * (1 + pose.lift / 40) * s
                let shadow = CGRect(x: ox + 100 * s - shadowWidth / 2, y: oy + 221 * s,
                                    width: shadowWidth, height: 6 * s)
                context.fill(Path(ellipseIn: shadow), with: .color(.black.opacity(0.07)))

                let d = pose.drop
                let neck = lowered(CGPoint(x: 100, y: 56), by: d)
                let shoulder = lowered(CGPoint(x: 100, y: 80), by: d)
                let hips = lowered(CGPoint(x: 100, y: 140), by: d)
                let arms = [pose.leftHand, pose.leftElbow, pose.rightElbow, pose.rightHand].map { lowered($0, by: d) }
                var limbs = Path()
                limbs.addLines([neck, hips].map(p))
                limbs.addLines([arms[0], arms[1], shoulder, arms[2], arms[3]].map(p))
                limbs.addLines([pose.leftFoot, pose.leftKnee, hips, pose.rightKnee, pose.rightFoot].map(p))

                let headCenter = p(lowered(CGPoint(x: 100, y: 40), by: d))
                let head = Path(ellipseIn: CGRect(x: headCenter.x - 16 * s, y: headCenter.y - 16 * s,
                                                  width: 32 * s, height: 32 * s))

                // One gradient for the whole figure, from the top of the head to the feet.
                let shading = GraphicsContext.Shading.linearGradient(
                    figureGradient,
                    startPoint: p(lowered(CGPoint(x: 100, y: 24), by: d)),
                    endPoint: p(CGPoint(x: 100, y: 220))
                )
                context.stroke(limbs, with: shading,
                               style: StrokeStyle(lineWidth: 7 * s, lineCap: .round, lineJoin: .round))
                context.fill(head, with: shading)

                // Motion waves: soft arcs that ripple slowly outward behind each moving hand or foot.
                // Every move gets them (stronger when faster); holds show none.
                if let before {
                    let joints = [
                        (lowered(pose.leftHand, by: pose.drop), lowered(before.leftHand, by: before.drop)),
                        (lowered(pose.rightHand, by: pose.drop), lowered(before.rightHand, by: before.drop)),
                        (pose.leftFoot, before.leftFoot), (pose.rightFoot, before.rightFoot),
                    ]
                    for (now, then) in joints {
                        let dx = now.x - then.x
                        let dy = (now.y + pose.lift) - (then.y + before.lift)
                        let speed = hypot(dx, dy) / 0.15              // drawing units per second
                        let strength = min(max((speed - 8) / 60, 0), 1) * 0.6   // never fully solid
                        guard strength > 0 else { continue }
                        let behind = atan2(-dy, -dx)                  // opposite to the motion
                        // Two ripples, half a cycle apart. Each grows outward and fades over 1.6 s.
                        for offset in [0.0, 0.5] {
                            let phase = (time / 1.6 + offset).truncatingRemainder(dividingBy: 1)
                            var wave = Path()
                            wave.addRelativeArc(center: p(now), radius: (10 + 12 * phase) * s,
                                                startAngle: .radians(behind - 0.5), delta: .radians(1.0))
                            context.stroke(wave, with: .color(lavender.opacity(strength * (1 - phase))),
                                           style: StrokeStyle(lineWidth: 2.5 * s, lineCap: .round))
                        }
                    }
                }
            }
        }
        .aspectRatio(200 / 252, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Stick figure doing \(activity.name.localizedLowercase)")
    }
}

// MARK: - Previews

#Preview("All activities") {
    ScrollView(.horizontal) {
        HStack {
            ForEach(BreakActivity.all.indices, id: \.self) { index in
                VStack {
                    StickFigureView(activity: BreakActivity.all[index])
                        .frame(height: 220)
                    Text(BreakActivity.all[index].name).font(.footnote)
                }
            }
        }
        .padding()
    }
    .background(Color.appBackground)
}
