import XCTest
@testable import RateFinder

final class RateFinderTests: XCTestCase {
    func testOriginalRefundFormulaIsPreserved() throws {
        let result = try XCTUnwrap(
            LoanCalculation.calculate(
                loan: 1_000,
                term: 10,
                rate: 1,
                now: Date(timeIntervalSince1970: 0)
            )
        )

        XCTAssertEqual(result.refund, 21_000, accuracy: 0.001)
        XCTAssertEqual(result.commission, 20_000, accuracy: 0.001)
        XCTAssertEqual(result.payment, 2_100, accuracy: 0.001)
    }

    func testNegativeInputIsRejected() {
        XCTAssertNil(LoanCalculation.calculate(loan: -1, term: 10, rate: 1))
    }
}
