import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { ChevronDown, ChevronLeft, ChevronRight, Gamepad2 } from "lucide-react";
import { cn } from "@/lib/utils";

export type WrappedStageTheme =
  | "cobalt"
  | "glitch"
  | "dots"
  | "shards"
  | "waves"
  | "outro";

export function WrappedBackdrop({
  theme,
  outroUrl,
}: {
  theme: WrappedStageTheme;
  outroUrl?: string;
}) {
  if (theme === "cobalt") {
    return (
      <div className="pointer-events-none absolute inset-0 overflow-hidden bg-gradient-to-b from-[#0b40ad] via-[#083494] to-[#05236b]">
        <div className="wrapped-scanlines absolute inset-0 opacity-45" />
        <div
          className="absolute inset-x-0 bottom-0 h-8 opacity-90"
          style={{
            background:
              "linear-gradient(90deg, #32d9ff 0%, #6855ff 26%, #d936f2 52%, #32d9ff 74%, #a8f542 100%)",
            maskImage:
              "repeating-linear-gradient(90deg, black 0 22px, transparent 22px 26px, black 26px 64px, transparent 64px 70px)",
          }}
        />
      </div>
    );
  }

  if (theme === "glitch") {
    return (
      <div className="pointer-events-none absolute inset-0 overflow-hidden bg-[#0a0c1d]">
        <div
          className="absolute inset-0 opacity-75"
          style={{
            background:
              "radial-gradient(circle at 30% 45%, rgba(25, 58, 178, 0.55), transparent 58%), radial-gradient(circle at 75% 75%, rgba(16, 36, 128, 0.5), transparent 60%)",
          }}
        />
        <div
          className="absolute -left-16 top-16 h-[130%] w-64 -rotate-[24deg] bg-gradient-to-b from-[#1736b5]/45 via-[#132988]/25 to-transparent"
        />
        <div
          className="absolute left-1/3 top-0 h-[130%] w-52 -rotate-[24deg] bg-gradient-to-b from-[#234be3]/30 via-[#12267d]/20 to-transparent"
        />
        <div className="wrapped-scanlines absolute inset-0 opacity-75" />
        {/* Top glitch bar matching PS Wrap-Up Looking Back / Where Your Year Happened / Trophies Happened */}
        <div className="absolute inset-x-0 top-0 h-14 overflow-hidden opacity-90">
          <div className="absolute left-0 top-2 h-2 w-44 bg-[#45d9ff]" />
          <div className="absolute left-24 top-4 h-1.5 w-52 bg-[#d43dff]" />
          <div className="absolute right-12 top-3 h-2 w-40 bg-[#45d9ff]" />
          <div className="absolute right-0 top-6 h-1.5 w-32 bg-[#b5f343]" />
          <div className="absolute left-1/3 top-8 h-1 w-64 bg-[#7f5aff]/70" />
        </div>
      </div>
    );
  }

  if (theme === "shards") {
    return (
      <div className="pointer-events-none absolute inset-0 overflow-hidden bg-[#121212]">
        <svg
          aria-hidden="true"
          viewBox="0 0 800 300"
          preserveAspectRatio="none"
          className="absolute inset-x-0 top-0 h-44 w-full opacity-25"
        >
          <polygon points="0,0 180,0 110,120" fill="#ffffff" fillOpacity="0.16" />
          <polygon points="150,0 320,0 245,95" fill="#ffffff" fillOpacity="0.09" />
          <polygon points="480,0 640,0 560,115" fill="#ffffff" fillOpacity="0.12" />
          <polygon points="620,0 800,0 740,145" fill="#ffffff" fillOpacity="0.18" />
          <polygon points="290,0 440,0 365,65" fill="#ffffff" fillOpacity="0.07" />
        </svg>
        <div
          className="absolute inset-0"
          style={{
            background:
              "radial-gradient(circle at 50% 45%, rgba(164, 240, 64, 0.06), transparent 65%)",
          }}
        />
      </div>
    );
  }

  if (theme === "waves") {
    return (
      <div className="pointer-events-none absolute inset-0 overflow-hidden bg-[#121212]">
        <svg
          aria-hidden="true"
          viewBox="0 0 800 500"
          preserveAspectRatio="none"
          className="absolute inset-0 size-full opacity-20"
        >
          {[0, 1, 2, 3, 4, 5, 6].map((i) => (
            <path
              key={i}
              d={`M ${-80 + i * 28} 0 Q ${260 + i * 16} ${170 + i * 22} 880 ${90 + i * 30}`}
              fill="none"
              stroke="#ffffff"
              strokeWidth="1"
              strokeOpacity="0.28"
            />
          ))}
        </svg>
      </div>
    );
  }

  if (theme === "outro") {
    return (
      <div className="pointer-events-none absolute inset-0 overflow-hidden bg-[#0a0c12]">
        {outroUrl ? (
          <img
            src={outroUrl}
            alt=""
            referrerPolicy="no-referrer"
            className="absolute inset-0 size-full scale-110 object-cover opacity-55 blur-xl"
          />
        ) : null}
        <div className="absolute inset-0 bg-gradient-to-b from-black/55 via-black/35 to-black/75" />
      </div>
    );
  }

  // "dots"
  return (
    <div className="pointer-events-none absolute inset-0 overflow-hidden bg-[#121212]">
      <div className="wrapped-dot-canopy absolute inset-x-0 top-0 h-52" />
    </div>
  );
}

