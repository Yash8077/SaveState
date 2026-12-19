import { useEffect, useRef, useState, type CSSProperties } from "react";
import { Link, createFileRoute } from "@tanstack/react-router";
import { wrap2026 as D, wrapArt, WRAP_SLIDES } from "@/lib/wrap/year-2026";
import "@/styles/wrap.css";

export const Route = createFileRoute("/wrap")({
  component: WrapPage,
});

const PALETTES = [
  { id: "ps", label: "PlayStation", background: "linear-gradient(135deg,#1535b5,#4fd8ff)" },
  { id: "172", label: "Teal", background: "hsl(172 70% 55%)" },
  { id: "265", label: "Violet", background: "hsl(265 70% 62%)" },
  { id: "25", label: "Amber", background: "hsl(25 80% 58%)" },
  { id: "340", label: "Rose", background: "hsl(340 70% 62%)" },
] as const;

const reduceMotion = () => typeof window !== "undefined" && matchMedia("(prefers-reduced-motion: reduce)").matches;
const coarse = () => typeof window !== "undefined" && (matchMedia("(pointer: coarse)").matches || navigator.maxTouchPoints > 0);

function Cover({ id, title, className = "" }: { id: string; title: string; className?: string }) {
  const src = wrapArt(id);
  if (!src) {
    return (
      <div className={`poster ${className}`} role="img" aria-label={title}>
        <b>007</b>
        <span>First Light</span>
      </div>
    );
  }
  return (
    <div className={`po ${className}`}>
      <img src={src} alt={title} />
    </div>
  );
}

