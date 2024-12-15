import CIo
import Foundation
import Io

// delimiter: specifies the algorithm version: 0x06 = FIPS202; 0x01 = original Keccak
func exampleCIO(delimiter: UInt8 = 0x01) {
    // input message
    let inputStr = "The random message to hash"
    let cString = Array(inputStr.data(using: .utf8)!)

    let outputByteLen = 32
    var output = [UInt8](repeating: 0, count: outputByteLen)

    let result = KeccakWidth1600_Sponge(
        1088,
        512,
        cString,
        cString.count,
        delimiter,
        &output,
        256 / 8
    )

    guard result == 0 else {
        fatalError("SHA3_256 failed")
    }

    print(hexadec(data: output))
}

func exampleIo() throws {
    let inputStr = "The random message to hash"
    let hash = try keccak256(Array(inputStr.data(using: .utf8)!))
    print(hexadec(data: hash))
}

// delimiter: speicifes the algorithm version: 0x06 = FIPS202; 0x01 = Original Keccak
func exampleChunkedCIO(delimiter: UInt8 = 0x01) {
    let inputChunksCount = 4
    let inputChunks = [
        "Hello, ",
        "this is ",
        "my custom ",
        "message!",
    ]
    let inputChunksCStrings = inputChunks.map { Array($0.data(using: .utf8)!) }

    var hashInstance = Keccak_HashInstance()
    var result: HashReturn

    // initialize the hash instance
    result = Keccak_HashInitialize(&hashInstance, 1088, 512, 256, delimiter)

    guard result == KECCAK_SUCCESS else {
        fatalError("Keccak_HashInitialize_SHA3_256 failed")
    }

    for chunkIndex in 0 ..< inputChunksCount {
        result = Keccak_HashUpdate(
            &hashInstance,
            inputChunksCStrings[chunkIndex],
            inputChunksCStrings[chunkIndex].count * 8
        )
        guard result == KECCAK_SUCCESS else {
            fatalError("Keccak_HashUpdate failed")
        }
    }

    let outputByteLen = 32
    var output = [UInt8](repeating: 0, count: outputByteLen)

    result = Keccak_HashFinal(&hashInstance, &output)

    guard result == KECCAK_SUCCESS else {
        fatalError("Keccak_HashFinal failed")
    }

    print(hexadec(data: output))
}

func exampleChunkedIo() throws {
    let inputChunks = [
        "Hello, ",
        "this is ",
        "my custom ",
        "message!",
    ]
    var hasher = try Keccak256Hasher()
    for chunk in inputChunks {
        try hasher.combine(chunk)
    }
    let hash = try hasher.finalize()
    print(hexadec(data: hash))
}

func hexadec(data: [UInt8]) -> String {
    "0x" + data.map {
        String(format: "%02x", $0)
    }.joined()
}
