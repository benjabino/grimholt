// Grimholt's shared world. Two kinds of room:
//   /zone?area=0&tier=0[&room=3]  one copy of an open area: everyone in it sees everyone, and fights the same monsters
//   /party?code=XXXXXX            two to four friends; everything one says the others hear
// The phones run the monsters: whoever wakes a pack keeps it, and this server decides who that is.
const SOFT = 40, HARD = 50, PARTY_MAX = 4, TICK = 200, NEAR = 30, REST = 110000;
const num = (v, lo, hi) => Math.max(lo, Math.min(hi, Number(v) || 0));
const word = (v, n) => String(v ?? "").replace(/[^A-Za-z ]/g, "").slice(0, n);

export default {
  async fetch(req, env) {
    const u = new URL(req.url);
    if (u.pathname === "/") return new Response("The fire is lit.");
    if (req.headers.get("Upgrade") !== "websocket") return new Response("Bring a websocket.", { status: 426 });
    if (u.pathname === "/zone") {
      const base = `zone:${num(u.searchParams.get("area"), 0, 9) | 0}:${num(u.searchParams.get("tier"), 0, 99) | 0}`;
      const go = (i, held) => env.ZONE.get(env.ZONE.idFromName(`${base}:${i}`)).fetch(new Request(`https://z/?room=${i}&held=${held}`, req));
      // friends go where their leader is; everyone else fills the busiest copy first, so nobody walks an empty moor
      const want = u.searchParams.get("room");
      if (want !== null) { const r = await go(num(want, 0, 99) | 0, 1); if (r.status !== 409) return r; }
      for (let i = 0; i < 100; i++) { const r = await go(i, 0); if (r.status !== 409) return r; }
      return new Response("Every road is full.", { status: 503 });
    }
    if (u.pathname === "/party") {
      const code = (u.searchParams.get("code") || "").toUpperCase();
      if (!/^[A-Z0-9]{6,12}$/.test(code)) return new Response("Bad code.", { status: 400 });
      return env.PARTY.get(env.PARTY.idFromName(code)).fetch(req);
    }
    return new Response("Nothing here.", { status: 404 });
  },
};

