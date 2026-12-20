import std;
import http_redirect from "..";
fn main() {
    var s = http_redirect::Plan { "https://Registry.test/a/b", "POST", true, true, 0 };
    assert(http_redirect::follow_redirect(s, 302, "../blob?next=https://cdn.test/file#part", 4, false, false) == 0);
    assert(s.url[..] == "https://Registry.test/blob?next=https://cdn.test/file" && s.verb[..] == "GET" && !s.send_body && s.credentials);
    assert(http_redirect::follow_redirect(s, 307, "https://registry.test:443/t", 4, true, false) == 0 && s.credentials);
    assert(http_redirect::follow_redirect(s, 307, "//cdn.test/archive", 4, true, false) == 0 && !s.credentials);
    assert(http_redirect::follow_redirect(s, 307, "#tag", 4, true, false) == 2 && s.hops == 3);
    assert(http_redirect::follow_redirect(s, 307, "https://registry.test/back", 4, true, false) == 0 && !s.credentials);
    assert(http_redirect::follow_redirect(s, 307, "/more", 4, true, false) == 2 && s.hops == 4);
    assert(http_redirect::follow_redirect(s, 307, "https://:80/x", 5, true, false) != 0);
    print("E2E OK");
}
