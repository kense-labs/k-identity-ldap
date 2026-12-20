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
    print("E2E OK");
}