function Count({ value, on, className = "" }: { value: number; on: boolean; className?: string }) {
  const [n, setN] = useState(reduceMotion() ? value : 0);
  useEffect(() => {
    if (!on) return;
    if (reduceMotion()) {
      setN(value);
      return;
    }
    const t0 = performance.now();
    let frame = 0;
    const step = (now: number) => {
      const p = Math.min(1, (now - t0) / 1200);
      setN(Math.round(value * (1 - (1 - p) ** 3)));
      if (p < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
    return () => cancelAnimationFrame(frame);
  }, [on, value]);
  return <span className={className}>{n.toLocaleString("en-US")}</span>;
}

function paletteStyle(id: string): CSSProperties | undefined {
  if (id === "ps") return undefined;
  const h = Number(id);
  const c = (offset: number, s: number, l: number) => `hsl(${(h + offset) % 360} ${s}% ${l}%)`;
  return {
    ["--a1" as string]: c(0, 72, 70),
    ["--a2" as string]: c(55, 68, 72),
    ["--a3" as string]: c(115, 62, 66),
    ["--cb" as string]: c(0, 62, 28),
  };
}

export function WrapPage() {
  const scroller = useRef<HTMLElement>(null);
  const [index, setIndex] = useState(0);
  const [seen, setSeen] = useState<Set<number>>(() => new Set([0]));
  const [palette, setPalette] = useState("ps");
  const [open, setOpen] = useState<number | null>(null);
  const [square, setSquare] = useState(false);
  const [hint, setHint] = useState(true);
  const [toast, setToast] = useState("");
  const maxWeek = Math.max(...D.weekdays.map((d) => d.hours));
  const second = D.top[1].hours;

  const go = (i: number) => {
    const next = Math.max(0, Math.min(WRAP_SLIDES - 1, i));
    const root = scroller.current;
    const slide = root?.children[next] as HTMLElement | undefined;
    slide?.scrollIntoView({ block: "start", behavior: reduceMotion() ? "auto" : "smooth" });
    setHint(false);
  };

  useEffect(() => {
    const root = scroller.current;
    if (!root) return;
    const onScroll = () => {
      const i = Math.round(root.scrollTop / root.clientHeight);
      if (i < 0 || i >= WRAP_SLIDES) return;
      setIndex(i);
      setSeen((prev) => (prev.has(i) ? prev : new Set(prev).add(i)));
      if (root.scrollTop > 8) setHint(false);
    };
    root.addEventListener("scroll", onScroll, { passive: true });
    return () => root.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (open != null) {
        if (e.key === "Escape") setOpen(null);
        return;
      }
      const el = document.activeElement;
      if ((e.key === " " || e.code === "Space") && el instanceof HTMLButtonElement) return;
      if (el?.closest(".car, .hl, .list")) {
        if (e.key === "ArrowLeft" || e.key === "ArrowRight") return;
      }
      if (["ArrowDown", "ArrowRight", "PageDown"].includes(e.key) || e.key === " ") {
        e.preventDefault();
        go(index + 1);
      } else if (["ArrowUp", "ArrowLeft", "PageUp"].includes(e.key)) {
        e.preventDefault();
        go(index - 1);
      } else if (e.key === "Home") {
        e.preventDefault();
        go(0);
      } else if (e.key === "End") {
        e.preventDefault();
        go(WRAP_SLIDES - 1);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [index, open]);

  const saveCard = () => {
    const w = square ? 1080 : 1080;
    const h = square ? 1080 : 1920;
    const canvas = document.createElement("canvas");
    canvas.width = w;
    canvas.height = h;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
    ctx.fillStyle = "#07122a";
    ctx.fillRect(0, 0, w, h);
    ctx.fillStyle = "#4fd8ff";
    ctx.font = "800 42px Outfit, sans-serif";
    ctx.fillText("SAVESTATE · 2026", 72, 140);
    ctx.fillStyle = "#9aa3b8";
    ctx.font = "600 36px Inter, sans-serif";
    ctx.fillText("HOURS PLAYED", 72, h * 0.42);
    ctx.fillStyle = "#b8f53c";
    ctx.font = "800 180px Outfit, sans-serif";
    ctx.fillText(String(D.hours), 72, h * 0.42 + 180);
    ctx.fillStyle = "#f4f6fb";
    ctx.font = "700 40px Inter, sans-serif";
    ctx.fillText(`${D.days} days · ${D.streak}-day streak · ${D.games} games`, 72, h - 220);
    ctx.fillText(`${D.tiers.platinum} platinum · ${D.tiers.gold} gold · ${D.tiers.silver} silver · ${D.tiers.bronze} bronze`, 72, h - 150);
    const a = document.createElement("a");
    a.href = canvas.toDataURL("image/png");
    a.download = square ? "savestate-2026-square.png" : "savestate-2026-story.png";
    a.click();
    setToast("Saved the card.");
    window.setTimeout(() => setToast(""), 1800);
  };

  const seenAt = (i: number) => seen.has(i);
  const lead = D.top[0];
  const detail = open == null ? null : D.top[open];

  return (
    <div className="wrap-root" style={paletteStyle(palette)}>
      <div className="wrap-top">
        <Link to="/stats">SaveState</Link>
        <div className="dock" role="group" aria-label="Palette">
          {PALETTES.map((p) => (
            <button
              key={p.id}
              type="button"
              aria-label={p.label}
              aria-pressed={palette === p.id}
              style={{ background: p.background }}
              onClick={() => setPalette(p.id)}
            />
          ))}
        </div>
        <span>
          {index + 1} / {WRAP_SLIDES}
        </span>
      </div>
      <nav className="segs" aria-label="Progress">
        {Array.from({ length: WRAP_SLIDES }, (_, i) => (
          <button key={i} type="button" aria-label={`Slide ${i + 1}`} data-state={i === index ? "on" : i < index ? "past" : ""} onClick={() => go(i)}>
            <i />
          </button>
        ))}
      </nav>
      <nav className="rail" aria-label="Slides">
        {Array.from({ length: WRAP_SLIDES }, (_, i) => (
          <button key={i} type="button" aria-label={`Slide ${i + 1}`} aria-pressed={i === index} onClick={() => go(i)}>
            <i />
          </button>
        ))}
      </nav>
      <main
        className="scroller"
        ref={scroller}
        tabIndex={0}
        aria-label="2026 Wrap-Up"
      >
        <section className={`slide blue ${seenAt(0) ? "seen" : ""}`} aria-label="Intro">
          <div className="wrap two">
            <div className="stack">
              <span className="chip rv" style={{ ["--i" as string]: 0, width: "max-content" }}>SAVESTATE · 2026</span>
              <h1 className="big rv" style={{ ["--i" as string]: 1 }}>
                2026
                <br />
                Wrap-up<span className="c1 blink">_</span>
              </h1>
              <p className="mu rv" style={{ ["--i" as string]: 2, color: "#d7e2ff" }}>
                {D.name} · {D.games} games · {D.hours} hours
              </p>
            </div>
            <div className="fan rv" style={{ ["--i" as string]: 2 }}>
              {["astro", "gow", "unc", "spid"].map((key) => (
                <Cover key={key} id={key} title={D.top.find((g) => g.key === key)?.title ?? key} />
              ))}
            </div>
          </div>
          <p className="hint" hidden={!hint}>{coarse() ? "Swipe up to start" : "Scroll or press the arrow key"}</p>
        </section>

        <section className={`slide gl ${seenAt(1) ? "seen" : ""}`} aria-label="Games played">
          <div className="wrap two">
            <div className="fan rv">
              {["gow", "unc", "astro"].map((key) => (
                <Cover key={key} id={key} title={D.top.find((g) => g.key === key)?.title ?? key} />
              ))}
            </div>
            <div className="stack">
              <h2 className="h">Looking back</h2>
              <p className="mu">You played</p>
              <div className="num u"><Count value={D.games} on={seenAt(1)} /></div>
              <p className="big" style={{ fontSize: "clamp(24px, 4vw, 44px)" }}>games in 2026</p>
              <div className="chips">
                <span className="chip">{D.days} days played</span>
                <span className="chip">{D.streak}-day best streak</span>
              </div>
            </div>
          </div>
        </section>

        <section className={`slide ${seenAt(2) ? "seen" : ""}`} aria-label="Most played">
          <div className="wrap">
            <h2 className="h rv">Your most-played games</h2>
            <div className="wrap two" style={{ alignItems: "stretch" }}>
              <div className="card hero-card rv" style={{ ["--i" as string]: 1 }}>
                <Cover id="unc" title={lead.title} />
                <div className="row">
                  <span className="nm">1 · {lead.title}</span>
                  <b className="c2">{lead.hours}h</b>
                </div>
              </div>
              <div className="list">
                {D.top.slice(1).map((game, i) => (
                  <div key={game.key} className="li card rv" style={{ ["--i" as string]: i + 2 }}>
                    <Cover id={game.key} title={game.title} />
                    <div>
                      <div className="nm">{i + 2} · {game.title}</div>
                      <div className="bar" aria-hidden="true"><i style={{ ["--w" as string]: `${Math.round((game.hours / second) * 100)}%` }} /></div>
                    </div>
                    <b>{game.hours}h</b>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </section>

        <section className={`slide ${seenAt(3) ? "seen" : ""}`} aria-label="Top games in detail">
          <div className="wrap">
            <h2 className="h rv">Your top games in detail</h2>
            <div className="car rv" style={{ ["--i" as string]: 1 }} tabIndex={0} role="region" aria-label="Top games">
              {D.top.slice(0, 4).map((game, i) => (
                <button key={game.key} className="gc" type="button" onClick={() => setOpen(i)} aria-label={`${game.title} details`}>
                  <Cover id={game.key} title={game.title} />
                  <div style={{ display: "flex", gap: 12, alignItems: "center", marginTop: 12 }}>
                    <div className="ring" style={{ ["--p" as string]: game.pct }}><span>{game.pct}%</span></div>
                    <div>
                      <div className="nm">{game.title}</div>
                      <div className="mu">{game.hours}h · {game.sessions} sessions</div>
                    </div>
                  </div>
                </button>
              ))}
            </div>
            <p className="mu rv" style={{ ["--i" as string]: 2 }}>Tap a card for hours, sessions and trophies.</p>
          </div>
        </section>

        <section className={`slide ${seenAt(4) ? "seen" : ""}`} aria-label="Genres">
          <div className="wrap two">
            <div className="stack">
              <h2 className="h">Your top genres</h2>
              <div className="card genre-hero rv">
                <img src={wrapArt("unc") ?? ""} alt="" />
                <div className="copy">
                  <small className="mu" style={{ fontWeight: 800, letterSpacing: ".08em", color: "#fff" }}>SIGNATURE GENRE</small>
                  <div className="big u" style={{ fontSize: "clamp(34px, 6vw, 64px)" }}>{D.genres[0].name}</div>
                  <p className="mu">{D.genres[0].pct}% of your 2026 sessions, led by Uncharted.</p>
                </div>
              </div>
            </div>
            <div className="card rv" style={{ ["--i" as string]: 2, display: "grid", gap: 14 }}>
              {D.genres.map((genre, i) => (
                <div key={genre.name}>
                  <div className="row"><b>{genre.name}</b><b>{genre.pct}%</b></div>
                  <div className="bar" aria-hidden="true">
                    <i style={{ ["--w" as string]: `${Math.min(100, Math.round(genre.pct * 2.4))}%`, background: ["var(--a1)", "var(--a3)", "var(--a2)", "var(--a1)"][i] }} />
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        <section className={`slide gl ${seenAt(5) ? "seen" : ""}`} aria-label="Hours">
          <div className="wrap two">
            <img className="ps5 rv" src={wrapArt("ps5") ?? ""} alt="PlayStation 5 and DualSense" />
            <div className="stack">
              <h2 className="h">Where your year happened</h2>
              <p className="mu">Across {D.games} games you logged</p>
              <div className="num c2"><Count value={D.hours} on={seenAt(5)} /></div>
              <p className="big" style={{ fontSize: "clamp(22px, 3.6vw, 40px)" }}>hours on PS5</p>
              <div className="chips"><span className="chip">Averaging <b className="u">{D.avg}h</b> every active day</span></div>
            </div>
          </div>
        </section>

        <section className={`slide ${seenAt(6) ? "seen" : ""}`} aria-label="Months">
          <div className="wrap">
            <h2 className="h rv">Every month had its own story</h2>
            <div className="car months rv" style={{ ["--i" as string]: 1 }} tabIndex={0} role="region" aria-label="August to December">
              {D.months.map((month) => (
                <article key={month.month} className="mc">
                  <Cover id={month.art} title={month.top} />
                  <div className="in2">
                    <b className="u" style={{ textTransform: "uppercase", letterSpacing: ".06em", fontSize: 13 }}>{month.month}</b>
                    <div className="nm">Top game · {month.top} ({month.topHours}h)</div>
                    <div className="row"><span>Total hours</span><b>{month.hours}h</b></div>
                    <div className="row"><span>Games played</span><b>{month.games}</b></div>
                  </div>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className={`slide ${seenAt(7) ? "seen" : ""}`} aria-label="Rhythm">
          <div className="wrap two">
            <div className="stack">
              <h2 className="h rv">Your rhythm</h2>
              <div className="wk rv" style={{ ["--i" as string]: 1 }}>
                {D.weekdays.map((day) => (
                  <div key={day.day} className={day.hours === maxWeek ? "hot" : ""}>
                    <small>{day.hours}h</small>
                    <i style={{ ["--h" as string]: `${Math.round((day.hours / maxWeek) * 100)}%` }} />
                    <span>{day.day}</span>
                  </div>
                ))}
              </div>
            </div>
            <div className="stats rv" style={{ ["--i" as string]: 2 }}>
              <div className="card"><small>Busiest weekday</small><b>{D.rhythm.busiestWeekday}</b><span>{D.rhythm.busiestHours}h · {D.rhythm.busiestPct}%</span></div>
              <div className="card"><small>Biggest single day</small><b>{D.rhythm.biggestDay} · {D.rhythm.biggestHours}h</b><span>{D.rhythm.biggestGame}</span></div>
              <div className="card"><small>Most returned to</small><b>{D.rhythm.returned}</b><span>{D.rhythm.returnedDays} days</span></div>
              <div className="card"><small>Busiest month</small><b>{D.rhythm.busiestMonth}</b><span>{D.rhythm.busiestMonthHours}h · {D.rhythm.busiestMonthGame}</span></div>
            </div>
          </div>
        </section>

        <section className={`slide gl ${seenAt(8) ? "seen" : ""}`} aria-label="Trophies">
          <div className="wrap">
            <h2 className="h rv">Trophies happened</h2>
            <div className="tro rv" style={{ ["--i" as string]: 1 }}>
              <div className="pl">
                <img src={wrapArt("platinum") ?? ""} alt="" />
                <b className="c1"><Count value={D.tiers.platinum} on={seenAt(8)} /></b>
                <span>Platinum</span>
              </div>
              <div>
                <img src={wrapArt("gold") ?? ""} alt="" />
                <b style={{ color: "#ffd76a" }}><Count value={D.tiers.gold} on={seenAt(8)} /></b>
                <span>Gold</span>
              </div>
              <div>
                <img src={wrapArt("silver") ?? ""} alt="" />
                <b style={{ color: "#dfe5ee" }}><Count value={D.tiers.silver} on={seenAt(8)} /></b>
                <span>Silver</span>
              </div>
              <div>
                <img src={wrapArt("bronze") ?? ""} alt="" />
                <b style={{ color: "#e6a47e" }}><Count value={D.tiers.bronze} on={seenAt(8)} /></b>
                <span>Bronze</span>
              </div>
            </div>
            <p className="mu rv" style={{ ["--i" as string]: 2 }}>Every tier counts toward your <b className="u">{D.trophies}</b> tracked trophies.</p>
          </div>
        </section>

        <section className={`slide ${seenAt(9) ? "seen" : ""}`} aria-label="Trophy highlights">
          <div className="wrap">
            <h2 className="h rv">Trophies worth remembering</h2>
            <div className="hl" tabIndex={0} role="region" aria-label="Highlights">
              {D.highlights.map((item, i) => (
                <article key={item.title} className="hc rv" style={{ ["--i" as string]: i + 1 }}>
                  <div className="shot">
                    <Cover id={item.art} title={item.title} />
                    <img className="cup" src={wrapArt(item.tier) ?? ""} alt={`${item.tier} trophy`} />
                  </div>
                  <div className="in2">
                    <div className="nm">{item.title}</div>
                    <div className="mu">{item.detail}</div>
                  </div>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className={`slide blue ${seenAt(10) ? "seen" : ""}`} aria-label="Share">
          <div className="wrap two">
            <div className={`share rv ${square ? "sq" : ""}`}>
              <img className="bgi" src={wrapArt("unc") ?? ""} alt="" />
              <b style={{ font: "800 13px var(--f)" }}>SAVESTATE · 2026</b>
              <div>
                <small style={{ opacity: 0.8 }}>HOURS PLAYED</small>
                <p className="n">{D.hours}</p>
              </div>
              <div className="chips">
                <span className="chip">{D.days} days</span>
                <span className="chip">{D.streak}-day streak</span>
                <span className="chip">{D.games} games</span>
              </div>
              <div className="mini">
                {["unc", "gow", "astro", "spid"].map((key) => (
                  <Cover key={key} id={key} title="" />
                ))}
              </div>
              <div className="tt">
                <img src={wrapArt("platinum") ?? ""} alt="" /><span>{D.tiers.platinum}</span>
                <img src={wrapArt("gold") ?? ""} alt="" /><span>{D.tiers.gold}</span>
                <img src={wrapArt("silver") ?? ""} alt="" /><span>{D.tiers.silver}</span>
                <img src={wrapArt("bronze") ?? ""} alt="" /><span>{D.tiers.bronze}</span>
              </div>
            </div>
            <div className="share-stage">
              <h2 className="h">Thank you</h2>
              <p className="mu" style={{ color: "#d7e2ff" }}>Every hour from your 2026 log, ready to share.</p>
              <div className="chips">
                <button className="btn o" type="button" aria-pressed={!square} onClick={() => setSquare(false)}>Story 9:16</button>
                <button className="btn o" type="button" aria-pressed={square} onClick={() => setSquare(true)}>Square 1:1</button>
              </div>
              <button className="btn" type="button" onClick={saveCard} style={{ width: "max-content" }}>Save image</button>
            </div>
          </div>
        </section>
      </main>

      {detail ? (
        <div className="modal" role="dialog" aria-modal="true" aria-label={detail.title} onClick={(e) => { if (e.target === e.currentTarget) setOpen(null); }}>
          <div className="panel">
            <Cover id={detail.key} title={detail.title} />
            <div className="in2">
              <div className="nm" style={{ fontSize: 18 }}>{detail.title}</div>
              <div className="row"><span>Play time</span><b className="c1">{detail.hours}h ({detail.pct}%)</b></div>
              <div className="row"><span>Gaming sessions</span><b>{detail.sessions ?? "—"}</b></div>
              {detail.trophies != null ? <div className="row"><span>Trophies earned</span><b>{detail.trophies}</b></div> : null}
              <button className="btn" type="button" onClick={() => setOpen(null)}>Close</button>
            </div>
          </div>
        </div>
      ) : null}
      {toast ? <div className="toast" role="status">{toast}</div> : null}
    </div>
  );
}
