import Testing
@testable import Io

@Test func example() async throws {
    // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    exampleCIO()
    try exampleIo()

    exampleChunkedCIO()
    try exampleChunkedIo()
}
