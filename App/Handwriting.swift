import SwiftUI

// MARK: - Geometry primitives

enum PathSegment {
    case line(CGPoint, CGPoint)
    case quad(CGPoint, CGPoint, CGPoint)

    var startPoint: CGPoint {
        switch self {
        case .line(let a, _): return a
        case .quad(let a, _, _): return a
        }
    }

    var endPoint: CGPoint {
        switch self {
        case .line(_, let p): return p
        case .quad(_, _, let p): return p
        }
    }
}

struct HandStroke {
    var segments: [PathSegment]
    var length: CGFloat
}

extension Path {
    mutating func addSegment(_ segment: PathSegment) {
        switch segment {
        case .line(_, let p): addLine(to: p)
        case .quad(_, let c, let p): addQuadCurve(to: p, control: c)
        }
    }
}

// MARK: - Models

struct HandWordModel: Identifiable {
    let id = UUID()
    let word: String
    let language: String
    let strokes: [HandStroke]
    let path: Path
    let width: CGFloat
    let height: CGFloat
    let totalLength: CGFloat

    init(word: String, language: String, strokes: [HandStroke], width: CGFloat, height: CGFloat) {
        self.word = word
        self.language = language
        self.strokes = strokes
        self.width = width
        self.height = height
        self.totalLength = strokes.reduce(0) { $0 + $1.length }

        var built = Path()
        for stroke in strokes {
            guard let first = stroke.segments.first else { continue }
            built.move(to: first.startPoint)
            for segment in stroke.segments {
                built.addSegment(segment)
            }
            built.closeSubpath()
            built.move(to: .zero)
        }
        self.path = built
    }
}

// MARK: - Contours from bundled font outlines

final class ContourLibrary {
    static let shared = ContourLibrary()

    struct RawFont: Decodable {
        let asc: Int
        let desc: Int
        let words: [RawWord]
    }

    struct RawWord: Decodable {
        let word: String
        let width: Double
        let subpaths: [RawSub]
    }

    struct RawSub: Decodable {
        let length: Double
        let cmds: [[Double]]
    }

    private var built: [String: [HandWordModel]] = [:]

    init() {
        guard let url = Bundle.main.url(forResource: "contours_en", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: RawFont].self, from: data)
        else { return }

        for (key, raw) in decoded {
            let height = CGFloat(abs(raw.asc) + abs(raw.desc))
            built[key] = raw.words.map { word in
                let strokes = word.subpaths.map { sub -> HandStroke in
                    var segments: [PathSegment] = []
                    var current = CGPoint.zero
                    for cmd in sub.cmds {
                        let isMove = cmd.count == 3
                        if isMove {
                            current = CGPoint(x: cmd[1], y: cmd[2])
                        } else if cmd.count >= 5 {
                            let c = CGPoint(x: cmd[1], y: cmd[2])
                            let p = CGPoint(x: cmd[3], y: cmd[4])
                            segments.append(.quad(current, c, p))
                            current = p
                        }
                    }
                    let length = segments.reduce(0) { $0 + segmentLength(of: $1) }
                    return HandStroke(segments: segments, length: length)
                }
                return HandWordModel(
                    word: word.word,
                    language: "",
                    strokes: strokes,
                    width: CGFloat(word.width),
                    height: height
                )
            }
        }
    }

    private func segmentLength(of segment: PathSegment) -> CGFloat {
        switch segment {
        case .line(let a, let b):
            return hypot(b.x - a.x, b.y - a.y)
        case .quad(let a, let c, let b):
            return hypot(c.x - a.x, c.y - a.y) + hypot(b.x - c.x, b.y - c.y)
        }
    }

    func words() -> [HandWordModel] { built["en"] ?? [] }
    func word(_ text: String) -> HandWordModel? { words().first { $0.word == text } }
}

// MARK: - Language list

enum HandWords {
    static let languages: [(String, String)] = [
        ("Hello", "АНГЛИЙСКИЙ"),
        ("Bonjour", "ФРАНЦУЗСКИЙ"),
        ("Ciao", "ИТАЛЬЯНСКИЙ"),
        ("Hola", "ИСПАНСКИЙ"),
        ("Hallo", "НЕМЕЦКИЙ"),
        ("Café", "ПОРТУГАЛЬСКИЙ"),
        ("Hej", "ШВЕДСКИЙ"),
        ("Ahoj", "ЧЕШСКИЙ"),
        ("Merhaba", "ТУРЕЦКИЙ"),
        ("Thanks", "СПАСИБО"),
        ("Love", "ЛЮБОВЬ"),
        ("Peace", "МИР"),
        ("Sky", "НЕБО")
    ]

