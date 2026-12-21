namespace http_redirect;
import std;
import .internal.redirect_url;
struct Plan { url: u8[..4096] = "", verb: u8[..16] = "", send_body: bool = false, credentials: bool = false, hops: i64 = 0 }
inline fn redirect_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid redirect"; } if rc == 2 { return "loop or hop limit"; } if rc == 3 { return "scheme downgrade"; } if rc == 4 { return "body cannot be replayed"; } return "canceled";
}
fn origin(u: const redirect_url::URL&) -> u8[>..] {
    var name = str(""); for c in u.authority { if c > 126 || c == 37 { return str(""); } name.push(if c >= 65 && c <= 90 { c + 32 } else { c }); }
    let port = if u.scheme[..] == "https" { ":443" } else { ":80" };
    if ends_with(name, port) { name.resize(name.len - port.len); }
    return str(u.scheme, "://", name);
}
// Credentials is permission to retain origin-bound headers, never to add them.
inline fn follow_redirect(state: Plan&, code: i64, location: const u8[:], limit: i64, replayable: bool, canceled: bool) -> i64 {
    if canceled { return 5; }
    if code != 301 && code != 302 && code != 303 && code != 307 && code != 308 { return 1; }
    if state.hops < 0 || state.hops >= limit || limit > 100 { return 2; }
    if location.len == 0 || location.len > 4096 || state.verb.len == 0 { return 1; }
    for c in state.verb { if c < 65 || c > 90 { return 1; } }
    let old, ok = redirect_url::parse(state.url); if !ok { return 1; }
    for c in location { if c == 47 || c == 63 || c == 35 { break; } if c == 58 && !starts_with(location, "https://") && !starts_with(location, "http://") { return 1; } }
    let resolved = redirect_url::resolve(state.url, location); let url, fragment, has = split_once(resolved, 35);
    let dest, valid = redirect_url::parse(url); if !valid || url.len > 4096 { return 1; }
    if old.scheme[..] == "https" && dest.scheme[..] == "http" { return 3; }
    let before = origin(old); let after = origin(dest); if before.len == 0 || after.len == 0 { return 1; }
    let rewrite = (code == 303 && state.verb[..] != "HEAD") || ((code == 301 || code == 302) && state.verb[..] == "POST");
    let clear = rewrite || code == 303;
    if state.send_body && !clear && !replayable { return 4; }
    let base, discard, found = split_once(state.url, 35);
    let verb = if rewrite { "GET" } else { state.verb[..] };
    if base == url && verb == state.verb[..] { return 2; }
    var next = Plan { url, verb, state.send_body && !clear, state.credentials && before[..] == after[..], state.hops + 1 };
    state = next; return 0;
}
