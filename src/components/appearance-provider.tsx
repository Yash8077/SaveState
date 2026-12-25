import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import {
  DEFAULT_APPEARANCE,
  appIconPath,
  applyAppearance,
  loadAppearance,
  saveAppearance,
  type Appearance,
} from "@/lib/appearance";

const AppearanceContext = createContext<{
  appearance: Appearance;
  setAppearance: (next: Appearance) => void;
  dynamicAccent: string | null;
  setDynamicAccent: (hex: string | null) => void;
}>({
  appearance: DEFAULT_APPEARANCE,
  setAppearance: () => {},
  dynamicAccent: null,
  setDynamicAccent: () => {},
});

export function AppearanceProvider({ children }: { children: ReactNode }) {
  const [appearance, setState] = useState<Appearance>(DEFAULT_APPEARANCE);
  const [dynamicAccent, setDynamicAccent] = useState<string | null>(null);

  useEffect(() => {
    const loaded = loadAppearance();
    setState(loaded);
    applyAppearance(loaded);
  }, []);

  useEffect(() => {
    applyAppearance(
      appearance,
      undefined,
      appearance.dynamic ? dynamicAccent : null,
    );
    syncAppIconLinks(appearance);
    const media = window.matchMedia("(prefers-color-scheme: dark)");
    const onChange = () => {
      applyAppearance(
        appearance,
        media.matches,
        appearance.dynamic ? dynamicAccent : null,
      );
      syncAppIconLinks(appearance);
    };
    media.addEventListener("change", onChange);
    return () => media.removeEventListener("change", onChange);
  }, [appearance, dynamicAccent]);

  const setAppearance = useCallback((next: Appearance) => {
    setState(next);
    saveAppearance(next);
  }, []);

  const value = useMemo(
    () => ({
      appearance,
      setAppearance,
      dynamicAccent,
      setDynamicAccent,
    }),
    [appearance, setAppearance, dynamicAccent],
  );

  return (
    <AppearanceContext.Provider value={value}>
      {children}
    </AppearanceContext.Provider>
  );
}

export function useAppearance() {
  return useContext(AppearanceContext);
}

function syncAppIconLinks(next: Appearance) {
  if (typeof document === "undefined") return;
  const href = appIconPath(next.appIcon);
  let icon = document.querySelector<HTMLLinkElement>('link[rel="icon"]');
  if (!icon) {
    icon = document.createElement("link");
    icon.rel = "icon";
    document.head.appendChild(icon);
  }
  icon.type = "image/png";
  icon.href = href;

  let apple = document.querySelector<HTMLLinkElement>('link[rel="apple-touch-icon"]');
  if (!apple) {
    apple = document.createElement("link");
    apple.rel = "apple-touch-icon";
    document.head.appendChild(apple);
  }
  apple.href = href;
}