    static var all: [HandWordModel] {
        let base = ContourLibrary.shared.words()
        return base.enumerated().map { index, model in
            HandWordModel(
                word: model.word,
                language: languages.first(where: { $0.0 == model.word })?.1 ?? "",
                strokes: model.strokes,
                width: model.width,
                height: model.height
            )
        }
    }
}

// MARK: - Palettes

enum HandPalette: String, CaseIterable, Identifiable {
    case sunset, ocean, neon, candy, mono

    var id: String { rawValue }

    var name: String {
        switch self {
        case .sunset: return "Р—Р°РєР°С‚"
        case .ocean: return "РћРєРµР°РЅ"
        case .neon: return "РќРµРѕРЅ"
        case .candy: return "РљР°СЂР°РјРµР»СЊ"
        case .mono: return "РњРѕРЅРѕ"
        }
    }

    var colors: [Color] {
        switch self {
        case .sunset:
            return [
                Color(red: 0.09, green: 0.47, blue: 0.70),
                Color(red: 0.16, green: 0.83, blue: 0.66),
                Color(red: 0.99, green: 0.86, blue: 0.13),
                Color(red: 0.99, green: 0.66, blue: 0.22),
                Color(red: 0.97, green: 0.38, blue: 0.30),
                Color(red: 0.85, green: 0.33, blue: 0.55),
                Color(red: 0.55, green: 0.38, blue: 0.75),
                Color(red: 0.33, green: 0.58, blue: 0.86)
            ]
        case .ocean:
            return [.cyan, .teal, .blue, .indigo, .purple]
        case .neon:
            return [.pink, .purple, .blue, .mint, .yellow]
        case .candy:
            return [.pink, .orange, .yellow, .green, .cyan]
        case .mono:
            return [.white, Color(white: 0.72), .white, Color(white: 0.84)]
        }
    }

    var gradient: LinearGradient {
        LinearGradient(
            stops: colors.enumerated().map { index, color in
                .init(color: color, location: Double(index) / Double(max(colors.count - 1, 1)))
            },
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

// MARK: - Renderer

struct HandWritingView: View {
    let word: HandWordModel
    var progress: CGFloat
    var palette: HandPalette
    var showPen: Bool = true

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / max(word.width, 1), geo.size.height / max(word.height, 1)) * 0.86
            let ox = (geo.size.width - word.width * scale) / 2
            let oy = (geo.size.height - word.height * scale) / 2
            let transform = CGAffineTransform(translationX: ox, y: oy).scaledBy(x: scale, y: scale)
            let glyph = word.path.applying(transform)
            let reveal = max(0.001, min(1, progress))
            let strokeWidth = max(0.6, 1.2 * scale)

            ZStack {
                // Glow behind the lettering (liquid reflection)
                glyph
                    .fill(palette.gradient)
                    .blur(radius: 26)
                    .opacity(0.65)

                // Sugar glass body
                glyph
                    .fill(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.55),
                                .white.opacity(0.18),
                                .black.opacity(0.18),
                                .white.opacity(0.30)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Colour layer slightly darker so glass reads on top
                glyph
                    .fill(palette.gradient)
                    .opacity(0.82)
                    .blendMode(.multiply)

                // Specular streak across the letters
                glyph
                    .fill(
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.75), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .blendMode(.plusLighter)
                    .opacity(0.55)

                // Crisp outline: glass edge
                glyph
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.85), .white.opacity(0.25)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: strokeWidth
                    )
            }
            .mask(alignment: .leading) {
                GeometryReader { maskGeo in
                    LinearGradient(
                        stops: [
                            .init(color: .white, location: 0),
                            .init(color: .white, location: 0.88),
                            .init(color: .white.opacity(0.25), location: 1)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: max(2, maskGeo.size.width * reveal * 1.02))
                }
            }
            .overlay {
                if showPen && progress > 0.01 && progress < 0.995 {
                    GeometryReader { penGeo in
                        let x = penGeo.size.width * min(reveal, 1)
                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.35))
                                .frame(width: 60, height: 60)
                                .blur(radius: 20)
                            Circle()
                                .fill(.white)
                                .frame(width: 9, height: 9)
                                .blur(radius: 2.5)
                        }
                        .position(x: x, y: penGeo.size.height * 0.58)
                    }
                    .allowsHitTesting(false)
                }
            }
        }
    }
}