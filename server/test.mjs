// 45 people walk onto one moor; 40 fit, the rest get the next copy. They share monsters, whisper, and form a party.
const U = process.argv[2] || "ws://127.0.0.1:8787", N = 45, wait = (t) => new Promise((r) => setTimeout(r, t));
let bytes = 0, msgs = 0; const P = [];
for (let i = 0; i < N; i++) {
  const ws = new WebSocket(`${U}/zone?area=0&tier=0`), p = { ws, seen: new Map(), asks: [], bin: [], claims: [] }; ws.binaryType = 'arraybuffer'; P.push(p);
  ws.onmessage = (m) => { if (typeof m.data !== 'string') { p.bin.push(new Uint8Array(m.data)); return; } bytes += m.data.length; msgs++; const d = JSON.parse(m.data); if (d.k === "you") p.id = d.id; if (d.k === "all") for (const r of d.a) p.seen.set(r[0], r); if (d.k === "t") { for (const r of d.b) p.seen.set(r[0], r); for (const r of d.m) if (p.seen.has(r[0])) p.seen.get(r[0]).splice(3, 7, ...r.slice(1)); } if (d.k === "bye") p.seen.delete(d.id); if (d.k === "claim") p.claims.push(d); };
  ws.onopen = () => ws.send(JSON.stringify({ k: "hi", n: "Torvald", c: i % 4, w: i % 8, l: 1 + i })); await wait(15);
}
await wait(1500); const t0 = Date.now(), b0 = bytes;
const mv = setInterval(() => P.forEach((p, i) => p.ws.readyState === 1 && p.ws.send(JSON.stringify({ k: "p", x: 25 + Math.sin(Date.now() / 900 + i) * 8, y: 103 + Math.cos(Date.now() / 900 + i) * 8, d: i % 8, a: 1, w: 0, l: 5 }))), 200);
await wait(5000); clearInterval(mv);
const sizes = P.map((p) => p.seen.size); console.log("copies:", [...new Set(sizes)].sort().join(" and "), "people each |", ((bytes - b0) / N / ((Date.now() - t0) / 1000) / 1024).toFixed(1), "KB/s down per player");
const J = (i, o) => P[i].ws.send(JSON.stringify(o)), bin = (i, t, to, ...x) => { const b = new Uint8Array(5 + x.length); b[0] = t; new DataView(b.buffer).setUint32(1, to, true); b.set(x, 5); P[i].ws.send(b); };
J(0, { k: "claim", i: 7 }); await wait(100); J(1, { k: "claim", i: 7 }); await wait(200); console.log("pack 7: first gets it", P[0].claims[0].ok, "| second refused", !P[1].claims[0].ok, "owner", P[1].claims[0].o === P[0].id);
J(0, { k: "count", i: 7, n: 3, free: 1 }); await wait(100); J(1, { k: "claim", i: 7 }); await wait(200); console.log("handed over with 3 left:", P[1].claims[1].ok, P[1].claims[1].n); J(1, { k: "count", i: 7, n: 0 }); await wait(100); J(2, { k: "claim", i: 7 }); await wait(200); console.log("cleared, resting:", !P[2].claims[0].ok, P[2].claims[0].s, "s");
J(3, { k: "p", x: 150, y: 20, d: 0, a: 0, w: 0, l: 5 }); await wait(300); P.forEach((p) => (p.bin = [])); bin(0, 1, 0, 9, 9); bin(0, 2, P[4].id, 5); await wait(300); console.log("near heard:", P.filter((p) => p.bin.length).length, "| far heard:", P[3].bin.length, "| whisper:", P[4].bin.some((b) => b.length === 5 && b[4] === 5));
P[2].ws.send("garbage{{{"); J(2, { k: "hi", n: "<b>x</b>1", c: 99, w: -4, l: 1e9, x: 25, y: 100 }); await wait(500); console.log("bad data cleaned:", JSON.stringify(P[6].seen.get(P[2].id)));
P[5].ws.close(); await wait(500); console.log("left the fire:", !P[6].seen.has(P[5].id));
const q = []; for (let i = 0; i < 5; i++) { const w = new WebSocket(`${U}/party?code=ABC123`); w.binaryType = "arraybuffer"; const o = { w, got: 0, ok: false }; w.onopen = () => (o.ok = true); w.onmessage = () => o.got++; q.push(o); await wait(80); }
await wait(300); q[0].w.send(new Uint8Array([1, 2, 3])); await wait(300); console.log("party seats:", q.map((o) => o.ok).join(), "| heard:", q.map((o) => o.got).join()); process.exit(0);
