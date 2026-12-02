import XCTest

@testable import StoryblokCore

final class WorkTopicTagTests: XCTestCase {
    func testCatalogValuesAreUnique() {
        let values = WorkTopicTag.catalog.map(\.value)
        XCTAssertEqual(Set(values).count, values.count)
    }

    func testCatalogLabelsAreUnique() {
        let labels = WorkTopicTag.catalog.map(\.label)
        XCTAssertEqual(Set(labels).count, labels.count)
    }

    func testFindsATagByItsStoredValue() {
        XCTAssertEqual(WorkTopicTag.named("development")?.label, "Development")
        XCTAssertEqual(WorkTopicTag.named("development")?.group, .discipline)
        XCTAssertNil(WorkTopicTag.named("cobol"))
    }

    func testDropsValuesOutsideTheVocabulary() {
        XCTAssertEqual(
            WorkTopicTag.labels(for: ["development", "cobol", "typescript"]),
            ["Development"]
        )
    }

    func testDeduplicatesRepeatedValues() {
        XCTAssertEqual(WorkTopicTag.labels(for: ["web", "web"]), ["Web"])
    }

    func testOrdersByGroupThenCatalogPosition() {
        XCTAssertEqual(
            WorkTopicTag.labels(for: ["client-work", "ios", "branding", "development"]),
            ["Development", "Branding", "iOS", "Client Work"]
        )
    }

    func testKeepsTheAuthoredCasingOnTheLabel() {
        XCTAssertEqual(
            WorkTopicTag.labels(for: ["ios", "ui-design"]),
            ["UI Design", "iOS"]
        )
    }
}
