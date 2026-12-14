#if CasePaths && canImport(CasePaths2)
  import CasePaths
  import Parsing
  import XCTest

  final class CaseTests: XCTestCase {
    func testLabeledCase() throws {
      let point = ParsePrint(input: Substring.self, .case(\Shape.Cases.point)) {
        Int.parser()
        ","
        Int.parser()
      }
      XCTAssertEqual(try point.parse("1,2"), .point(x: 1, y: 2))
      XCTAssertEqual(try point.print(.point(x: 3, y: 4)), "3,4")
      XCTAssertThrowsError(try point.print(.mixed(1, name: "one")))
    }

    func testPartiallyLabeledCase() throws {
      let mixed = ParsePrint(input: Substring.self, .case(\Shape.Cases.mixed)) {
        Int.parser()
        ":"
        Rest().map(.string)
      }
      XCTAssertEqual(try mixed.parse("1:one"), .mixed(1, name: "one"))
      XCTAssertEqual(try mixed.print(.mixed(2, name: "two")), "2:two")
    }

    func testLabeledCaseInOneOf() throws {
      let shape = OneOf(input: Substring.self, output: Shape.self) {
        ParsePrint(.case(\.point)) {
          "point:"
          Int.parser()
          ","
          Int.parser()
        }
        ParsePrint(.case(\.unlabeled)) {
          "unlabeled:"
          Int.parser()
          ","
          Int.parser()
        }
        ParsePrint(.case(\.origin)) { "origin" }
      }
      XCTAssertEqual(try shape.parse("point:1,2"), .point(x: 1, y: 2))
      XCTAssertEqual(try shape.parse("unlabeled:3,4"), .unlabeled(3, 4))
      XCTAssertEqual(try shape.parse("origin"), .origin)
      XCTAssertEqual(try shape.print(.point(x: 5, y: 6)), "point:5,6")
    }

    func testNestedLabeledCase() throws {
      let canvas = ParsePrint(input: Substring.self, .case(\Canvas.Cases.shape.point)) {
        Int.parser()
        ","
        Int.parser()
      }
      XCTAssertEqual(try canvas.parse("1,2"), .shape(.point(x: 1, y: 2)))
      XCTAssertEqual(try canvas.print(.shape(.point(x: 3, y: 4))), "3,4")
    }
  }

  @CasePathable
  private enum Shape: Equatable {
    case point(x: Int, y: Int)
    case mixed(Int, name: String)
    case unlabeled(Int, Int)
    case origin
  }

  @CasePathable
  private enum Canvas: Equatable {
    case shape(Shape)
  }
#endif
