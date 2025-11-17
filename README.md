# Io

[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20macOS%20%7C%20tvOS%20%7C%20watchOS%20%7C%20visionOS-lightgrey.svg)](Package.swift)

A high-performance Swift package providing Keccak hashing functionality with support for both original Keccak and FIPS 202 standard implementations.

## Features

- ✅ **Keccak-256 hashing** - Fast, optimized implementation
- ✅ **FIPS 202 and Original Keccak** - Support for both algorithm variants
- ✅ **Chunked hashing** - Hash large data streams efficiently
- ✅ **Swift-native API** - Clean, type-safe Swift interface
- ✅ **Cross-platform** - Supports iOS, macOS, tvOS, watchOS, and visionOS
- ✅ **Well-tested** - Comprehensive test suite with ethers.js compatibility tests
- ✅ **Optimized** - Built on the XKCP (eXtended Keccak Code Package) with native optimizations

## Requirements

- **Swift**: 6.0 or later
- **Platforms**:
  - iOS 15.0+
  - macOS 13.0+
  - tvOS 15.0+
  - watchOS 8.0+
  - visionOS 1.0+
  - macCatalyst 15.0+

## Installation

### Swift Package Manager

Add Io to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/bespalov-software/Io.git", from: "1.0.0")
]
```

Or add it through Xcode:
1. File → Add Packages...
2. Enter the repository URL
3. Select the version you want to use

## Quick Start

### Basic Usage

Hash a simple message:

```swift
import Io

let message = "hello world"
let data = Array(message.data(using: .utf8)!)

// Hash using original Keccak (default)
let hash = try keccak256(data)
print(hash.map { String(format: "%02x", $0) }.joined())
// Output: 47173285a8d7341e5e972fc677286384f802f8ef42a5ec5f03bbfa254cb01fad

// Hash using FIPS 202 standard
let fipsHash = try keccak256(data, suffix: KeccakSuffixFips202)
```

### Chunked Hashing

For large files or streaming data:

```swift
import Io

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
```

### Using with Hashable Types

Io provides convenient extensions for common types:

```swift
import Io

var hasher = try Keccak256Hasher()

// Hash strings directly
try hasher.combine("Hello, ")
try hasher.combine("world!")

// Hash Data objects
let data = Data([0x12, 0x34, 0x56])
try hasher.combine(data)

// Finalize
let hash = try hasher.finalize()
```

## API Documentation

### Functions

#### `keccak256(_:suffix:)`

Hashes input data using Keccak-256 in a single pass.

```swift
func keccak256(
    _ input: [UInt8],
    suffix: KeccakSuffix = KeccakSuffixKeccak
) throws -> [UInt8]
```

**Parameters:**
- `input`: The input bytes to hash
- `suffix`: Algorithm variant (`KeccakSuffixKeccak` or `KeccakSuffixFips202`), defaults to `KeccakSuffixKeccak`

**Returns:** A 32-byte array containing the hash

**Throws:** `IoError.hashError` if hashing fails

### Types

#### `Keccak256Hasher`

A hasher for incremental Keccak-256 hashing.

```swift
struct Keccak256Hasher {
    init(suffix: KeccakSuffix = KeccakSuffixKeccak) throws
    mutating func combine(bytes: [UInt8]) throws
    mutating func combine(_ value: some Keccak256Hashable) throws
    mutating func finalize() throws -> [UInt8]
}
```

#### `Keccak256Hashable`

Protocol for types that can be hashed incrementally.

```swift
protocol Keccak256Hashable {
    func hash(into: inout Keccak256Hasher) throws
}
```

**Conforming Types:**
- `String`
- `Data`

### Algorithm Variants

- `KeccakSuffixKeccak` (0x01): Original Keccak algorithm
- `KeccakSuffixFips202` (0x06): FIPS 202 standard (SHA-3)

### Error Handling

```swift
enum IoError: Error {
    case hashError
    case hasherInitError
    case hasherCombineError
    case hasherFinalizeError
}
```

## Development

### Prerequisites

- Swift 6.0+
- Xcode 15.0+ (for development)
- Git with submodule support

### Setting Up the Development Environment

1. **Clone the repository:**
   ```bash
   git clone https://github.com/bespalov-software/Io.git
   cd Io
   ```

2. **Initialize submodules:**
   ```bash
   git submodule update --init --recursive
   ```

3. **Update XKCP headers (if needed):**
   ```bash
   make update-headers
   ```

### Development Tools

This project uses the following tools for code quality:

- **SwiftLint** - Linting and style checking
  ```bash
  brew install swiftlint
  swiftlint
  ```

- **SwiftFormat** - Code formatting
  ```bash
  brew install swiftformat
  swiftformat .
  ```

- **pre-commit** - Git hooks for quality checks
  ```bash
  python3 -m venv .venv
  source .venv/bin/activate
  pip install pre-commit
  pre-commit install
  ```

### Building

Build the package:

```bash
swift build
```

Run tests:

```bash
swift test
```

### Code Style

- Follow Swift API Design Guidelines
- Use conventional commits: https://www.conventionalcommits.org/
- Code is automatically formatted with SwiftFormat
- Linting is enforced via SwiftLint

### Updating XKCP Headers

If you need to update the XKCP submodule headers:

```bash
# Update to referenced commit and update headers
make update-xkcp

# Or pull latest from XKCP remote
make pull-xkcp

# Verify header paths are correct
make verify-paths
```

See the [Makefile](Makefile) for more build targets.

## Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Make your changes** following the code style guidelines
4. **Add tests** for new functionality
5. **Run the test suite** (`swift test`)
6. **Commit your changes** using [conventional commits](https://www.conventionalcommits.org/)
7. **Push to your branch** (`git push origin feature/amazing-feature`)
8. **Open a Pull Request**

### Reporting Issues

If you find a bug or have a feature request, please open an issue on GitHub with:
- A clear description of the problem
- Steps to reproduce (for bugs)
- Expected vs. actual behavior
- Swift version and platform information

## License

This project is licensed under the **MIT License**. See [LICENSE](LICENSE) for full terms.

## Acknowledgments

This project is built on top of the [XKCP (eXtended Keccak Code Package)](https://github.com/XKCP/XKCP), which provides the underlying cryptographic implementations. XKCP is released to the public domain under CC0.

## Support

- **Documentation**: Check this README and inline code documentation
- **Issues**: [GitHub Issues](https://github.com/bespalov-software/Io/issues)
- **Professional Support**: Need help with integration, custom development, or have questions? Contact us at [hello@bespalov.software](mailto:hello@bespalov.software) or visit [bespalov.software](https://bespalov.software)
- **Sponsorship**: Interested in sponsoring this project or other services? Reach out via [hello@bespalov.software](mailto:hello@bespalov.software) or visit [bespalov.software](https://bespalov.software)

## Related Projects

- [XKCP](https://github.com/XKCP/XKCP) - The underlying cryptographic library
- [Keccak Team](https://keccak.team/) - Original Keccak algorithm designers

---

**Note**: Remember to initialize git submodules when cloning:
```bash
git submodule update --init --recursive
```
