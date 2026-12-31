import { CardBoardPluginSettings } from "./types"

// Settings saved before this setting was added don't have a value for it.
export function includeIndentedTasks(settings: CardBoardPluginSettings | null | undefined): boolean {
  const globalSettings: any = settings?.data?.globalSettings;

  return globalSettings?.includeIndentedTasks ?? true;
}

export function hasIndentedTask(fileContents: string): boolean {
  return /^[ \t]+[-+*] \[[ xX]\] /m.test(fileContents);
}
