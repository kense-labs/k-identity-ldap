namespace identity_ldap_core;
import std;

fn safe_filter_value(v: const u8[:]) -> bool {
    if v.len == 0 || v.len > 64 { return false; }
    for i in v.len {
        let c = v[i];
        // Reject LDAP filter metacharacters: * ( ) \ NUL
        if c == 42 || c == 40 || c == 41 || c == 92 || c == 0 { return false; }
    }
    return true;
}

fn ends_with(s: const u8[:], suf: const u8[:]) -> bool {
    if suf.len > s.len { return false; }
    let off = s.len - suf.len;
    for i in suf.len { if s[off + i] != suf[i] { return false; } }
    return true;
}
