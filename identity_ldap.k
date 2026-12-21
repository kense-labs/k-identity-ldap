namespace identity_ldap;
import std;
import .internal.identity_ldap_core;

struct LdapSearchResult {
    ok:      bool = false,
    rc:      i64  = 0,
    matched: i64  = 0,
}

inline fn ldap_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_base_dn_or_attr"; }
    if rc == 2 { return "unsafe_ldap_filter_injection"; }
    if rc == 3 { return "entry_not_found"; }
    return "unknown_ldap_error";
}

// Directory lines: "dn|attr=val"
fn find_entry(
    directory: const u8[:],
    base_dn:   const u8[:],
    attr:      const u8[:],
    val:       const u8[:],
    dn_out:    u8[>..]&,
) -> LdapSearchResult {
    if base_dn.len == 0 || attr.len == 0 {
        return LdapSearchResult { ok: false, rc: 1, .. };
    }
    if !identity_ldap_core::safe_filter_value(val) {
        return LdapSearchResult { ok: false, rc: 2, .. };
    }
    var want_kv: u8[>..] = [];
    want_kv.append(attr);
    want_kv.push(61);
    want_kv.append(val);

    var found:   i64 = 0;
    var first_s: i64 = 0;
    var first_e: i64 = 0;
    var start:   i64 = 0;
    for i in 0..directory.len + 1 {
        if i == directory.len || directory[i] == 10 {
            if i > start {
                let line = directory[start..i];
                var bar: i64 = -1;
                for j in line.len { if line[j] == 124 { bar = j; break; } }
                if bar > 0 && bar + 1 < line.len {
                    let dn = line[..bar];
                    let kv = line[bar + 1..];
                    if identity_ldap_core::ends_with(dn, base_dn) && kv == want_kv[..] {
                        if found == 0 {
                            first_s = start;
                            first_e = start + bar;
                        }
                        found += 1;
                    }
                }
            }
            start = i + 1;
        }
    }
    if found == 0 {
        return LdapSearchResult { ok: false, rc: 3, .. };
    }
    dn_out.clear();
    dn_out.append(identity_ldap_core::_k_sub(directory[..], first_s, first_e));
    return LdapSearchResult { ok: true, rc: 0, matched: found };
}
