# CI for this public repository

`.github/workflows/ci.yml` runs on GitHub-hosted runners for every pull request. Public repositories do not use a Pondermatic self-hosted runner.

## Jobs

- **Swift build and test**: `swift build` and `swift test --parallel` in debug.
- **Swift release build**: `swift build -c release`.

The workflow uses `pull_request` (never `pull_request_target`), `permissions: contents: read`, no secrets, and a pinned `actions/checkout` commit. Fork pull requests run on GitHub's hosted runners with that read-only token.

CI never touches Pondermatic, the live checkout, live data, or attached hardware. Firmware CI builds and tests only; it never flashes a board.

## After merge

Pondermatic builds trusted `main` as the unprivileged `repokitbuild` user. That user clones this repository anonymously over HTTPS, runs the build and test scripts, and stores verified artifacts. It has no GitHub token and never flashes hardware.

`ship-pr` triggers that build after a merge. A LaunchDaemon also polls `main` about every 10 minutes.
