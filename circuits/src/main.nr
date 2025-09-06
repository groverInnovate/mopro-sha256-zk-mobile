use dep::sha256::digest;

fn main(msg: [u8; 64], expected: [u8; 32]) {
    let hash = digest(msg);
    assert(hash == expected, "SHA256 mismatch");
}
