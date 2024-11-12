//
//  File.swift
//  Io
//
//  Created by Dmitrii Bespalov on 12.11.24.
//

import Foundation
import CIo

func exampleIO() {
    // input message
    let inputStr = "The random message to hash"
    let cString = inputStr.cString(using: .utf8)!
    
    let outputByteLen = 32;
    var output = [UInt8](repeating: 0, count: outputByteLen)

    let result = SHA3_256(&output, cString, cString.count);

    guard result == 0 else {
        fatalError("SHA3_256 failed")
    }

    print(hexadec(data: output))
}

func exampleChunkedIO() {
    let inputChunksCount = 4;
    let inputChunks = [
        "Hello, ",
        "this is ",
        "my custom ",
        "message!"
    ]
    var inputChunksCStrings = inputChunks.map { $0.cString(using: .utf8)! }

    var hi = Keccak_HashInstance()
    var result: HashReturn

    // initialize the hash instance
    result = Keccak_HashInitialize(&hi, 1088,  512, 256, 0x06)

    guard result == KECCAK_SUCCESS else {
        fatalError("Keccak_HashInitialize_SHA3_256 failed")
    }

    for i in 0..<inputChunksCount {
        result = Keccak_HashUpdate(&hi, inputChunksCStrings[i], inputChunksCStrings[i].count * 8)
        guard result == KECCAK_SUCCESS else {
            fatalError("Keccak_HashUpdate failed")
        }
    }

    let outputByteLen = 32
    var output = [UInt8](repeating: 0, count: outputByteLen)

    result = Keccak_HashFinal(&hi, &output)

    guard result == KECCAK_SUCCESS else {
        fatalError("Keccak_HashFinal failed")
    }

    print(hexadec(data: output))
}

func hexadec(data: [UInt8]) -> String {
    "0x" + data.map {
        String($0, radix: 16, uppercase: true)
    }.joined()
}
