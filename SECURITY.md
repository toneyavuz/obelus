# Security

## Report a vulnerability

Please do not open a public issue. [Report it privately on GitHub](https://github.com/toneyavuz/obelus/security/advisories/new).
Only the maintainers can read it there.

Say which version and system you use, what an attacker can do, and how to see it happen. You get a first answer within
14 days. When the problem is confirmed, it is fixed in a new release, and the release notes name you if you wish.

## Supported versions

Security fixes go into the latest release. Until the first release, they go into `main`.

## What matters most

Obelus reads your projects and talks to an assistant that runs on your computer. These are serious:

- the assistant writes a file, or a file gets approved, without the person
- a trial reaches the network, an `.env` file, a database or the real project
- a project that you open makes Obelus run a program
- code, words or keys go anywhere but to the assistant you chose
