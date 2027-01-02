const version = '0.1.0';
const project = 'https://github.com/toneyavuz/obelus/releases';

const systems = [
  { key: 'macos', name: 'macOS', needs: 'macOS 14 or later', machines: [
    { arch: 'arm64', name: 'Apple silicon', kinds: ['dmg'] },
    { arch: 'x64', name: 'Intel', kinds: ['dmg'] },
  ] },
  { key: 'windows', name: 'Windows', needs: 'Windows 10 or later', machines: [
    { arch: 'x64', name: 'Intel and AMD', kinds: ['exe'] },
    { arch: 'arm64', name: 'ARM', kinds: ['exe'] },
  ] },
  { key: 'linux', name: 'Linux', needs: 'deb for Debian and Ubuntu, rpm for Fedora', machines: [
    { arch: 'x64', name: 'Intel and AMD', kinds: ['deb', 'rpm', 'tar.gz'] },
    { arch: 'arm64', name: 'ARM', kinds: ['deb', 'rpm', 'tar.gz'] },
  ] },
];

const sentences = [
  { text: 'Alice buys two coffees. One costs 45.10, the other 45.20.', lines: [7], levels: [5,6,1,7,3,4,3,6,2,2,1,1,1,3,6,5,4,1,9,4,5,7,1,6,6,9,7,5,7,3,6,1,4,2,4,1,1] },
  { text: 'Line eight adds them up, and the computer leaves a tiny remainder.', lines: [8], levels: [7,8,7,8,9,3,7,8,5,2,5,5,5,5,9,7,3,5,1,5,6,5,6,5,3,3,2,1,1] },
  { text: 'That remainder goes back with the total, so a receipt could show it.', lines: [10], levels: [7,6,8,8,7,6,9,5,5,3,4,1,8,7,5,1,8,5,3,4,1,3,2,6,5,4,1,1] },
  { text: 'Would you rather count in cents?', lines: [8, 10], levels: [5,5,9,8,4,8,5,4,6,2,1,1,1] },
];

const find = (id) => document.getElementById(id);

function make(tag, properties = {}, children = []) {
  const element = Object.assign(document.createElement(tag), properties);
  element.append(...children);
  return element;
}

function addressOf(system, arch, kind) {
  const ending = kind === 'exe' ? '-setup.exe' : `.${kind}`;
  return `${project}/download/v${version}/Obelus-${version}-${system}-${arch}${ending}`;
}

async function visitorMachine() {
  const agent = navigator.userAgent;
  if (/iPhone|iPad|Android/.test(agent) || (/Mac/.test(agent) && navigator.maxTouchPoints > 1)) return null;
  const system = /Windows/.test(agent) ? 'windows' : /Mac/.test(agent) ? 'macos' : /Linux|X11/.test(agent) ? 'linux' : null;
  if (!system) return null;
  const hints = await navigator.userAgentData?.getHighEntropyValues(['architecture']).catch(() => null);
  const usual = system === 'macos' ? 'arm64' : 'x64';
  const arch = { arm: 'arm64', x86: 'x64' }[hints?.architecture] ?? usual;
  return { system, arch };
}

function drawTable(yours) {
  find('table').append(...systems.map((system) => make('div', { className: 'system' }, [
    make('div', {}, [make('h3', { textContent: system.name }), make('p', { textContent: system.needs })]),
    make('div', { className: 'files' }, system.machines.map(({ arch, name, kinds }) => make('div', {}, [
      make('span', { textContent: name }),
      ...kinds.map((kind, index) => make('a', {
        href: addressOf(system.key, arch, kind),
        textContent: `.${kind}`,
        className: index === 0 && yours?.system === system.key && yours.arch === arch ? 'is-yours' : '',
        ariaLabel: `Download for ${system.name}, ${name}, .${kind}`,
      })),
    ]))),
  ])));
}

function offerDownload(yours) {
  if (!yours) return;
  const system = systems.find(({ key }) => key === yours.system);
  const machine = system.machines.find(({ arch }) => arch === yours.arch);
  const button = find('main-download');
  button.textContent = `Download for ${system.name}`;
  if (yours.system === 'linux') return;
  button.href = addressOf(system.key, machine.arch, machine.kinds[0]);
  find('main-note').firstChild.textContent = `Free and open source. For ${machine.name}, ${system.needs}. `;
}

function startPlayer() {
  const stage = find('stage');
  const tape = find('tape');
  const sounds = sentences.map((_, index) => Object.assign(new Audio(`sound/${index + 1}.m4a`), { preload: 'auto' }));
  let at = 0;
  let isPlaying = false;

  const bars = sentences.map(({ text, levels }, index) => {
    const button = make('button', { type: 'button', className: 'sentence', ariaLabel: `Hear: ${text}` },
      levels.map((level) => {
        const bar = make('span');
        bar.style.height = `${8 + level * 10}%`;
        return bar;
      }));
    button.style.flex = `${levels.length} 1 0`;
    button.style.maxWidth = `${levels.length * 6}px`;
    button.addEventListener('click', () => playFrom(index));
    return button;
  });
  tape.append(...bars);

  function light(lines) {
    for (const line of stage.querySelectorAll('.line')) {
      line.classList.toggle('is-lit', lines.includes(Number(line.dataset.line)));
    }
  }

  function draw() {
    bars.forEach((button, index) => {
      const { currentTime, duration } = sounds[index];
      const heard = index < at ? 1 : index > at ? 0 : currentTime / (duration || 1);
      [...button.children].forEach((bar, place, all) => bar.classList.toggle('is-heard', place / all.length < heard));
    });
    if (isPlaying) requestAnimationFrame(draw);
  }

  function setPlaying(value) {
    isPlaying = value;
    stage.classList.toggle('is-playing', value);
    find('play').setAttribute('aria-label', value ? 'Pause' : 'Play');
  }

  function say() {
    find('said').textContent = sentences[at].text;
    light(sentences[at].lines);
    setPlaying(true);
    sounds[at].play().catch(() => setPlaying(false));
    requestAnimationFrame(draw);
  }

  function playFrom(index) {
    sounds[at].pause();
    at = index;
    for (const sound of sounds.slice(index)) sound.currentTime = 0;
    say();
  }

  sounds.forEach((sound, index) => sound.addEventListener('ended', () => {
    if (index !== at) return;
    if (at < sentences.length - 1) return playFrom(at + 1);
    setPlaying(false);
    draw();
  }));

  find('play').addEventListener('click', () => {
    if (isPlaying) {
      sounds[at].pause();
      return setPlaying(false);
    }
    const isOver = at === sentences.length - 1 && sounds[at].ended;
    if (isOver) return playFrom(0);
    say();
  });
  find('approve').addEventListener('click', ({ currentTarget }) => {
    const isApproved = currentTarget.getAttribute('aria-pressed') !== 'true';
    currentTarget.setAttribute('aria-pressed', String(isApproved));
    currentTarget.textContent = isApproved ? 'Approved' : 'Approve';
  });
  light([7, 8]);
}

find('copy').addEventListener('click', async ({ currentTarget }) => {
  await navigator.clipboard.writeText(find('brew-line').textContent);
  currentTarget.textContent = 'Copied';
});
for (const place of document.querySelectorAll('[data-version]')) place.textContent = version;
find('notes').href = `${project}/tag/v${version}`;
startPlayer();
const yours = await visitorMachine();
drawTable(yours);
offerDownload(yours);
