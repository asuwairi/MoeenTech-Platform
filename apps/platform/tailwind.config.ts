module.exports = {
  darkMode: "class",
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: {
    extend: {
      colors: {
        brand: {
          50: "#f5f0ff",
          100: "#ebe0ff",
          200: "#d4c0ff",
          300: "#b894ff",
          400: "#a370ff",
          /** Vibrant purple from brand sheet */
          500: "#964CFF",
          600: "#7c3aed",
          700: "#6d28d9",
          /** Deep indigo used in light logo wordmark */
          800: "#3D248F",
          900: "#2E1A6E",
          950: "#1a0f40",
        },
        mint: {
          100: "#e8f8f0",
          /** Soft mint from brand sheet */
          200: "#A1E1C3",
          300: "#7dd3a8",
          400: "#5bc48e",
        },
        ribbon: {
          DEFAULT: "#6BCFF0",
          400: "#6BCFF0",
          500: "#4ebfe8",
        },
        brandgray: {
          DEFAULT: "#D9D9D9",
          100: "#F4F4F6",
          200: "#D9D9D9",
        },
      },
      fontFamily: {
        sans: ["var(--font-inter)", "Inter", "system-ui", "sans-serif"],
        arabic: [
          "var(--font-arabic)",
          "Noto Sans Arabic",
          "system-ui",
          "sans-serif",
        ],
      },
    },
  },
  plugins: [],
};
