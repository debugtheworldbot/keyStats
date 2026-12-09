import Foundation

/// The four rows of keys the heatmap draws, as character IDs, plus the shifted legend for each.
struct KeyboardRows: Equatable {
    var number: [String]
    var top: [String]
    var home: [String]
    var bottom: [String]
    var shifted: [String: String]

    /// Key legend: the key itself, or "<shifted>\n<id>" when Shift produces a different character.
    func label(for id: String) -> String {
        guard let shift = shifted[id], shift != id else { return id }
        return "\(shift)\n\(id)"
    }

    /// Builds the rows from what the active input source produces for each physical key
    /// (`character(keyCode, shift)`). Returns nil if any key has no character or IDs collide,
    /// so callers can fall back to a preset.
    static func detected(character: (_ keyCode: Int, _ shift: Bool) -> String?) -> KeyboardRows? {
        var shifted: [String: String] = [:]
        func ids(_ codes: [Int]) -> [String]? {
            var result: [String] = []
            for code in codes {
                guard let base = character(code, false).map(singleCharacterKeyID), !base.isEmpty else { return nil }
                result.append(base)
                if let shift = character(code, true).map(singleCharacterKeyID), shift != base { shifted[base] = shift }
            }
            return result
        }
        let codes = KeyboardLayout.physicalKeyCodes
        guard let number = ids(codes.number), let top = ids(codes.top),
              let home = ids(codes.home), let bottom = ids(codes.bottom) else { return nil }
        let all = number + top + home + bottom
        guard Set(all).count == all.count else { return nil }
        return KeyboardRows(number: number, top: top, home: home, bottom: bottom, shifted: shifted)
    }
}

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

    var rows: KeyboardRows {
        let r = presetRows
        return KeyboardRows(number: r.0, top: r.1, home: r.2, bottom: r.3, shifted: Self.shifted)
    }

    private var presetRows: ([String], [String], [String], [String]) {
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
}
