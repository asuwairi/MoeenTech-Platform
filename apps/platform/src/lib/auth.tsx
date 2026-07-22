"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";

const AUTH_KEY = "moeentech-platform-user";

export type PlatformUser = {
  name: string;
  email: string;
  position: string;
};

type AuthContextValue = {
  user: PlatformUser | null;
  ready: boolean;
  login: (user: PlatformUser) => void;
  logout: () => void;
};

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<PlatformUser | null>(null);
  const [ready, setReady] = useState(false);

  useEffect(() => {
    try {
      const raw = localStorage.getItem(AUTH_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as Partial<PlatformUser>;
        if (parsed?.name && parsed?.email) {
          setUser({
            name: parsed.name,
            email: parsed.email,
            position: parsed.position || "Platform Analyst",
          });
        }
      }
    } catch {
      /* ignore */
    }
    setReady(true);
  }, []);

  const login = useCallback((next: PlatformUser) => {
    setUser(next);
    localStorage.setItem(AUTH_KEY, JSON.stringify(next));
  }, []);

  const logout = useCallback(() => {
    setUser(null);
    localStorage.removeItem(AUTH_KEY);
  }, []);

  const value = useMemo(
    () => ({ user, ready, login, logout }),
    [user, ready, login, logout]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}
