import Foundation
@testable import Io
import Testing

@Test
func example() async throws {
    // Write your test here and use APIs like `#expect(...)` to check expected
    // conditions.
    exampleCIO()
    try exampleIo()

    exampleChunkedCIO()
    try exampleChunkedIo()
}

@Test
func keccak2Bytes() async throws {
    let input: [UInt8] = [0x12, 0x34]
    let expected =
        "0x56570de287d73cd1cb6092bb8fdee6173974955fdef345ae579ee9f475ea7432"
    let output = try keccak256(input)
    let outputHex = hexadec(data: output)
    #expect(outputHex == expected)
}

@Test
func keccakEmpty() async throws {
    let input: [UInt8] = []
    let expected =
        "0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470"
    let output = try keccak256(input)
    let outputHex = hexadec(data: output)
    #expect(outputHex == expected)
}

@Test
func keccakHelloWorld() async throws {
    let inputString = "hello world"
    let input = Array(inputString.data(using: .utf8)!)
    let expected =
        "0x47173285a8d7341e5e972fc677286384f802f8ef42a5ec5f03bbfa254cb01fad"
    let output = try keccak256(input)
    let outputHex = hexadec(data: output)
    #expect(outputHex == expected)
}

struct EthersJsTestCase: Codable {
    let data: String
    let keccak256: String
    let sha256: String
    let sha512: String
}

@Test
func testEthersJsTestCases() async throws {
    let url = Bundle.module.url(forResource: "hashes", withExtension: "json")!
    let testCases = try JSONDecoder().decode(
        [EthersJsTestCase].self,
        from: Data(contentsOf: url)
    )
    for testCase in testCases {
        let input = data(fromHex: testCase.data)
        let output = try keccak256(Array(input))
        let outputHex = hexadec(data: output)
        #expect(outputHex == testCase.keccak256)
    }
}

@Test
func testDataFromHex() async throws {
    let hex = "0x1234"
    let data = data(fromHex: hex)
    #expect(data == Data([0x12, 0x34]))
}

@Test
func testHexadec() async throws {
    let data: [UInt8] = [0x00, 0x12, 0x34]
    let hex = hexadec(data: data)
    #expect(hex == "0x001234")
}

func data(fromHex hex: String) -> Data {
    let hex = hex.dropFirst(2)
    var result = Data()
    for byteIndex in stride(from: 0, to: hex.count, by: 2) {
        let byteString =
            hex[hex.index(hex.startIndex, offsetBy: byteIndex) ..< hex.index(
                hex.startIndex,
                offsetBy: byteIndex + 2
            )]
        let byte = UInt8(byteString, radix: 16)!
        result.append(byte)
    }
    return result
}
