import XCTest
@testable import KeyStatsCore

final class KeyboardLayoutTests: XCTestCase {
    private func allIDs(_ layout: KeyboardLayout) -> [String] {
        let r = layout.rows
        return r.number + r.top + r.home + r.bottom
    }

    private func mapping(for layout: KeyboardLayout) -> [Int: String] {
        let codes = KeyboardLayout.physicalKeyCodes
        let r = layout.rows
        var map: [Int: String] = [:]
        for (code, id) in zip(codes.number, r.number) { map[code] = id }
        for (code, id) in zip(codes.top, r.top) { map[code] = id }
        for (code, id) in zip(codes.home, r.home) { map[code] = id }
        for (code, id) in zip(codes.bottom, r.bottom) { map[code] = id }
        return map
    }

    func testEveryLayoutHasSameKeySetAsQwerty() {
        let qwertySet = Set(allIDs(.qwerty))
        for layout in KeyboardLayout.allCases {
            let r = layout.rows
            XCTAssertEqual([r.number.count, r.top.count, r.home.count, r.bottom.count], [13, 12, 11, 10], "\(layout)")
            let ids = allIDs(layout)
            XCTAssertEqual(Set(ids).count, ids.count, "duplicate IDs in \(layout)")
            XCTAssertEqual(Set(ids), qwertySet, "\(layout)")
        }
    }

    func testLabelForSymbolAndLetter() {
        let rows = KeyboardLayout.qwerty.rows
        XCTAssertEqual(rows.label(for: "A"), "A")
        XCTAssertEqual(rows.label(for: ";"), ":\n;")
        XCTAssertEqual(rows.label(for: "1"), "!\n1")
    }

    func testDetectedRowsMatchPresetFromSyntheticMapping() {
        for layout in KeyboardLayout.allCases {
            let map = mapping(for: layout)
            let shifted = layout.rows.shifted
            let detected = KeyboardRows.detected { code, shift in
                guard let id = map[code] else { return nil }
                return shift ? (shifted[id] ?? id) : id.lowercased()
            }
            XCTAssertEqual(detected, layout.rows, "\(layout)")
        }
    }

    func testDetectedHandlesCustomLayoutWithNonAsciiKeys() {
        var map = mapping(for: .qwerty)
        map[18] = "&"; map[19] = "é"; map[0] = "Q"; map[12] = "A"
        let detected = KeyboardRows.detected { code, _ in map[code]?.lowercased() }
        XCTAssertEqual(detected?.number[1], "&")
        XCTAssertEqual(detected?.number[2], "É")
        XCTAssertEqual(detected?.home[0], "Q")
        XCTAssertEqual(detected?.top[0], "A")
    }

    func testDetectedReturnsNilForMissingOrDuplicateKeys() {
        XCTAssertNil(KeyboardRows.detected { _, _ in nil })
        XCTAssertNil(KeyboardRows.detected { _, _ in "a" })
    }
}
