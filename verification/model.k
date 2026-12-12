import std;
import http_redirect from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let codes = [301, 302, 303, 307, 308, 304]; let methods = ["GET", "POST", "PUT", "HEAD"]; let refs = ["/x", "https://b/x", "http://a/x", "bad\n"];
    var n = 0; for c in 6 { for m in 4 { for j in 4 { for replay in 2 { for cancel in 2 {
        let body = m == 1 || m == 2; var s = http_redirect::Plan { "https://a/base", methods[m], body, true, 0 };
        let rc = http_redirect::follow_redirect(s, codes[c], refs[j], 5, replay == 1, cancel == 1);
        let keep = (m == 1 && c >= 3) || (m == 2 && c != 2);
        let ok = cancel == 0 && c != 5 && j < 2 && (!keep || replay == 1);
        let post = if ok { s.hops == 1 && s.credentials == (j == 0) && s.send_body == keep && s.verb[..] == (if body && !keep { "GET" } else { methods[m] }) && s.url[..] == (if j == 0 { "https://a/x" } else { "https://b/x" }) } else { s.hops == 0 && s.credentials && s.verb[..] == methods[m] && s.url[..] == "https://a/base" && s.send_body == body };
        law(n, ok, rc == 0, post); n += 1;
    } } } } }
}
