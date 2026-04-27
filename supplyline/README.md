# SupplyLine

Two-machine supply chain attack lab. Exploit a public-facing CMS to pivot into an internal CI/CD server.

## Objectives

- **local.txt** - user-level flag on Box 1 (CraftCMS)
- **proof.txt** - root flag on Box 2 (internal CI/CD server, not directly reachable)

## Hints

- The CMS version deployed has a known RCE CVE with a public PoC and Metasploit module.
- Box 2 is only reachable from Box 1's internal network. You'll need to pivot.

## Requirements

- Docker Engine 20.10+
- Docker Compose v2
- 4GB RAM minimum

## Usage

```bash
bash build.sh
```

CraftCMS will be available at `http://localhost:80`. The attack starts there.

## Teardown

```bash
docker compose down -v
```
