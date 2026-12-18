import vi from "@/locales/vi.json";
import en from "@/locales/en.json";
import zh from "@/locales/zh.json";

export type Locale = "vi" | "en" | "zh";

export interface LocaleOption {
  code: Locale;
  shortLabel: string;
  nativeName: string;
}

export const LOCALE_OPTIONS: LocaleOption[] = [
  { code: "vi", shortLabel: "VI", nativeName: "Tiếng Việt" },
  { code: "en", shortLabel: "EN", nativeName: "English" },
  { code: "zh", shortLabel: "ZH", nativeName: "中文" },
];

export type TranslationKey = keyof typeof vi;

export const translations: Record<Locale, Record<TranslationKey, string>> = {
  vi,
  en,
  zh,
};

export function translate(
  locale: Locale,
  key: TranslationKey,
  vars?: Record<string, string | number>
): string {
  let text = translations[locale][key] ?? translations.vi[key] ?? key;
  if (vars) {
    for (const [k, v] of Object.entries(vars)) {
      text = text.replace(new RegExp(`\\{${k}\\}`, "g"), String(v));
    }
  }
  return text;
}
