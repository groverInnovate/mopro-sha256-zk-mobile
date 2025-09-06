# 📱 Mopro SHA-256 ZK Proof Mobile App

> **Zero-Knowledge SHA-256 Proofs on Mobile with Noir + Flutter + Rust Integration**

[![Noir](https://img.shields.io/badge/Noir-1.0.0--beta.8-black)](https://noir-lang.org/)
[![Flutter](https://img.shields.io/badge/Flutter-3.3.4+-blue)](https://flutter.dev/)
[![Rust](https://img.shields.io/badge/Rust-1.89.0-orange)](https://rustup.rs/)
[![Mopro](https://img.shields.io/badge/Mopro-FFI-green)](https://zkmopro.org/)

A Flutter mobile application that demonstrates **SHA-256 zero-knowledge proof generation and verification** on mobile devices. Built with Noir circuits, Rust FFI bindings via Mopro, and cross-platform Flutter UI. Users can input a 64-byte message, generate ZK proofs that the SHA-256 hash matches an expected 32-byte hash, and verify proofs locally on their mobile device.

## 🎯 What This App Does

This mobile application demonstrates **privacy-preserving SHA-256 verification** using zero-knowledge proofs:

1. **Input**: User provides a 64-byte message and expected 32-byte SHA-256 hash
2. **Proof Generation**: App generates a ZK proof that SHA-256(message) = expected_hash **without revealing the message**
3. **Verification**: Proof can be verified locally on the device or potentially on-chain
4. **Privacy**: The original message remains completely private - only the proof that it hashes correctly is shared

### Use Cases
- **Password Verification**: Prove you know a password without revealing it
- **Document Integrity**: Prove a document matches a hash without sharing the document
- **Private Authentication**: Verify identity claims without exposing sensitive data
- **Blockchain Privacy**: Submit proofs to smart contracts while keeping data private

## 🚀 Quick Start

### Prerequisites

Before you begin, ensure you have:

- **Flutter SDK** (>= 3.3.4): [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Rust toolchain** (1.89.0): [Install Rust](https://rustup.rs/)
- **Noir** (1.0.0-beta.8): 
  ```bash
  noirup --version 1.0.0-beta.8
  ```
- **Barretenberg** (1.0.0-nightly.20250723):
  ```bash
  bbup -v 1.0.0-nightly.20250723
  ```
- **Android Studio** (for Android development): [Install Android Studio](https://developer.android.com/studio)
- **Xcode** (for iOS development, macOS only): [Install Xcode](https://developer.apple.com/xcode/)
- **Reown Appkit's Project ID**: [Get yours at cloud.reown.com](https://cloud.reown.com)

### 1. Clone & Setup

```bash
# Clone the repository
git clone https://github.com/your-username/mopro-sha256-zk-mobile
cd mopro-wallet-connect-noir

# Build the Rust library first
cargo build --release

# Install Flutter dependencies
cd flutter
flutter pub get
```

### 2. Build SHA-256 Circuit Assets

```bash
# Navigate to circuits directory
cd circuits

# Compile the SHA-256 circuit
nargo compile

# Execute to generate witness
nargo execute

# Generate proof artifacts with Barretenberg
bb prove --write_vk \
  -b ./target/sha256.json \
  -w ./target/sha256.gz \
  -o ./target \
  --oracle_hash keccak \
  --output_format bytes_and_fields

# Generate Solidity verifier (optional, for on-chain verification)
bb write_solidity_verifier \
  -k ./target/sha256.vk \
  -o ./contracts/Verifier.sol
```

### 3. Run the Mobile App

```bash
# Navigate back to Flutter directory
cd ../flutter

# Run with your Reown Appkit's Project ID
flutter run --dart-define=PROJECT_ID=your_project_id_here

# Or run without wallet connect features
flutter run
```

### 4. Test SHA-256 ZK Proofs

The app demonstrates SHA-256 zero-knowledge proofs:

1. **Launch the app** on your Android device/emulator
2. **Enter a 64-byte message** (e.g., "Hello World! This is a test message for SHA-256 ZK proof demo.")
3. **Enter expected 32-byte SHA-256 hash** (you can compute this externally)
4. **Generate Proof** → The app creates a ZK proof that SHA-256(message) = hash
5. **Verify Proof** → Verify the proof locally without revealing the original message

**That's it!** You've just generated and verified your first mobile SHA-256 ZK proof!

## 🏗️ Project Architecture

### Core Components

This project demonstrates a complete **mobile ZK proof stack** with the following architecture:

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Mobile App                       │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────┐ │
│  │   UI Layer      │  │  Wallet Connect │  │ Proof Widget │ │
│  │   (Dart)        │  │   (Dart)        │  │   (Dart)     │ │
│  └─────────────────┘  └─────────────────┘  └──────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                 Mopro Flutter Plugin                        │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────┐ │
│  │ Kotlin/Swift    │  │   UniFFI        │  │ Native Code  │ │
│  │   Bindings      │  │   Bindings      │  │   Bridge     │ │
│  └─────────────────┘  └─────────────────┘  └──────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Rust FFI Library                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────┐ │
│  │   Mopro-FFI     │  │  Noir Backend   │  │ Barretenberg │ │
│  │   (Rust)        │  │    (Rust)       │  │   (C++)      │ │
│  └─────────────────┘  └─────────────────┘  └──────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Noir SHA-256 Circuit                     │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────┐ │
│  │  Circuit Logic  │  │   SHA-256 Lib   │  │ Constraints  │ │
│  │   (Noir)        │  │    (Noir)       │  │   (R1CS)     │ │
│  └─────────────────┘  └─────────────────┘  └──────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### Key Technologies

- **Noir**: Zero-knowledge circuit language for SHA-256 constraints
- **Barretenberg**: High-performance proving system backend
- **Mopro-FFI**: Rust library providing mobile-optimized ZK proof APIs
- **UniFFI**: Mozilla's tool for generating language bindings from Rust
- **Flutter**: Cross-platform mobile UI framework

## 🔧 Detailed Setup

### SHA-256 Noir Circuit

#### Understanding the SHA-256 Circuit

```rust
// circuits/src/main.nr
use std::sha256;

fn main(msg: [u8; 64], expected: pub [u8; 32]) {
    let hash = sha256(msg);
    assert(hash == expected);
}
```

This circuit:
- Takes a **64-byte private message** as input
- Takes a **32-byte expected SHA-256 hash** as public input  
- Computes SHA-256(message) using Noir's standard library
- Proves that the computed hash equals the expected hash **without revealing the message**
- Enables privacy-preserving verification of data integrity

#### Compiling Your Circuit

```bash
cd circuits

# Compile the SHA-256 circuit
nargo compile

# Generate witness with test data
nargo execute

# Check the output
ls target/
# sha256.json - Compiled circuit bytecode
# sha256.gz - Witness file
```

### Proof Generation & Verification

#### Generate Proofs with Barretenberg

```bash
# Generate proof with verification key for SHA-256 circuit
bb prove --write_vk \
  -b ./target/sha256.json \
  -w ./target/sha256.gz \
  -o ./target \
  --oracle_hash keccak \
  --output_format bytes_and_fields

# Verify proof locally  
bb verify \
  -k ./target/sha256.vk \
  -p ./target/proof \
  --oracle_hash keccak
```

#### Generate Solidity Verifier

```bash
# Create Solidity verifier contract for on-chain verification
bb write_solidity_verifier \
  -k ./target/sha256.vk \
  -o ./contracts/Verifier.sol
```

### Rust FFI Integration

#### Core Rust Functions

The Rust library (`src/lib.rs`) exports two main functions via UniFFI:

```rust
/// Generate SHA-256 ZK proof
#[uniffi::export]
fn prove_sha256(msg: Vec<u8>, expected: Vec<u8>) -> Vec<u8> {
    // Convert byte arrays to circuit inputs
    let msg_strings: Vec<String> = msg.iter().map(|&b| b.to_string()).collect();
    let expected_strings: Vec<String> = expected.iter().map(|&b| b.to_string()).collect();
    
    // Generate proof using mopro-ffi
    mopro_ffi::generate_noir_keccak_proof(
        circuit_path,
        Some(srs_path), 
        circuit_inputs,
        false, // disable_zk
        false  // low_memory_mode
    )
}

/// Verify SHA-256 ZK proof
#[uniffi::export] 
fn verify_sha256(_msg: Vec<u8>, proof: Vec<u8>) -> bool {
    mopro_ffi::verify_noir_keccak_proof(
        circuit_path,
        proof,
        false, // disable_zk
        false  // low_memory_mode
    )
}
```

#### Building Native Libraries

```bash
# Build Rust library for mobile targets
cargo build --release

# For Android (if cross-compiling)
cargo build --release --target aarch64-linux-android
cargo build --release --target armv7-linux-androideabi

# For iOS (if cross-compiling)
cargo build --release --target aarch64-apple-ios
cargo build --release --target x86_64-apple-ios
```

## 📱 Mobile App Architecture

### Project Structure

```
mopro-wallet-connect-noir/
├── circuits/                  # Noir SHA-256 circuit
│   ├── src/main.nr           # SHA-256 circuit logic
│   ├── Nargo.toml            # Circuit configuration
│   └── Prover.toml           # Test inputs
├── src/                      # Rust FFI library
│   └── lib.rs                # UniFFI exports for mobile
├── contracts/                # Solidity verifier
│   └── Verifier.sol          # Generated verifier contract
└── flutter/                  # Flutter mobile app
    ├── lib/
    │   ├── main.dart         # Main app & SHA-256 proof UI
    │   ├── wallet_connect_service.dart  # Wallet integration
    │   └── config.dart       # App configuration
    ├── mopro_flutter_plugin/ # Native Rust bindings
    │   ├── lib/mopro_flutter.dart # Flutter API
    │   ├── ios/              # iOS native code
    │   └── android/          # Android native code
    └── assets/               # SHA-256 circuit artifacts
        ├── sha256.json       # Compiled circuit
        ├── sha256.srs        # Trusted setup
        └── sha256.vk         # Verification key
```

### Key Components

#### SHA-256 Proof Generation Flow
```dart
// Generate SHA-256 ZK proof on mobile
final proof = await _moproFlutterPlugin.proveSha256(
  messageBytes,     // 64-byte private message
  expectedHashBytes // 32-byte expected SHA-256 hash
);
```

#### Proof Verification Flow
```dart
// Verify SHA-256 ZK proof locally
final isValid = await _moproFlutterPlugin.verifySha256(
  messageBytes,     // Original message (not revealed in proof)
  proof            // Generated proof bytes
);
```

#### Wallet Integration (Optional)
```dart
// Connect wallet for on-chain verification
await WalletConnectService.initialize(context);
await WalletConnectService.connect();

// Verify proof on-chain via smart contract
final verified = await contract.call(
  function: verifyFunction,
  params: [proof, [expectedHash]] // Public inputs
);
```

## 🐛 Troubleshooting

### Common Issues

#### 1. Circuit File Not Found Errors
```
Error: No such file or directory (os error 2)
```
**Solution**: Ensure circuit assets are properly copied to device storage:
- Check that `sha256.json`, `sha256.srs`, and `sha256.vk` exist in `flutter/assets/`
- Verify Flutter `pubspec.yaml` includes assets in the `flutter:` section
- Rebuild the app after adding new assets

#### 2. Proof Generation Fails
```
Error: Proof generation failed
```
**Solution**: 
- Verify input data format (64 bytes for message, 32 bytes for expected hash)
- Check that circuit was compiled with correct Noir version (1.0.0-beta.8)
- Ensure Barretenberg version matches (1.0.0-nightly.20250723)

#### 3. UniFFI Binding Errors
```
Error: Unresolved reference in Kotlin
```
**Solution**:
- Regenerate bindings after Rust changes: `cargo build --release`
- Clean Flutter build: `flutter clean && flutter pub get`
- Verify UniFFI exports match function signatures

#### 4. Android Build Issues
```
Error: NDK version mismatch
```
**Solution**: Update `android/app/build.gradle`:
```gradle
android {
    ndkVersion = "27.0.12077973"
    // ...
}
```

### Performance Notes

- **Proof Generation Time**: SHA-256 proofs typically take 10-30 seconds on mobile devices
- **Memory Usage**: Ensure device has sufficient RAM (recommended 4GB+)
- **Battery Impact**: ZK proof generation is computationally intensive

## 📚 Resources

### Documentation
- [Noir Language Guide](https://noir-lang.org/docs) - Learn Noir circuit programming
- [Barretenberg Documentation](https://github.com/AztecProtocol/barretenberg) - Proving system backend
- [Mopro Documentation](https://zkmopro.org/docs) - Mobile ZK proof framework
- [UniFFI Book](https://mozilla.github.io/uniffi-rs/) - Rust-to-mobile bindings
- [Flutter Development](https://docs.flutter.dev/) - Cross-platform mobile development

### Related Projects
- [zkmopro/mopro](https://github.com/zkmopro/mopro) - Main Mopro repository
- [zkmopro/noir-rs](https://github.com/zkmopro/noir-rs) - Noir Rust integration
- [noir-lang/noir](https://github.com/noir-lang/noir) - Noir language repository

### Community & Support

- **Telegram**: [Join zkmopro community](https://t.me/zkmopro) for technical support
- **Discord**: [Noir Language Discord](https://discord.gg/JtqzkdeQ6G) for circuit development help
- **GitHub Issues**: Report bugs and feature requests in respective repositories

---

## 🎉 What's Next?

Now that you have a working SHA-256 ZK proof mobile app, consider exploring:

1. **Custom Circuits**: Implement other hash functions or cryptographic primitives
2. **On-Chain Integration**: Deploy and interact with Solidity verifier contracts  
3. **Advanced UI**: Add proof history, batch verification, or proof sharing features
4. **Performance Optimization**: Implement proof caching or background generation
5. **Multi-Platform**: Extend to iOS with the same Rust backend

**Happy building with zero-knowledge proofs on mobile! 🚀**
