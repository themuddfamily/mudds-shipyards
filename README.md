# Mudds Shipyards recovery records

This is a selective archive of the former server's mudds-work directory, prepared on 26 December 2026. Use [main](https://github.com/themuddfamily/mudds-shipyards/tree/main) for development and [archive/history](https://github.com/themuddfamily/mudds-shipyards/tree/archive/history) to browse recovered commits. Failed candidates, diagnostic builds and abandoned branches in this snapshot have no release approval.

## Restore

Run from the root of a full clone on Linux with Python 3.11 or later, Git, GNU coreutils and zstd. Choose a new destination with several GiB free. The first command checks the parts and restores the historical Git mirror, migration archives, loose files and selected archive members.

```sh
python3 restore.py ../recovered
git -C ../recovered/history.git show 4e9ec1de22dd16c55077b15203646c653eb4280b
git -C ../recovered/history.git show 6f1fb71aac5273130bf81b1e01fa7edba2e302c0
```

For a smaller restore, add `--prefix aurora-outbound-20261106` to the Python command. The Git history and migration archives are always restored. Files under loose retain their paths. Inside stores selected members by archive path, member number and name. For historical Git bundles, the corresponding .refs.txt lists IDs to inspect with git show in history.git. The Aurora and Predator examples identify historical experiments.

The migration backup includes shipyards-patches.tar.gz with its own RESTORE.txt and shipyards-blockers.tar with Paradox and Katana blocker records. The historical mirror contains 14,459 commits. All 285 distinct Git bundles identified during review have their advertised objects in the mirror.

The separate toolchain archive contains the experimental reflection-atlas editor, official build checksums and a Linux experimental export template. Inspect the historical caveats before using these binaries. To recover these optional files after the checks above, run

```sh
cat toolchain.tar.zst.part-* | zstd -dc | tar -xf - -C ../recovered
```

## Scope

The evidence archive includes source snapshots, patches, helpers, closeouts, benchmark code and selected reports and images. Bulk logs, generated caches, general game executables, profiles and redundant test data were excluded. The compressed index has one JSON array per record with archive path, member number, original name, byte length, SHA-256 and mode. An empty archive path denotes a loose file. The bundle table maps original SHA-256 values to Git object IDs. To search the index, run `zstd -dc index.jsonl.zst | grep -i katana`.

The public copy excludes 871 record entries containing host metadata, process information or possible tokens. Fourteen embedded archives were filtered to remove identifying details and display session cookies. Historical reports may reference the original file hashes. The included checksums cover this export.
