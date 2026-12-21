namespace redirect_url;

import std;

struct URL { scheme: u8[..8], authority: u8[..255], path: u8[..2048], suffix: u8[..1024] }
inline fn clean(s: const u8[:]) -> bool {
    for c in s { if c <= 32 || c == 127 || c == 92 { return false; } } return true;
}
inline fn endpath(s: const u8[:]) -> i64 { for i in s.len { if s[i] == '?' || s[i] == '#' { return i; } } return s.len; }
fn parse(s: const u8[:]) -> URL, bool {
    let empty = URL { "", "", "", "" }; let scheme, t, ok = split_once(s, "://");
    if !ok || !clean(s) || (scheme != "http" && scheme != "https") { return empty, false; }
    let n = endpath(t); let auth, rest, slash = split_once(t[..n], '/');
    if auth.len == 0 || auth.len > 255 || contains(auth, '@') || t.len - n > 1024 { return empty, false; }
    var tail = auth;
    if auth[0] == '[' { let pos = find(auth, "]"); if pos < 2 { return empty, false; } tail = auth[pos + 1..]; if tail.len > 0 && tail[0] != ':' { return empty, false; } }
    else if auth[0] == ':' { return empty, false; }
    let host, port, has = split_once(tail, ':');
    if has {
        if port.len == 0 || port.len > 5 { return empty, false; }
        var n = 0; for c in port { if !ascii::is_digit(c) { return empty, false; } n = n * 10 + (c - '0'); }
        if n == 0 || n > 65535 { return empty, false; }
    }
    let path = t[auth.len..n]; if path.len > 2048 { return empty, false; }
    return URL { scheme, auth, path, t[n..] }, true;
}
inline fn render(u: URL&) -> u8[>..] { return str(u.scheme, "://", u.authority, u.path, u.suffix); }
fn resolve(base: const u8[:], ref: const u8[:]) -> u8[>..] {
    let b, ok = parse(base); if !ok || !clean(ref) { return str(""); }
    if starts_with(ref, "http://") || starts_with(ref, "https://") { let target, good = parse(ref); if good { return render(target); } return str(""); }
    if starts_with(ref, "//") { let dest, good = parse(str(b.scheme, ":", ref)); if good { return render(dest); } return str(""); }
    if ref.len == 0 { let s, f, h = split_once(base, '#'); return str(s); }
    if ref[0] == '#' { let s, f, h = split_once(base, '#'); return str(s, ref); }
    let origin = str(b.scheme, "://", b.authority);
    if ref[0] == '?' { return str(origin, b.path, ref); }
    var cut = b.path.len; while cut > 0 && b.path[cut - 1] != '/' { cut -= 1; }
    let n = endpath(ref);
    var combined: u8[>..] = []; if ref[0] != '/' { if cut == 0 { combined.push('/'); } else { combined.append(b.path[..cut]); } }
    combined.append(ref[..n]);
    var parts: const u8[:][>..<] = []; for seg in split(combined[1..], '/') {
        if seg == ".." { if parts.len > 0 { parts.resize(parts.len - 1); } } else if seg != "." { parts.push(seg); }
    }
    var out = str(origin, "/"); for i in parts.len { if i > 0 { out.push('/'); } out.append(parts[i]); }
    if (ends_with(combined, "/.") || ends_with(combined, "/..")) && parts.len > 0 { out.push('/'); }
    out.append(ref[n..]); return out;
}
