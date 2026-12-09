import Foundation

/// Letter/punctuation arrangements for the keyboard heatmap.
/// Key counts are keyed by the character the active macOS layout produces,
/// so a layout is only a different placement of the same character IDs.
enum KeyboardLayout: String, CaseIterable {
    case qwerty, colemak, colemakDH, dvorak, workman

    var displayName: String {
        switch self {
        case .qwerty: return "QWERTY"
        case .colemak: return "Colemak"
        case .colemakDH: return "Colemak-DH"
        case .dvorak: return "Dvorak"
        case .workman: return "Workman"
        }
    }

    private static let qwertyNumber = ["`", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "="]

    var rows: (number: [String], top: [String], home: [String], bottom: [String]) {
        func split(_ s: String) -> [String] { s.split(separator: " ").map(String.init) }
        switch self {
        case .qwerty:
            return (Self.qwertyNumber, split("Q W E R T Y U I O P [ ]"), split("A S D F G H J K L ; '"), split("Z X C V B N M , . /"))
        case .colemak:
            return (Self.qwertyNumber, split("Q W F P G J L U Y ; [ ]"), split("A R S T D H N E I O '"), split("Z X C V B K M , . /"))
        case .colemakDH:
            return (Self.qwertyNumber, split("Q W F P B J L U Y ; [ ]"), split("A R S T G M N E I O '"), split("X C D V Z K H , . /"))
        case .workman:
            return (Self.qwertyNumber, split("Q D R W B J F U P ; [ ]"), split("A S H T G Y N E O I '"), split("Z X M C V K L , . /"))
        case .dvorak:
            return (split("` 1 2 3 4 5 6 7 8 9 0 [ ]"), split("' , . P Y F G C R L / ="), split("A O E U I D H T N S -"), split("; Q J K X B M W V Z"))
        }
    }

    /// ANSI virtual key codes in QWERTY order, parallel to `rows`.
    static let physicalKeyCodes: (number: [Int], top: [Int], home: [Int], bottom: [Int]) = (
        [50, 18, 19, 20, 21, 23, 22, 26, 28, 25, 29, 27, 24],
        [12, 13, 14, 15, 17, 16, 32, 34, 31, 35, 33, 30],
        [0, 1, 2, 3, 5, 4, 38, 40, 37, 41, 39],
        [6, 7, 8, 9, 11, 45, 46, 43, 47, 44]
    )

    private static let shifted: [String: String] = [
        "`": "~", "1": "!", "2": "@", "3": "#", "4": "$", "5": "%", "6": "^", "7": "&", "8": "*", "9": "(", "0": ")",
        "-": "_", "=": "+", "[": "{", "]": "}", ";": ":", "'": "\"", ",": "<", ".": ">", "/": "?"
    ]

    /// Key legend: letters as-is, symbols/digits as "<shifted>\n<id>".
    static func label(for id: String) -> String {
        guard let shift = shifted[id] else { return id }
        return "\(shift)\n\(id)"
    }

    /// Picks the layout whose positions best match the characters the active input source
    /// produces for each physical key. Falls back to QWERTY when nothing matches well.
    static func detect(character: (Int) -> String?) -> KeyboardLayout {
        let codes = physicalKeyCodes
        let allCodes = codes.number + codes.top + codes.home + codes.bottom
        let observed = allCodes.map { character($0)?.uppercased() }
        var best: (layout: KeyboardLayout, score: Int) = (.qwerty, -1)
        for layout in allCases {
            let r = layout.rows
            let expected = r.number + r.top + r.home + r.bottom
            let score = zip(observed, expected).filter { $0 == $1 }.count
            if score > best.score { best = (layout, score) }
        }
        return best.score * 5 >= allCodes.count * 4 ? best.layout : .qwerty
    }
}
