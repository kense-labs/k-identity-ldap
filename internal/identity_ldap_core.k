namespace identity_ldap_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn safe_filter_value(v: const u8[:]) -> bool {
    if v.len == 0 || v.len > 64 { return false; }
    for i in v.len {
        let c = v[i];
        // Reject LDAP filter metacharacters: * ( ) \ NUL
        if c == 42 || c == 40 || c == 41 || c == 92 || c == 0 { return false; }
    }
    return true;
}

inline fn ends_with(s: const u8[:], suf: const u8[:]) -> bool {
    if suf.len > s.len { return false; }
    let off = s.len - suf.len;
    for i in suf.len { if _k_at(s[..], off + i) != _k_at(suf[..], i) { return false; } }
    return true;
}
