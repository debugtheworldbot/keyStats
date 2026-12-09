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
        XCTAssertEqual(KeyboardLayout.label(for: "A"), "A")
        XCTAssertEqual(KeyboardLayout.label(for: ";"), ":\n;")
        XCTAssertEqual(KeyboardLayout.label(for: "1"), "!\n1")
    }

    func testDetectEachLayoutFromSyntheticMapping() {
        for layout in KeyboardLayout.allCases {
            let map = mapping(for: layout)
            XCTAssertEqual(KeyboardLayout.detect(character: { map[$0]?.lowercased() }), layout)
        }
    }

    func testDetectFallsBackToQwertyForUnknown() {
        XCTAssertEqual(KeyboardLayout.detect(character: { _ in "Я" }), .qwerty)
        XCTAssertEqual(KeyboardLayout.detect(character: { _ in nil }), .qwerty)

        var azerty = mapping(for: .qwerty)
        azerty[0] = "Q"; azerty[12] = "A"; azerty[6] = "W"; azerty[13] = "Z"
        XCTAssertEqual(KeyboardLayout.detect(character: { azerty[$0] }), .qwerty)
    }
}
