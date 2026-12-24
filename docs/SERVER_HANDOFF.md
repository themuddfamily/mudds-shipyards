# Moving Mudds Shipyards to a new server

Snapshot taken 24 December 2026. Development is paused. The last reviewed
main commit is `37730f8e7`, which records Windows checkpoint `0c5c3739f`.
The old server's checkout at `2af0130d0` was 86 commits behind that point.
Start with a fresh clone so those changes are included.

```sh
git clone https://github.com/themuddfamily/mudds-shipyards.git
cd mudds-shipyards
git fetch origin --tags
git merge-base --is-ancestor 37730f8e7 HEAD
git branch -r
git status --short
```

The ancestry check should exit 0 and status should be empty. Use Godot 4.7.1
with matching export templates. See [Linux builds](LINUX_BUILD.md),
[Windows export](../tools/release/export_windows_candidate.sh) and
[agent instructions](../AGENTS.md). Leave GitHub Actions disabled.
Keep automation isolated and use `--audio-driver Dummy` on every Godot run.

## Where the game stands

The [roadmap](../ROADMAP.md) records a playable alpha with 15 of 17 craft in
Main. The README's older nine-craft inventory predates this snapshot.
All 36 parent outcomes and ten phase exits remain open. The
[checkpoint notes](../builds/windows/MuddsShipyards-0c5c373-notes.txt)
describe the open decks at Docks 04–06 and wider Aft bridge. The packaged
startup check passed through Linux Godot. Native Windows, target GPU,
physical input, real audio and human review remain outstanding.
No gameplay checks were repeated during migration.

## Bounded work to pick up when development resumes

1. **Start with one station failure.** Compare
   [station_navigation_graph](../tests/station_navigation_graph_test.gd)
   at the new checkout and baseline `8c47746e5`. Identify the first failing
   route or expectation. For a route fix, demonstrate the affected walk in
   Main and pass the original suite. For an outdated assertion, establish the
   intended route from the registry and verify it in Main before changing the test.
   Keep the other six failures separate. The checkpoint notes list all seven,
   including old roster counts, traversal, walkable area and surface playability.
2. **Finish fleet integration one ship at a time.** Vortex and Salyut have
   standalone foundations and stern access. Each still needs its own berth
   and Main integration. Demonstrate walking aboard, piloting, launching,
   landing and walking back onto the station for each. Keep broader craft
   qualification open.
3. **Keep the network decision explicit.** Katana took 140.72 seconds against
   a 120-second completion limit. The proposed 180 seconds remains unapproved.
   Demonstrate a feasible cost reduction or obtain the decision before retrying.
   Dynamic card 10 shares the blocked registration and handoff work.
   Utopia card 7 has a separate 300-second full-route gate.

Use the roadmap task card and existing caps for the selected item. Preserve
prior failures and allowance history. This handoff grants no new allowance.

## Keep both remote branches separate

- `origin/work/paradox-gunner-1116` at `c743f585d` holds Paradox card 8.
  All 16 source cases passed. The fifth mount view timed out during shader
  linking at 90 seconds. A shader cause remains unproven. Reopen after a
  causal repair or a complete eligible visual pass, then repeat the full card.
- `origin/parked/station-shadow-chunks` at `9725dc15b` holds the shadow
  batching experiment. Compare the freight control-room wall brightness
  and interior redraw shadow primitive counts against current main, which
  already includes light fades. See the [performance notes](../builds/windows/MuddsShipyards-38e5129-notes.txt).

## Before retiring the old server

Git contains source and selected build notes. The old server has about 66 GiB
of builds and 48 GiB of work files outside normal Git tracking. Its latest
documented Windows EXE and ZIP for `0c5c373` are absent. Locate them on the
build machine or rebuild from that source when needed.

For a complete working archive, transfer `/srv/mudds-work/` privately,
including the Paradox and Katana records below. Copy desired files from
`builds/`, `artifacts/` and any Godot user profiles separately. Verify copies
before deleting originals. The project import cache can be regenerated.

- `paradox-gunner-renewal-20261116/records.tar.gz`
- `katana-network-ground-resume-20261118/records.tar.gz`

The recovery downloads prepared during migration cover selected material
only. Keep raw diagnostic records and abandoned histories private.
