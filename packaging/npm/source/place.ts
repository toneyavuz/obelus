import { homedir } from 'node:os';
import { join } from 'node:path';

type Environment = Record<string, string | undefined>;

export function dataFolderOf(platform: NodeJS.Platform, environment: Environment): string {
  if (environment.OBELUS_DATA) return environment.OBELUS_DATA;
  const home = homedir();
  if (platform === 'darwin') return join(home, 'Library', 'Application Support', 'Obelus');
  if (platform === 'win32') {
    return join(environment.APPDATA ?? join(home, 'AppData', 'Roaming'), 'Obelus');
  }
  return join(environment.XDG_DATA_HOME ?? join(home, '.local', 'share'), 'obelus');
}

export function commandIn(folder: string, platform: NodeJS.Platform): string {
  if (platform === 'darwin') return join(folder, 'Obelus.app', 'Contents', 'Helpers', 'obelus');
  if (platform === 'win32') return join(folder, 'Obelus', 'bin', 'obelus.exe');
  return join(folder, 'obelus', 'bin', 'obelus');
}
