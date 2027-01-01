#!/usr/bin/env node
import { readFile } from 'node:fs/promises';
import { join } from 'node:path';

import { dataFolderOf } from './place.ts';
import { ensureProgram, LaunchError, run, type Archive } from './program.ts';

interface Release {
  readonly version: string;
  readonly archives: Readonly<Record<string, Archive>>;
}

async function launch(): Promise<number> {
  const { platform, arch, env, argv } = process;
  const release = JSON.parse(
    await readFile(new URL('../archives.json', import.meta.url), 'utf8'),
  ) as Release;
  const archive = release.archives[`${platform}-${arch}`];
  if (!archive) throw new LaunchError(`There is no Obelus for ${platform} on ${arch} yet.`);
  const folder = join(dataFolderOf(platform, env), 'program', release.version);
  const command = await ensureProgram(archive, folder, platform, console.error);
  return run(command, argv.slice(2));
}

try {
  process.exitCode = await launch();
} catch (error) {
  console.error(`Obelus: ${error instanceof Error ? error.message : String(error)}`);
  process.exitCode = 1;
}
