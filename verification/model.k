import std;
import identity_ldap from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let dir = "uid=alice,ou=eng,dc=k|uid=alice\nuid=bob,ou=ops,dc=k|uid=bob";
    let bases = ["ou=eng,dc=k", "dc=k"];
    let vals = ["alice", "bob", "charlie", "alice*", "a)(b"];
    for bi in 2 {
        for vi in 5 {
            var out = str("keep");
            let r = identity_ldap::find_entry(dir, bases[bi], "uid", vals[vi], out);
            let exp = (vi == 0) || (vi == 1 && bi == 1);
            let post = if exp {
                r.rc == 0 && r.matched == 1 && out[..] != "keep"
            } else {
                r.rc != 0 && out[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
