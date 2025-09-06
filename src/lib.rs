// Here we're calling a macro exported with Uniffi. This macro will
// write some functions and bind them to FFI type.
// These functions include:
// - `generate_noir_proof`
// - `verify_noir_proof`
use mopro_ffi;

mopro_ffi::app!();

/// SHA-256 proof generation function
#[uniffi::export]
fn prove_sha256(msg: Vec<u8>, expected: Vec<u8>) -> Vec<u8> {
    // Convert inputs to strings for the circuit
    let msg_strings: Vec<String> = msg.iter().map(|&b| b.to_string()).collect();
    let expected_strings: Vec<String> = expected.iter().map(|&b| b.to_string()).collect();
    
    // Combine all inputs for the circuit
    let mut circuit_inputs = msg_strings;
    circuit_inputs.extend(expected_strings);
    
    // Use hardcoded paths that match where Kotlin copies the files
    let circuit_path = "/data/user/0/com.example.mopro_flutter_example/files/sha256.json".to_string();
    let srs_path = "/data/user/0/com.example.mopro_flutter_example/files/sha256.srs".to_string();
    
    eprintln!("DEBUG: Using circuit_path: {}", circuit_path);
    eprintln!("DEBUG: Using srs_path: {}", srs_path);
    eprintln!("DEBUG: Circuit file exists: {}", std::path::Path::new(&circuit_path).exists());
    eprintln!("DEBUG: SRS file exists: {}", std::path::Path::new(&srs_path).exists());
    
    match mopro_ffi::generate_noir_keccak_proof(
        circuit_path,
        Some(srs_path),
        circuit_inputs,
        false, // disable_zk
        false  // low_memory_mode
    ) {
        Ok(proof) => proof,
        Err(e) => {
            eprintln!("DEBUG: Proof generation error: {:?}", e);
            vec![] // Return empty on error
        }
    }
}

/// SHA-256 proof verification function
#[uniffi::export]
fn verify_sha256(_msg: Vec<u8>, proof: Vec<u8>) -> bool {
    let circuit_path = "/data/user/0/com.example.mopro_flutter_example/files/sha256.json".to_string();
    
    eprintln!("DEBUG: Verifying with circuit_path: {}", circuit_path);
    eprintln!("DEBUG: Circuit file exists: {}", std::path::Path::new(&circuit_path).exists());
    
    mopro_ffi::verify_noir_keccak_proof(
        circuit_path,
        proof,
        false, // disable_zk
        false  // low_memory_mode
    )
}