export function WrappedArtwork({
  src,
  alt,
  className,
  fallbackLabel,
}: {
  src: string;
  alt: string;
  className?: string;
  fallbackLabel?: string;
}) {
  const [failed, setFailed] = useState(false);

  if (failed || !src) {
    return (
      <div
        className={cn(
          "grid place-items-center bg-gradient-to-br from-[#1d2d5c] via-[#172038] to-[#0f141f] p-2 text-center",
          className,
        )}
      >
        <span className="line-clamp-2 text-[11px] font-semibold text-white/80">
          {fallbackLabel || alt}
        </span>
      </div>
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      referrerPolicy="no-referrer"
      onError={() => setFailed(true)}
      className={cn("object-cover", className)}
    />
  );
}

export function WrappedSectionHeading({ children }: { children: ReactNode }) {
  return (
    <h2 className="text-center text-xl font-black uppercase tracking-[0.06em] text-white sm:text-2xl md:text-[1.7rem]">
      {children}
    </h2>
  );
}

export function WrappedNextButton({
  label,
  onClick,
}: {
  label: string;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      aria-label={label}
      className="grid size-10 shrink-0 place-items-center rounded-full bg-white text-[#121212] shadow-lg transition hover:scale-105 active:scale-95 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#48d2ff]"
    >
      <ChevronDown className="size-5 stroke-[2.5]" />
    </button>
  );
}

export function WrappedPieChart({
  percent,
  color = "#48d2ff",
  size = 96,
}: {
  percent: number;
  color?: string;
  size?: number;
}) {
  const clamped = Math.max(2, Math.min(100, percent));
  const angle = (clamped / 100) * Math.PI * 2 - Math.PI / 2;
  const r = 46;
  const cx = 50;
  const cy = 50;
  const x = cx + r * Math.cos(angle);
  const y = cy + r * Math.sin(angle);
  const largeArc = clamped > 50 ? 1 : 0;

  return (
    <svg
      aria-hidden="true"
      width={size}
      height={size}
      viewBox="0 0 100 100"
      className="drop-shadow-[0_6px_18px_rgba(0,0,0,0.45)]"
    >
      <circle cx="50" cy="50" r="46" fill="rgba(255, 255, 255, 0.56)" />
      {clamped >= 100 ? (
        <circle cx="50" cy="50" r="46" fill={color} />
      ) : (
        <path
          d={`M ${cx} ${cy} L ${cx} ${cy - r} A ${r} ${r} 0 ${largeArc} 1 ${x.toFixed(2)} ${y.toFixed(2)} Z`}
          fill={color}
        />
      )}
    </svg>
  );
}

export function WrappedLevelStar({ size = 20 }: { size?: number }) {
  return (
    <svg
      aria-hidden="true"
      width={size}
      height={size}
      viewBox="0 0 32 32"
      className="shrink-0"
    >
      <polygon
        points="16,2 25,8 29,18 22,28 10,28 3,18 7,8"
        fill="#d7b24c"
        stroke="#f5de8b"
        strokeWidth="1.5"
      />
      <polygon
        points="16,6 20,13 27,14 21,19 23,26 16,22 9,26 11,19 5,14 12,13"
        fill="#fff2b8"
      />
    </svg>
  );
}

export function WrappedControllerArt() {
  return (
    <svg
      aria-hidden="true"
      viewBox="0 0 280 190"
      className="h-36 w-52 drop-shadow-[0_18px_36px_rgba(0,0,0,0.65)] sm:h-44 sm:w-64"
    >
      <defs>
        <linearGradient id="dsShell" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#f5f7fb" />
          <stop offset="100%" stopColor="#c9d0dd" />
        </linearGradient>
        <linearGradient id="dsCore" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#262b36" />
          <stop offset="100%" stopColor="#12151c" />
        </linearGradient>
      </defs>
      {/* Left & right grips */}
      <path
        d="M 55 48 C 36 52 20 112 24 152 C 27 172 52 178 67 160 L 92 118 L 188 118 L 213 160 C 228 178 253 172 256 152 C 260 112 244 52 225 48 C 208 42 184 42 172 50 L 108 50 C 96 42 72 42 55 48 Z"
        fill="url(#dsShell)"
      />
      {/* Black center inlay */}
      <path
        d="M 88 118 C 88 94 102 82 118 82 L 162 82 C 178 82 192 94 192 118 L 184 128 L 96 128 Z"
        fill="url(#dsCore)"
      />
      {/* Touchpad */}
      <path
        d="M 98 44 L 182 44 L 176 80 L 104 80 Z"
        fill="#e7ecf4"
        stroke="#48d2ff"
        strokeWidth="2.5"
      />
      {/* D-pad */}
      <g fill="#d5dce7" stroke="#9ea8ba" strokeWidth="1">
        <rect x="61" y="64" width="12" height="12" rx="2" />
        <rect x="61" y="88" width="12" height="12" rx="2" />
        <rect x="49" y="76" width="12" height="12" rx="2" />
        <rect x="73" y="76" width="12" height="12" rx="2" />
      </g>
      {/* Face buttons */}
      <g fill="#dde3ee" stroke="#9ea8ba" strokeWidth="1">
        <circle cx="212" cy="68" r="7" />
        <circle cx="212" cy="94" r="7" />
        <circle cx="198" cy="81" r="7" />
        <circle cx="226" cy="81" r="7" />
      </g>
      {/* Thumbsticks */}
      <circle cx="108" cy="108" r="15" fill="#1b1f29" stroke="#363d4f" strokeWidth="2.5" />
      <circle cx="108" cy="108" r="10" fill="#2a303f" />
      <circle cx="172" cy="108" r="15" fill="#1b1f29" stroke="#363d4f" strokeWidth="2.5" />
      <circle cx="172" cy="108" r="10" fill="#2a303f" />
      {/* Home badge */}
      <circle cx="140" cy="107" r="6" fill="#48d2ff" fillOpacity="0.85" />
    </svg>
  );
}

export function WrappedMascotArt() {
  return (
    <div className="relative grid size-40 place-items-center sm:size-48">
      <div className="absolute inset-3 rounded-full bg-[#45d9ff]/20 blur-2xl" />
      <div className="relative grid size-32 place-items-center rounded-[2rem] border border-[#45d9ff]/35 bg-gradient-to-br from-[#193c8a] via-[#13224a] to-[#0b1024] shadow-[0_20px_50px_rgba(0,0,0,0.65)] sm:size-36">
        <Gamepad2 className="size-16 text-[#48d2ff] sm:size-20" strokeWidth={1.6} />
        <span className="absolute -bottom-2.5 rounded-full bg-[#48d2ff] px-3 py-0.5 text-[10px] font-black uppercase tracking-[0.18em] text-[#041b30]">
          Library
        </span>
      </div>
    </div>
  );
}

export function WrappedCarousel({
  label,
  itemCount,
  showProgressBar = false,
  progressColor = "#97cf4b",
  activeIndexRef,
  children,
}: {
  label: string;
  itemCount: number;
  showProgressBar?: boolean;
  progressColor?: string;
  activeIndexRef?: { current: ((index: number) => void) | null };
  children: ReactNode;
}) {
  const trackRef = useRef<HTMLDivElement>(null);
  const [progress, setProgress] = useState(0);
  const [currentIdx, setCurrentIdx] = useState(0);
  const [announcement, setAnnouncement] = useState("");
  const prevBtnRef = useRef<HTMLButtonElement>(null);
  const nextBtnRef = useRef<HTMLButtonElement>(null);

  const syncScroll = useCallback(() => {
    const el = trackRef.current;
    if (!el) return;
    const maxScroll = Math.max(1, el.scrollWidth - el.clientWidth);
    const ratio = Math.max(0, Math.min(1, el.scrollLeft / maxScroll));
    setProgress(ratio);

    const childrenList = Array.from(el.children) as HTMLElement[];
    if (!childrenList.length) return;
    const center = el.scrollLeft + el.clientWidth / 2;
    let bestIdx = 0;
    let bestDist = Infinity;
    childrenList.forEach((child, idx) => {
      const childCenter = child.offsetLeft + child.offsetWidth / 2;
      const dist = Math.abs(childCenter - center);
      if (dist < bestDist) {
        bestDist = dist;
        bestIdx = idx;
      }
    });
    setCurrentIdx(bestIdx);
  }, []);

  useEffect(() => {
    const el = trackRef.current;
    if (!el) return;
    let raf = 0;
    const onScroll = () => {
      if (raf) return;
      raf = window.requestAnimationFrame(() => {
        raf = 0;
        syncScroll();
      });
    };
    const onScrollEnd = () => {
      syncScroll();
    };
    syncScroll();
    el.addEventListener("scroll", onScroll, { passive: true });
    el.addEventListener("scrollend", onScrollEnd);
    return () => {
      if (raf) window.cancelAnimationFrame(raf);
      el.removeEventListener("scroll", onScroll);
      el.removeEventListener("scrollend", onScrollEnd);
    };
  }, [syncScroll, itemCount]);

  const scrollToIndex = useCallback((index: number) => {
    const el = trackRef.current;
    if (!el) return;
    const clamped = Math.max(0, Math.min(itemCount - 1, index));
    const target = el.children[clamped] as HTMLElement | undefined;
    if (!target) return;
    const left = target.offsetLeft - (el.clientWidth - target.offsetWidth) / 2;
    el.scrollTo({ left: Math.max(0, left) });
    setCurrentIdx(clamped);
    setAnnouncement(`Item ${clamped + 1} of ${itemCount}`);
  }, [itemCount]);

  useEffect(() => {
    if (activeIndexRef) {
      activeIndexRef.current = scrollToIndex;
      return () => {
        activeIndexRef.current = null;
      };
    }
  }, [activeIndexRef, scrollToIndex]);

  const step = (delta: -1 | 1) => {
    const el = trackRef.current;
    if (!el) return;
    const targetIdx = (currentIdx + delta + itemCount) % itemCount;
    scrollToIndex(targetIdx);
  };

  return (
    <section
      role="region"
      aria-roledescription="carousel"
      aria-label={label}
      className="relative w-full"
    >
      <div className="relative flex items-center">
        <button
          ref={prevBtnRef}
          type="button"
          aria-label={`Previous ${label}`}
          onClick={() => step(-1)}
          className="absolute left-1 z-20 grid size-9 place-items-center rounded-full bg-white text-[#121212] shadow-lg transition hover:scale-105 active:scale-95 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#48d2ff] sm:left-2"
        >
          <ChevronLeft className="size-5 stroke-[2.4]" />
        </button>

        <div
          ref={trackRef}
          tabIndex={0}
          role="group"
          aria-label={`${label} slides`}
          className="wrapped-carousel-track flex w-full gap-3.5 overflow-x-auto px-11 py-1 sm:gap-4 sm:px-14"
        >
          {children}
        </div>

        <button
          ref={nextBtnRef}
          type="button"
          aria-label={`Next ${label}`}
          onClick={() => step(1)}
          className="absolute right-1 z-20 grid size-9 place-items-center rounded-full bg-white text-[#121212] shadow-lg transition hover:scale-105 active:scale-95 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#48d2ff] sm:right-2"
        >
          <ChevronRight className="size-5 stroke-[2.4]" />
        </button>
      </div>

      {showProgressBar ? (
        <div className="mx-auto mt-3 h-1.5 w-[min(92%,34rem)] overflow-hidden rounded-full bg-white/15">
          <div
            className="h-full rounded-full transition-[width] duration-150"
            style={{
              width: `${Math.max(12, Math.round(progress * 100))}%`,
              backgroundColor: progressColor,
            }}
          />
        </div>
      ) : null}

      <p className="sr-only" role="status" aria-live="polite">
        {announcement}
      </p>
    </section>
  );
}
