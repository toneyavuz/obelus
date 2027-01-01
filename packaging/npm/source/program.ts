import { spawn } from 'node:child_process';
import { createHash } from 'node:crypto';
import { createWriteStream } from 'node:fs';
import { access, mkdir, readdir, rename, rm } from 'node:fs/promises';
import { basename, dirname, join } from 'node:path';
import { Readable, Transform } from 'node:stream';
import { pipeline } from 'node:stream/promises';

import { commandIn } from './place.ts';

export interface Archive {
  readonly url: string;
  readonly sha256: string;
}

export class LaunchError extends Error {}

export async function ensureProgram(
  archive: Archive,
  folder: string,
  platform: NodeJS.Platform,
  announce: (text: string) => void,
): Promise<string> {
  const command = commandIn(folder, platform);
  if (await exists(command)) return command;
  const draft = `${folder}.next`;
  await rm(draft, { recursive: true, force: true });
  await mkdir(draft, { recursive: true });
  try {
    const packed = join(draft, basename(new URL(archive.url).pathname));
    announce('Obelus is downloaded once, this takes a moment.');
    await download(archive, packed);
    await unpack(packed, draft, platform);
    await rm(packed);
    if (!(await exists(commandIn(draft, platform)))) {
      throw new LaunchError('The downloaded archive does not hold Obelus.');
    }
    await rename(draft, folder);
  } finally {
    await rm(draft, { recursive: true, force: true });
  }
  await removeOthers(folder);
  return command;
}

export function run(command: string, commandArguments: readonly string[]): Promise<number> {
  return new Promise((resolve, reject) => {
    spawn(command, commandArguments, { stdio: 'inherit' })
      .once('error', reject)
      .once('exit', (code) => resolve(code ?? 1));
  });
}

async function download({ url, sha256 }: Archive, target: string): Promise<void> {
  const response = await fetch(url);
  if (!response.ok || !response.body) {
    throw new LaunchError(`${response.status} from ${url}`);
  }
  const hash = createHash('sha256');
  const measure = new Transform({
    transform(chunk: Buffer, _encoding, done) {
      hash.update(chunk);
      done(null, chunk);
    },
  });
  await pipeline(Readable.fromWeb(response.body), measure, createWriteStream(target));
  if (hash.digest('hex') !== sha256) {
    throw new LaunchError(`The content of ${url} is not what was published.`);
  }
}

async function unpack(packed: string, folder: string, platform: NodeJS.Platform): Promise<void> {
  const code =
    platform === 'darwin'
      ? await run('/usr/bin/ditto', ['-x', '-k', packed, folder])
      : await run('tar', ['-xf', packed, '-C', folder]);
  if (code !== 0) throw new LaunchError('The downloaded archive could not be unpacked.');
}

async function removeOthers(folder: string): Promise<void> {
  const parent = dirname(folder);
  for (const name of await readdir(parent)) {
    if (name !== basename(folder)) await rm(join(parent, name), { recursive: true, force: true });
  }
}

async function exists(path: string): Promise<boolean> {
  try {
    await access(path);
    return true;
  } catch {
    return false;
  }
}
