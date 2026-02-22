import SwiftUI

// MARK: - Star Emoji (⭐ / U+2B50)
// Handcrafted SwiftUI animation - no Lottie required.

struct StarEmojiView: View {
    let size: CGFloat
    var isAnimating: Bool = true

    var body: some View {
        Group {
            if isAnimating {
                TimelineView(.animation) { tl in
                    Canvas { ctx, sz in
                        StarRenderer.draw(ctx: ctx, size: sz, t: tl.date.timeIntervalSinceReferenceDate)
                    }
                }
            } else {
                Canvas { ctx, sz in
                    StarRenderer.draw(ctx: ctx, size: sz, t: 0)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

private enum StarRenderer {
    static func draw(ctx: GraphicsContext, size: CGSize, t: Double) {
        let cx = size.width / 2
        let cy = size.height / 2
        let baseR = min(size.width, size.height) * 0.40

        // ── Breathing pulse ──────────────────────────────────────────
        let pulse  = 1.0 + 0.06 * sin(t * .pi * 0.9)
        let outerR = baseR * pulse
        let innerR = outerR * 0.40

        // ── Soft glow ring ────────────────────────────────────────────
        let glowPath = fivePointStar(cx: cx, cy: cy, outer: outerR * 1.25, inner: innerR * 1.25)
        ctx.fill(glowPath, with: .color(Color(red: 1, green: 0.90, blue: 0.1, opacity: 0.18)))

        // ── Main star (gradient fill) ─────────────────────────────────
        let starPath = fivePointStar(cx: cx, cy: cy, outer: outerR, inner: innerR)
        ctx.fill(starPath, with: .linearGradient(
            Gradient(colors: [
                Color(red: 1.00, green: 0.95, blue: 0.35),
                Color(red: 1.00, green: 0.75, blue: 0.00)
            ]),
            startPoint: CGPoint(x: cx, y: cy - outerR),
            endPoint:   CGPoint(x: cx, y: cy + outerR)
        ))

        // ── Highlight (top-left facet) ────────────────────────────────
        let hiPath = fivePointStar(cx: cx - outerR * 0.12, cy: cy - outerR * 0.12,
                                   outer: outerR * 0.38, inner: innerR * 0.38)
        ctx.fill(hiPath, with: .color(Color.white.opacity(0.28)))

        // ── Orbiting sparkle dots ─────────────────────────────────────
        for i in 0..<3 {
            let phase  = t * 1.3 + Double(i) * (2 * .pi / 3)
            let orbitR = baseR * 1.45
            let sx     = cx + cos(phase) * orbitR
            let sy     = cy + sin(phase) * orbitR
            let alpha  = 0.45 + 0.55 * sin(t * 2.8 + Double(i) * 2.1)
            let dotD   = size.width * (i == 0 ? 0.065 : 0.048)
            let dot    = Path(ellipseIn: CGRect(x: sx - dotD/2, y: sy - dotD/2, width: dotD, height: dotD))
            ctx.fill(dot, with: .color(Color.white.opacity(alpha)))
        }

        // ── Tiny 4-point crosshair sparkle in center ──────────────────
        let sparkAnim = abs(sin(t * 1.5))
        if sparkAnim > 0.3 {
            let sp = crossSpark(cx: cx - outerR * 0.18, cy: cy - outerR * 0.22,
                                r: outerR * 0.11 * sparkAnim)
            ctx.fill(sp, with: .color(Color.white.opacity(sparkAnim * 0.6)))
        }
    }

    // Utility: 5-point star path
    static func fivePointStar(cx: CGFloat, cy: CGFloat, outer: CGFloat, inner: CGFloat) -> Path {
        var path = Path()
        let step = Double.pi / 5          // π / numPoints
        for i in 0..<10 {
            let angle = CGFloat(-.pi / 2 + Double(i) * step)
            let r = i.isMultiple(of: 2) ? outer : inner
            let pt = CGPoint(x: cx + cos(angle) * r, y: cy + sin(angle) * r)
            i == 0 ? path.move(to: pt) : path.addLine(to: pt)
        }
        path.closeSubpath()
        return path
    }

    // Utility: tiny 4-arm sparkle cross
    static func crossSpark(cx: CGFloat, cy: CGFloat, r: CGFloat) -> Path {
        var path = Path()
        let w = r * 0.22
        for angle in [CGFloat(0), .pi / 2, .pi, 3 * .pi / 2] {
            let tip = CGPoint(x: cx + cos(angle) * r, y: cy + sin(angle) * r)
            let lp  = CGPoint(x: cx - sin(angle) * w, y: cy + cos(angle) * w)
            let rp  = CGPoint(x: cx + sin(angle) * w, y: cy - cos(angle) * w)
            path.move(to: lp)
            path.addLine(to: tip)
            path.addLine(to: rp)
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Fire Emoji (🔥 handcrafted alternative)
// Purely SwiftUI – shows how the same Lottie-style animation
// can be reproduced without any JSON file.

struct FireEmojiView: View {
    let size: CGFloat
    var isAnimating: Bool = true

    var body: some View {
        Group {
            if isAnimating {
                TimelineView(.animation) { tl in
                    Canvas { ctx, sz in
                        FireRenderer.draw(ctx: ctx, size: sz, t: tl.date.timeIntervalSinceReferenceDate)
                    }
                }
            } else {
                Canvas { ctx, sz in
                    FireRenderer.draw(ctx: ctx, size: sz, t: 0)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

private enum FireRenderer {
    static func draw(ctx: GraphicsContext, size: CGSize, t: Double) {
        let w = size.width, h = size.height
        let cx = w / 2

        // ── Blue inner flame ──────────────────────────────────────────
        let b1 = 0.8 + 0.2 * sin(t * 4.1)
        let b2 = 0.9 + 0.1 * sin(t * 3.7 + 1)
        let blueFlame = flamePath(cx: cx, baseY: h * 0.95,
                                  halfW: w * 0.14 * b2,
                                  tipY: h * (0.58 - 0.04 * b1),
                                  wobble: sin(t * 5.3) * w * 0.03)
        ctx.fill(blueFlame, with: .linearGradient(
            Gradient(colors: [
                Color(red: 0.2, green: 0.5, blue: 1.0, opacity: 0.9),
                Color(red: 0.5, green: 0.8, blue: 1.0, opacity: 0.4)
            ]),
            startPoint: CGPoint(x: cx, y: h * 0.95),
            endPoint:   CGPoint(x: cx, y: h * 0.55)
        ))

        // ── Main orange/yellow flame ──────────────────────────────────
        let f1 = 1.0 + 0.08 * sin(t * 2.9)
        let f2 = 1.0 + 0.06 * sin(t * 3.5 + 0.8)
        let flame = flamePath(cx: cx, baseY: h * 0.98,
                              halfW: w * 0.35 * f2,
                              tipY: h * (0.12 - 0.04 * sin(t * 2.1)),
                              wobble: sin(t * 3.7) * w * 0.04)
        ctx.fill(flame, with: .linearGradient(
            Gradient(stops: [
                .init(color: Color(red: 0.97, green: 0.60, blue: 0.05), location: 0.0),
                .init(color: Color(red: 1.00, green: 0.82, blue: 0.06), location: 0.45),
                .init(color: Color(red: 1.00, green: 0.96, blue: 0.60), location: 1.0)
            ]),
            startPoint: CGPoint(x: cx, y: h * 0.95),
            endPoint:   CGPoint(x: cx, y: h * 0.08)
        ))

        // ── Glow base ─────────────────────────────────────────────────
        let glow = Path(ellipseIn: CGRect(x: cx - w * 0.28, y: h * 0.80,
                                          width: w * 0.56, height: h * 0.22))
        ctx.fill(glow, with: .radialGradient(
            Gradient(colors: [
                Color(red: 1.0, green: 0.55, blue: 0.0, opacity: 0.4),
                Color.clear
            ]),
            center:      CGPoint(x: cx, y: h * 0.91),
            startRadius: 0,
            endRadius:   w * 0.30
        ))

        // ── Small floating ember dots ─────────────────────────────────
        for i in 0..<4 {
            let seed   = Double(i) * 1.37
            let xt     = cx + sin(t * (1.4 + seed * 0.3) + seed) * w * 0.18
            let yt     = h * (0.72 - fmod(t * 0.15 + seed * 0.25, 0.60)) * f1
            let alpha  = 1.0 - fmod(t * 0.15 + seed * 0.25, 0.60) / 0.60
            let dotD   = w * (0.030 + 0.015 * sin(seed))
            let ember  = Path(ellipseIn: CGRect(x: xt - dotD/2, y: yt - dotD/2, width: dotD, height: dotD))
            ctx.fill(ember, with: .color(Color(red: 1, green: 0.75, blue: 0.1, opacity: alpha * 0.8)))
        }
    }

    // A bezier-based flame silhouette
    static func flamePath(cx: CGFloat, baseY: CGFloat,
                          halfW: CGFloat, tipY: CGFloat, wobble: CGFloat) -> Path {
        var p = Path()
        let midY = (baseY + tipY) / 2
        p.move(to: CGPoint(x: cx - halfW, y: baseY))
        p.addCurve(to: CGPoint(x: cx + wobble, y: tipY),
                   control1: CGPoint(x: cx - halfW * 0.6, y: midY),
                   control2: CGPoint(x: cx - halfW * 0.3 + wobble, y: tipY + (midY - tipY) * 0.4))
        p.addCurve(to: CGPoint(x: cx + halfW, y: baseY),
                   control1: CGPoint(x: cx + halfW * 0.3 + wobble, y: tipY + (midY - tipY) * 0.4),
                   control2: CGPoint(x: cx + halfW * 0.6, y: midY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Preview

#Preview {
    HStack(spacing: 24) {
        VStack {
            StarEmojiView(size: 80, isAnimating: true)
            Text("⭐ 动画").font(.caption2)
        }
        VStack {
            StarEmojiView(size: 80, isAnimating: false)
            Text("⭐ 静止").font(.caption2)
        }
        VStack {
            FireEmojiView(size: 80, isAnimating: true)
            Text("🔥 动画").font(.caption2)
        }
        VStack {
            FireEmojiView(size: 80, isAnimating: false)
            Text("🔥 静止").font(.caption2)
        }
    }
    .padding(32)
    .background(.black)
}
