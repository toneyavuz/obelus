import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { chmod, mkdir, mkdtemp, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import { createServer, type Server } from 'node:http';
import type { AddressInfo } from 'node:net';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { afterEach, beforeEach, test } from 'node:test';

import { commandIn, dataFolderOf } from '../source/place.ts';
import { ensureProgram, LaunchError, run, type Archive } from '../source/program.ts';

const platform = 'linux';

let root: string;
let server: Server;
let archive: Archive;
let requests: number;

beforeEach(async () => {
  root = await mkdtemp(join(tmpdir(), 'obelus-npm-'));
  const command = commandIn(join(root, 'packed'), platform);
  await mkdir(dirname(command), { recursive: true });
  await writeFile(command, `#!/bin/sh\necho "$@" > "${root}/ran"\nexit 7\n`);
  await chmod(command, 0o755);
  const file = join(root, 'Obelus.tar.gz');
  execFileSync('tar', ['-czf', file, '-C', join(root, 'packed'), 'obelus']);
  const content = await readFile(file);
  requests = 0;
  server = createServer((_request, response) => {
    requests++;
    response.end(content);
  }).listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  const { port } = server.address() as AddressInfo;
  archive = {
    url: `http://127.0.0.1:${port}/Obelus.tar.gz`,
    sha256: createHash('sha256').update(content).digest('hex'),
  };
});

afterEach(async () => {
  server.close();
  await rm(root, { recursive: true, force: true });
});

const quietly = () => undefined;

test('downloads the program once, starts it and hands its answer on', async () => {
  const folder = join(root, 'program', '0.2.0');
  await mkdir(join(root, 'program', '0.1.0'), { recursive: true });
  const command = await ensureProgram(archive, folder, platform, quietly);
  assert.equal(await run(command, ['notes', 'my shop']), 7);
  assert.equal(await readFile(join(root, 'ran'), 'utf8'), 'notes my shop\n');
  await ensureProgram(archive, folder, platform, quietly);
  assert.equal(requests, 1);
  assert.deepEqual(await readdir(join(root, 'program')), ['0.2.0']);
});

test('refuses an archive that was changed on the way', async () => {
  const folder = join(root, 'program', '0.2.0');
  const changed = { ...archive, sha256: '0'.repeat(64) };
  await assert.rejects(ensureProgram(changed, folder, platform, quietly), LaunchError);
  assert.deepEqual(await readdir(join(root, 'program')), []);
});

test('keeps its files where the program keeps them', () => {
  assert.equal(dataFolderOf('linux', { XDG_DATA_HOME: '/data' }), join('/data', 'obelus'));
  assert.equal(dataFolderOf('win32', { APPDATA: '/roaming' }), join('/roaming', 'Obelus'));
  assert.equal(dataFolderOf('darwin', { OBELUS_DATA: '/chosen' }), '/chosen');
});
