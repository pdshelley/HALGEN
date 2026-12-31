# Repo Actions for HALGEN

This public repository is built on Pondermatic by the `repokitbuild` user after merge. EddieRunner does not deploy it as `pondermatic`.

```bash
/Users/pondermatic/bin/ship-pr HALGEN <PR-number>   # wait for hosted CI, merge, build on Pondermatic
```

## What the Pondermatic build does

Runs the commands listed under `commands` in `repo-actions.json`. The scripts are responsible for their own backups and rollback.

The builder clones `main` anonymously, runs the build and test scripts, and stores verified artifacts. It never flashes hardware.
