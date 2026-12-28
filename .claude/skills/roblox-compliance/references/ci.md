# CI and machine-readable output

The scanner needs only Node.js, never edits files, and does not call a model or the network.

```bash
node <skill>/scanner/scan.mjs src --json compliance.json --sarif compliance.sarif --fail-on tinggi
```

| Option | Meaning |
|---|---|
| `--json <file>` | Report with `findings`, `remotes`, `summary` and `exitCode` |
| `--sarif <file>` | SARIF 2.1.0 for GitHub code scanning |
| `--diff <git-ref>` | Report only findings in files changed since the ref |
| `--state <file>` | Answers and suppressions, default `.roblox-compliance.json` |
| `--save-state` | Remember this scan so the next one reports new and resolved findings |
| `--fail-on <risk>` | `tinggi`, `sedang` or `rendah` |
| `--include-deps` | Also scan `Packages` folders |

Exit codes: `0` clean, `1` an issue at or above `--fail-on`, `2` only review items remain, `3` usage error.

## What CI can and cannot prove

CI runs the automatic pattern checks on files. It cannot see UI that exists only in Studio, judge themes or intellectual property, or answer owner questions. A clean exit is not a compliance guarantee: run the full skill before publishing.

## GitHub Actions

Copy [github-action.yml](github-action.yml) to `.github/workflows/roblox-compliance.yml` and set `SKILL_DIR` and the source path.