export class Zone {
  constructor() { this.all = new Map(); this.packs = new Map(); this.timer = null; }
  async fetch(req) {
    const u = new URL(req.url), cap = u.searchParams.get("held") === "1" ? HARD : SOFT;
    if (this.all.size >= cap) return new Response("full", { status: 409 });
    const [client, ws] = Object.values(new WebSocketPair());
    ws.binaryType = "arraybuffer"; ws.accept();
    let id = 1; while (this.all.has(id)) id++; // small numbers, reused
    const p = { id, ws, x: 0, y: 0, d: 0, a: 0, n: "", c: 0, w: 0, l: 1, e: 0, on: false, dirty: true, fresh: true, budget: 60, asked: 0 };
    this.all.set(id, p);
    const gone = () => {
      if (this.all.get(id) !== p) return;
      this.all.delete(id); this.say({ k: "bye", id });
      for (const s of this.packs.values()) if (s.o === id) s.o = 0;
      if (!this.all.size && this.timer) { clearInterval(this.timer); this.timer = null; }
    };
    ws.addEventListener("message", (m) => { try { typeof m.data === "string" ? this.hear(p, m.data) : this.carry(p, m.data); } catch { /* nonsense is ignored */ } });
    ws.addEventListener("close", gone); ws.addEventListener("error", gone);
    this.tell(p, { k: "you", id, room: Number(u.searchParams.get("room")) | 0 });
    if (!this.timer) this.timer = setInterval(() => this.tick(), TICK);
    return new Response(null, { status: 101, webSocket: client });
  }
  hear(p, data) {
    if (data.length > 300 || p.budget-- <= 0) return;
    const m = JSON.parse(data);
    if (m.k === "p") { p.x = num(m.x, 0, 200); p.y = num(m.y, 0, 200); p.d = num(m.d, 0, 7) | 0; p.a = num(m.a, 0, 3) | 0; p.w = num(m.w, 0, 7) | 0; p.l = num(m.l, 1, 999) | 0; p.dirty = true; }
    else if (m.k === "hi") { p.n = word(m.n, 12); p.g = word(m.g, 20); p.c = num(m.c, 0, 3) | 0; p.w = num(m.w, 0, 7) | 0; p.l = num(m.l, 1, 999) | 0; p.x = num(m.x, 0, 200); p.y = num(m.y, 0, 200); p.on = p.fresh = true; }
    else if (m.k === "emote") { p.e = num(m.e, 1, 6) | 0; p.dirty = true; }
    else if (m.k === "claim") { // may I wake pack i?
      const i = num(m.i, 0, 500) | 0, t = Date.now(), s = this.packs.get(i) || { o: 0, n: -1, until: 0 };
      const ok = t >= s.until && (!s.o || s.o === p.id || !this.all.has(s.o));
      if (ok) { if (s.until) { s.until = 0; s.n = -1; } s.o = p.id; this.packs.set(i, s); }
      this.tell(p, { k: "claim", i, ok, n: s.n, o: s.o, s: Math.max(0, Math.ceil((s.until - t) / 1000)) });
    }
    else if (m.k === "count") { // n of pack i still stand; let go of it if asked
      const s = this.packs.get(num(m.i, 0, 500) | 0); if (!s || s.o !== p.id) return;
      s.n = num(m.n, 0, 60) | 0; if (s.n === 0) { s.o = 0; s.until = Date.now() + REST; } else if (m.free) s.o = 0;
    }
  }
  carry(p, buf) { // [1 = everyone near me, 2 = one person][u32 who][payload the phones understand]
    const b = new Uint8Array(buf); if (b.length < 6 || b.length > 24576 || p.budget-- <= 0) return;
    const to = new DataView(buf).getUint32(1, true), o = new Uint8Array(b.length - 1); new DataView(o.buffer).setUint32(0, p.id, true); o.set(b.subarray(5), 4);
    if (b[0] === 2) { const q = this.all.get(to); if (q && q.on) this.send(q, o); return; }
    for (const q of this.all.values()) if (q !== p && q.on && Math.abs(q.x - p.x) < NEAR && Math.abs(q.y - p.y) < NEAR) this.send(q, o);
  }
  tick() {
    const row = (p) => [p.id, +p.x.toFixed(2), +p.y.toFixed(2), p.d, p.a, p.w, p.l, p.e], who = (p) => [p.id, p.n, p.c, ...row(p).slice(1), p.g || ""];
    const list = [...this.all.values()].filter((p) => p.on), moved = list.filter((p) => p.dirty && !p.fresh).map(row), born = list.filter((p) => p.fresh).map(who), full = born.length ? list.map(who) : null;
    for (const p of list) {
      if (p.fresh) this.tell(p, { k: "all", a: full });
      else if (moved.length || born.length) this.tell(p, { k: "t", m: moved, b: born });
    }
    for (const p of this.all.values()) { p.budget = Math.min(60, p.budget + 12); if (p.on) { p.dirty = p.fresh = false; p.e = 0; } }
  }
  send(p, d) { try { p.ws.send(d); } catch { /* the close event tidies up */ } }
  tell(p, o) { this.send(p, JSON.stringify(o)); }
  say(o) { for (const p of this.all.values()) this.tell(p, o); }
}

export class Party {
  constructor() { this.all = new Set(); }
  async fetch() {
    if (this.all.size >= PARTY_MAX) return new Response("This party is full.", { status: 409 });
    const [client, ws] = Object.values(new WebSocketPair());
    ws.binaryType = "arraybuffer"; ws.accept(); this.all.add(ws);
    ws.addEventListener("message", (m) => {
      const size = typeof m.data === "string" ? m.data.length : m.data.byteLength;
      if (size > 65536) return;
      for (const o of this.all) if (o !== ws) try { o.send(m.data); } catch { this.all.delete(o); }
    });
    const gone = () => this.all.delete(ws);
    ws.addEventListener("close", gone); ws.addEventListener("error", gone);
    return new Response(null, { status: 101, webSocket: client });
  }
}
