import CIo
import Foundation

public enum IoError: Error {
    case hashError
    case hasherInitError
    case hasherCombineError
    case hasherFinalizeError
}

public enum KeccakVersion: UInt8 {
    // Original Keccak
    case keccak = 0x01
    // FIPS 202 standard
    case fips202 = 0x06
}

/// Hashes the input using the SHA3-256 Keccak algorithm.
///
/// The hashing is done in single pass, in-memory. For chunked hashing, use
/// Keccak256Hasher and Keccak256Hashable.
///
/// - Parameters:
///   - input: The input bytes to hash. Must be a valid array of bytes.
///   - version: The version of the Keccak algorithm to use. Defaults to
/// .keccak.
/// - Returns: A 32-byte array containing the SHA3-256 hash of the input.
/// - Throws: IoError.hashError if the hashing operation fails.
/// - Guarantees:
///   - Always return exactly 32 bytes when successful
///   - Produce the same output for the same input
///   - Follow the FIPS 202 standard for SHA3-256 or Original Keccak (depending
/// on the `version`
///   - Preserve the input array unchanged
public func keccak256(
    _ input: [UInt8],
    version: KeccakVersion = .keccak
) throws -> [UInt8] {
    var output = [UInt8](repeating: 0, count: 32)
    let result = KeccakWidth1600_Sponge(
        1088,
        512,
        input,
        input.count,
        version.rawValue,
        &output,
        256 / 8
    )
    guard result == 0 else {
        throw IoError.hashError
    }
    return output
}

/// A hasher for the SHA3-256 Keccak algorithm.
///
/// Provides a way to hash data in chunks. For example, useful for hashing large
/// files.
public struct Keccak256Hasher {
    /// The internal hasher instance.
    private var instance: Keccak_HashInstance

    /// Initializes the hasher.
    ///
    /// - Throws: IoError.hasherInitError if the hasher initialization fails.
    public init(version: KeccakVersion = .keccak) throws {
        instance = Keccak_HashInstance()
        let result = Keccak_HashInitialize(
            &instance,
            1088,
            512,
            256,
            version.rawValue
        )
        guard result == KECCAK_SUCCESS else {
            throw IoError.hasherInitError
        }
    }

    /// Combines the given bytes into the hasher.
    ///
    /// - Parameters:
    ///   - bytes: The bytes to combine into the hasher.
    /// - Throws: IoError.hasherCombineError if the combination fails.
    public mutating func combine(bytes: [UInt8]) throws {
        let result = Keccak_HashUpdate(&instance, bytes, bytes.count * 8)
        guard result == KECCAK_SUCCESS else {
            throw IoError.hasherCombineError
        }
    }

    /// Combines the given value into the hasher.
    ///
    /// - Parameters:
    ///   - value: The value to combine into the hasher.
    /// - Throws: IoError.hasherCombineError if the combination fails.
    public mutating func combine(_ value: some Keccak256Hashable) throws {
        try value.hash(into: &self)
    }

    /// Finalizes the hasher and returns the resulting hash.
    ///
    /// - Returns: A 32-byte array containing the SHA3-256 hash of the combined
    /// data.
    /// - Throws: IoError.hasherFinalizeError if the finalization fails.
    public mutating func finalize() throws -> [UInt8] {
        var output = [UInt8](repeating: 0, count: 32)
        let result = Keccak_HashFinal(&instance, &output)
        guard result == KECCAK_SUCCESS else {
            throw IoError.hasherFinalizeError
        }
        return output
    }
}

/// A type that can be hashed using the Keccak256Hasher.
public protocol Keccak256Hashable {
    /// Hashes the value into the given hasher.
    ///
    /// - Parameters:
    ///   - into: The hasher to hash the value into.
    /// - Throws: IoError.hashError if the hashing operation fails.
    func hash(into: inout Keccak256Hasher) throws
}

extension String: Keccak256Hashable {
    public func hash(into: inout Keccak256Hasher) throws {
        try into.combine(data(using: .utf8)!)
    }
}

extension Data: Keccak256Hashable {
    public func hash(into: inout Keccak256Hasher) throws {
        try into.combine(bytes: Array(self))
    }
}
