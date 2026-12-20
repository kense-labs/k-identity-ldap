import std;
import identity_ldap from "..";

fn main() {
    let dir = "uid=alice,ou=eng,dc=k,dc=io|uid=alice\nuid=bob,ou=sales,dc=k,dc=io|uid=bob";
    // 01: match alice under ou=eng
    var dn: u8[>..] = [];
    let r = identity_ldap::find_entry(dir, "ou=eng,dc=k,dc=io", "uid", "alice", dn);
    assert(r.ok && r.matched == 1 && dn[..] == "uid=alice,ou=eng,dc=k,dc=io");

    // 02: diagnostics for wildcard/paren injection and missing entry
    var keep = str("keep");
    let e1 = identity_ldap::find_entry(dir, "dc=k,dc=io", "uid", "alice)(uid=*", keep);
    assert(!e1.ok && e1.rc == 2 && identity_ldap::ldap_diagnostic(e1.rc) == "unsafe_ldap_filter_injection" && keep[..] == "keep");
    let e2 = identity_ldap::find_entry(dir, "ou=eng,dc=k,dc=io", "uid", "bob", keep);
    assert(!e2.ok && e2.rc == 3 && identity_ldap::ldap_diagnostic(e2.rc) == "entry_not_found");

    // 03: match bob under root base_dn
    let r2 = identity_ldap::find_entry(dir, "dc=k,dc=io", "uid", "bob", dn);
    assert(r2.ok && dn[..] == "uid=bob,ou=sales,dc=k,dc=io");
    // diagnostic coverage
    assert(identity_ldap::ldap_diagnostic(0) == "ok");
    assert(identity_ldap::ldap_diagnostic(1) == "invalid_base_dn_or_attr");
    assert(identity_ldap::ldap_diagnostic(2) == "unsafe_ldap_filter_injection");
    assert(identity_ldap::ldap_diagnostic(3) == "entry_not_found");
    assert(identity_ldap::ldap_diagnostic(99) == "unknown_ldap_error");
    assert(identity_ldap::ldap_diagnostic(-1) == "unknown_ldap_error");
    // edge coverage
    let e0 = identity_ldap::find_entry(dir, "", "uid", "alice", keep);
    assert(!e0.ok && e0.rc == 1 && identity_ldap::ldap_diagnostic(e0.rc) == "invalid_base_dn_or_attr");
    print("E2E OK");
}
