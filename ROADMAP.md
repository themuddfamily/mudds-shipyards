# Development roadmap

**Playable alpha; the full game is unfinished.** Fifteen of the promised17
craft now exist in Main, including Titan, Predator, Paradox, Dynamic, Utopia and Katana
pilot checkpoints. This is implementation, not full craft qualification.
Vortex and Salyut still await their berths and Main integration. Both have
accepted standalone foundations and validated stern walking access.
Katana now has its delivered home and Main pilot checkpoint. Remaining access
work and two berth/Main integrations stay open. All36 original parent outcomes
and ten phase exit gates remain open. There is no evidence-backed completion
percentage or finish date.

**A roadmap heading is not a work assignment.** Select only a bounded child
with a filled [task card](#task-card-required-before-starting). Its result must
be observable, its pass condition fixed before work starts, and its dependencies
actually satisfied. Missing details mean blocked work, not permission to explore
indefinitely. A completed specification does not count as a completed feature.

Latest playable checkpoint: **0c5c373** — [Windows ZIP](builds/windows/MuddsShipyards-0c5c373-checkpoint.zip)
([notes](builds/windows/MuddsShipyards-0c5c373-notes.txt)). Open decks around the new
ships: Dock 05's 1 m bomber plank is a 7.5 x 16 m apron; Dock 04/05/06 landing decks
use the trunk's light-grey floor with flat painted lanes; Dock 04's container stacks
moved off the trunk edge to the outboard roller line; the Aft-to-trunk bridge is
5.15 m wide and meets Dock 04's deck without rails. Berth poses, boarding points and
launch lanes unchanged. Owning suites pass; the station-wide and roster suites fail
identically on 8c47746e5. Package startup exit 0 with one STARTUP_MENU_READY_OK. No
Linux archive. Native Windows/GPU/human gates unchanged.

Previous playable checkpoint: **a8dee8a** — [notes](builds/windows/MuddsShipyards-a8dee8a-notes.txt)
(first half of the open-decks pass).

Previous performance checkpoints: **38e5129** — [notes](builds/windows/MuddsShipyards-38e5129-notes.txt)
(fastest packaged time-to-menu 8.8 s; static shadow-caster merging held on
`worktree-agent-a404054929385f8ab`) and **c35f94a** — [notes](builds/windows/MuddsShipyards-c35f94a-notes.txt).

Previous playable checkpoint: **c7eb060** — [Windows ZIP](builds/windows/MuddsShipyards-c7eb060-checkpoint.zip)
([notes](builds/windows/MuddsShipyards-c7eb060-notes.txt)) and
[Linux archive](builds/linux/MuddsShipyards-c7eb060-linux-x86_64.tar.gz).
The normal fleet terminal cycles ten pages with actual Titan sealed-parcel
capacity4/index.8 and live aboard/free/locker stock; other craft/kinds stay UNKNOWN.
The reviewed loaded example is2/2/2; fresh custody is0/4/4.
Source13/PCK13, twenty inspected component images and fresh paired checkpoint
pass. Native Windows and mandatory human review remain OWNER-EXCLUDED/NOT_RUN;
applicable GPU/device/listening/fullrole/game gates remain OPEN.
[Scoped delivery](#titan-parcel-budget-delivered) and
[actual preview](builds/windows/MuddsShipyards-c7eb060-titan-parcel-budget-preview.png).
Main remains15craft/15homes; fullrole/finalgame/all36parents/10phases remainOPEN.

Katana's accepted safe cold restart/home preference and existing combat/service/
lifecycle remain included. [Card9 delivery](#katana-cold-recovery-current).
Its latest network-ground attempt remains [PARKED at its coordinator completion limit](#katana-network-ground-current);
that unaccepted source is archived and is not part of this checkpoint.

Katana's accepted current-pilot/once-only480m24/.38 pulse, measured braking
advantage and weaker turning/boost remain included. [Card6 delivery](#katana-combat-current).

Dynamic's previously delivered current-pilot/once-only pulse guards, target,
heat/recovery and handling proof remain included, along with its complete
service/destruction/reuse routes. [Dynamic card6 delivery](#dynamic-combat-current).
Applicable GPU/device/listening/readability/fullcraft/network gates remain open;
actual native Windows execution and mandatory human review remain owner-excluded/
NOT_RUN under the existing adopted specification, without reinstating a gate.

The earlier shared damage-audio re-entry repair remains included: the current
listener restores when a retained hero ship re-enters the tree, and damage/repair
cues remain once-only through the same rig. Its original six-source/five-packaged
proof remains recorded under [that delivery](#fleet-audio-reentry-current).

Zenith's complete modern hull/fittings now follow its existing53m/43m LOD switch,
with shared canopy and cockpit retained. Actual static geometry drops from25,472
to9,360triangles and38to34submissions. The full source/PCK component suite, all10
original rendered views and package gates pass. [Actual preview](builds/windows/MuddsShipyards-09e0ece-zenith-modern-lod-preview.png)
and [scope/failure history](#zenith-modern-lod-current). Full native/ordinary
flight, Player/Main and human/full-craft qualification remain open.

Accepted Cinder Loadmaster manifests now reach the existing seat-occupied and
manifest-ready captions through their authoritative seat receipt. Duplicate
receipts add no replay; normal role release emits once. Both complete source
and actual Windows-PCK component suites and package gates pass. Ordinary native
FIRE/full crew/COMFORT qualification remains open. [Delivery](#cinder-loadmaster-receipt-current).

Cinder Light now shows its registry speed/coasting trade-off beside complete
boarding instructions, rated role/speed/hull and observed state. Both approach
and available fit the existing card at normal fonts, without clipping. The six
original global signatures and trade-offs remain intact; Light adds its scoped
seventh contract. [Actual HUD component preview](builds/windows/MuddsShipyards-6e15126-cinder-light-choice-preview.png)
is inspected at both required sizes; it is not a station-world capture.
Full source/PCK checks and the checkpoint package gates pass.
[Delivery and retained failures](#cinder-light-choice-current).

Restarting after using Dynamic now preserves its home preference and returns the
player to supported normal station walking without a pilot claim. Its sealed
home recovery offer describes that behavior; ordinary opening/walking/boarding
still applies. Existing valid pilot/on-foot saves remain compatible. Real
committed, refused/retried and killed-partial-write restart cases pass in source
and the actual Windows PCK, preserving nondefault settings, tutorial progress
and four real unrelated Titan parcels. Full ordinary Dynamic and destruction/
reset/reuse journeys remain intact, including normal Quit and clean primaries.
Prior lifecycle/component/service content stays included. Main retains 15 usable
craft / 15 occupied homes. This delivers Dynamic card 9's limited cold continuation;
full-game save coverage, network/full-craft,
Main cold render and native/human qualification remain open or NOT_RUN.
[Reference appearance](builds/windows/MuddsShipyards-f3cf6bb-dynamic-reference-preview.png)
is copied unchanged from the accepted ec8cfda view; no new render qualification
is claimed. [Delivery and retained attempts](#dynamic-cold-recovery-current).
Earlier accepted content remains included:
Vortex now has continuous standalone stern access: operate the side hatch control,
walk the deployed ramp/vestibule/aisle to the helm approach, then walk fully back
outside and seal/reopen for reuse ([preview](builds/windows/MuddsShipyards-1816be5-vortex-access-preview.png)).
Both complete twice-repeated walking profiles pass in source and actual Windows
PCK. A measured shared descending-floor recovery error is fixed: success now
requires the actual full capsule to be clear before committing its bounded
upward correction. Vortex stays outside Main; berth, ordinary pilot seating,
production flight, passenger chairs and network qualification remain open.
Main retains **15 usable pilot craft / 15 occupied physical homes**.
Katana now joins Main as the fifteenth usable pilot craft at its own connected
home ([preview](builds/windows/MuddsShipyards-1a8c084-katana-main-preview.png)). Walk
the station and port ramp to the helm, start/fly/fire, return with Landing Assist,
let propulsion shut OFFLINE, open/release inside and walk fully down the ramp.
Two usable sorties and a third physical reboard/release pass in source and actual
Windows PCK, followed by the full station walk home and normal UI Quit.
Main has **15 usable pilot craft / 15 occupied physical homes**; all14oldercraft
and current leases remain intact. Katana comparative handling and actual target damage are now qualified by
card6 below; component/home-service card7 is also delivered. Lifecycle/full
hull-service/recovery/save/network and full craft qualification remain open.
Existing Utopia home-only chairs and other accepted pilot content remain included.
Salyut now has continuous standalone physical stern access: operate its hatch,
walk the deployed ramp and cabin aisle to the helm stand, then walk back and seal
([preview](builds/windows/MuddsShipyards-1637b51-salyut-access-preview.png)).
Two complete cycles pass at identity and elevated yaw in source and actual
Windows PCK. Salyut remains outside Main; seating, berth and Main integration
remain open. Existing Dynamic Main content remains included.
Dynamic now joins Main as the thirteenth usable pilot craft: ordinary physical
port access, two complete flight/home/OFFLINE/physical-exit sorties and fresh
reboarding pass in source and actual Windows PCK
([Main preview](builds/windows/MuddsShipyards-aae5aa8-dynamic-main-preview.png)).
Its approved pilot pulse is bound to unique source 1112; current-pilot target
damage and comparative handling now pass card6 below. Full-game recovery and
multiplayer qualification stay open.
Katana retains validated standalone physical port access and exclusive pilot
claim/release/reuse ([preview](builds/windows/MuddsShipyards-5ae5879-katana-access-preview.png));
its home and ordinary Main pilot route are now delivered; full craft qualification remains open.
Valid runtime timestamps now save and reload without a self-rejected checksum;
normal Titan shutdown persists its terminal event in source and packaged checks.
Paradox now has its ordinary Main pilot journey and occupied home berth ([production preview](builds/windows/MuddsShipyards-976824f-paradox-main-preview.png)); Main now has 15 flyable craft / 15 occupied physical berths. Its local gunner/passenger chairs now work ([interior preview](builds/windows/MuddsShipyards-86c5a90-paradox-primary-preview.png)); the pilot cannon now fires; the gunner cannon remains unfitted.

Dynamic, Utopia and Salyut now have accepted editable standalone hulls and pilot
controllers ([preview](builds/windows/MuddsShipyards-04a0de1-foundations-preview.png)).
Standalone foundations also exist for the two craft still outside Main:
Vortex and Salyut. Vortex, Katana, Salyut and Utopia standalone access is qualified;
remaining access work, two berth cards and two Main-integration cards stay open.

The ordinary Aurora outbound release driver now completes fresh Boot, physical
Halyard access/departure, canonical travel, strict landing, supported surface
walking and normal clean Quit. Full survey/reward/save/return qualification
remains open. Earlier accepted game content remains included.

Titan's bay now contains its usable candidate: walk through the physical stern
hatch/ramp to the helm, start, launch, fly, land at its own berth, shut down and
walk out. Both physical passenger chairs support local sit/stand/reseat. Four inert parcels
now load, fly home and return through physical controls with conserved cold custody.
The pilot centre cannon delivers the approved70-damage defensive shot. Localized
component damage now affects flight/fire/aim and clears through landed service.
Destroyed Titan now returns through normal recovery with conserved cargo.
The original nine craft remain available. Paired exports, three strict
startups, the actual packaged-content full pilot loop and all nine package-audit
predicates pass. Native Windows/GPU/device/human and full craft gates remain open.
Vortex standalone hull/pilot content is included, with [preview](builds/windows/MuddsShipyards-0c2f322-vortex-preview.png); it is not registered in Main. Paradox now joins Main as the twelfth usable pilot craft: its full ordinary access, two flight/home/OFFLINE/exit sorties and reboarding are included, with [production preview](builds/windows/MuddsShipyards-976824f-paradox-main-preview.png). Its local gunner/passenger chairs now work; the pilot cannon now fires; the gunner cannon remains unfitted. Katana standalone physical port access and pilot claim/release/reuse are included, with [preview](builds/windows/MuddsShipyards-5ae5879-katana-access-preview.png); its home and Main pilot checkpoint are delivered; full craft qualification remains open. Predator now joins Main as the eleventh usable pilot craft: ordinary physical access, two complete flight/strict-home/OFFLINE/exit sorties and physical reboard are included, with [preview](builds/windows/MuddsShipyards-cc38736-predator-alignment-preview.png). Solid hull/helm/eye now stay in the physical frame through turns, with solid exhaust visible OFFLINE and separate cosmetic bank/glow. Detention roles, moving cabin and full-craft qualification remain pending. Earlier accepted changes remain included in their recorded scopes.

## Current work and next selection

### Network selection readiness — 2026-11-18, no implementation selected

After delivered Titan parcel checkpointc7eb060, Dynamic card10 is the next
adopted network capability after its accepted cards1–9. Its grounded access
prerequisite shares Katana's unfinished single-helm registration and physical
handoff layer; Dynamic has no travelling cabin and current server startup omits
it from that registration. Renaming the failed ground profile does not establish
readiness or authorize a different completion limit.

The archived Katana profile completed its actual actors in140.7219257seconds
but failed the binding120second completion wait. A bounded source/timestamp
review ruled out the proposed late overlap: clientB must remain stationary for
its foreign-access refusal. Only7.460102seconds remain from that refusal to
hostA completion, so even perfect overlap leaves at least133.2618237seconds.
It cannot establish120second feasibility. Original ordered cases, actor300s,
supervisor360s and transition8s limits remain unchanged; no clock-origin,
route, assertion or case-order workaround was selected. Source of the retained
profile/results: `/srv/mudds-work/katana-network-ground-resume-20261118/records.tar.gz`.

The owner has been asked whether to approve the previously pending120→180second
completion wait or retain120 and require a demonstrated execution-cost reduction.
No answer is assumed. Until that actual gate is resolved, neither a Katana retry
nor a renamed Dynamic grounded profile is ready. Utopia card7 separately retains
its full-route300second cost gate. No production branch, worktree or engine was
created for this readiness check. This finding is not a delivered game capability;
all prior failures, allowances, costs and acceptance requirements remain intact.


<a id="owner-allowance-reset"></a>

### Owner allowance reset — 2026-11-18

**Latest owner renewal: 2026-11-18 19:40:26 UTC.** Every task still unfinished
receives **0 corrections used** against its last positive approved correction
limit, or **one** if none was recorded. This globally supersedes older current
counts in this roadmap and linked cards for active, parked, failed, blocked and
gated work. Apply once per unfinished task or shared family; branches, retries
and splits do not replenish it. Record this renewal separately when selecting a
task; preserve its historical usage and closeouts.

The unfinished station shader task and Katana card10 family each receive
**0/1 used**, as do other unfinished tasks with an approved limit of one.
Completed Torrent boarding-time, pilot-budget, collision-footprint and other
accepted deliveries are excluded. Preserve failures, source archives, actual
elapsed costs, dependencies, causal reopening conditions and acceptance gates.
Active deadlines and original test/journey caps remain unchanged; resumed
parked work requires a fresh bounded all-in window. The pending Katana
120→180second completion-wait proposal remains unapproved. This reset starts no
tests or retries and declares no task passed or ready.

Earlier reset history (superseded current counts remain historical):

**Previous owner renewal: 2026-11-18 17:44:42 UTC.** Every task still unfinished
receives **0 corrections used** against its last positive approved correction
limit, or **one** if none was recorded. This applies globally to active, parked,
failed, blocked and gated work, superseding older current counts in this roadmap
and linked cards. Completed tasks are excluded. Apply once per unfinished task
or shared family; branches, retries and splits do not replenish it.

The active station shader task receives **0/1 used**; its earlier16:00:18-renewal
**1/1** is historical. Its **16:55:58→18:25:58 UTC** all-in window remains fixed.
Parked Katana card10 receives **0/1 used**, shared across10a/10b; its pending
120→180second completion-wait proposal remains unapproved. All other unfinished
work, including Arrow, Utopia, Vortex, Salyut and unfinished normalized-role
family work, receives this renewal under its existing shared limit. Completed
pilot-budget, collision-footprint and other accepted deliveries stay completed;
their historical allowance usage is unchanged.

Preserve failures, archives, actual elapsed costs, dependencies, causal reopening
conditions and acceptance gates. Active deadlines and original test/journey caps
remain unchanged. Resumed parked work requires a fresh bounded all-in window.
This reset starts no tests or retries and declares no task passed or ready.

**Previous owner renewal: 2026-11-18 16:00:18 UTC.** Every unfinished task receives
**0 corrections used** against its last positive approved correction limit,
or **one** if none was recorded. This supersedes all older current counts in
this roadmap and linked cards, including active, parked, failed, blocked and
gated work. Completed tasks are excluded. Apply once per unfinished task;
branches, retries and task splits do not grant another reset.

The active collision-footprint task receives **0/1 used**; its existing
**15:24:57→16:54:57 UTC** all-in window remains fixed. The parked Katana card10
family receives **0/1 used**, shared across10a/10b; its13:57:23 renewal's **1/1**
is historical. Its pending120→180second completion-wait proposal remains
unapproved. All other unfinished tasks receive this global reset under their
existing limits, including shader, Arrow, Utopia, Vortex and Salyut work.
Completed rated-budget/handling deliveries, Cinder role-choice deliveries and
Katana cards8/9 remain completed and are excluded.

Preserve prior failures, archives, elapsed costs, dependencies, causal reopening
conditions and acceptance gates. Active deadlines and original test/journey caps
remain unchanged. Resumed parked work requires a fresh bounded all-in window.
This reset starts no automatic tests or retries and declares no task passed.

Subsequent shared normalized-role family use: the pilot-budget96→070 production
validation repair consumed **1/1** under this renewal. Earlier unused counts
remain historical; see [the accepted pilot delivery](#fleet-pilot-budget-current).

Earlier reset history (superseded current counts remain historical):

**Previous owner renewal: 2026-11-18 13:57:23 UTC.** Every task unfinished at this
renewal receives **0 corrections used** against its last positive approved limit,
or **one** if none was recorded. This globally supersedes older current counts
in this roadmap and linked task cards, including active, parked, failed, blocked
and gated tasks. Completed tasks are excluded. Apply once per unfinished task;
branch changes, retries and splitting tasks do not grant another reset.

Preserve historical counts, failures, archives, actual costs, acceptance checks,
dependencies and causal reopening conditions. Active deadlines and original
test/journey caps remain unchanged. Resumed parked work requires a fresh bounded
all-in window; this renewal supplies the authorization formerly needed solely
for an exhausted allowance. It starts no tests or automatic retries.

The active typed rated speed/hull budget task receives **0/1 used**; its
**13:38:01→15:08:01 UTC** window stays unchanged. The parked Katana card10 family
received **0/1 used**, shared across10a/10b, then consumed **1/1** in the resumed
attempt below; its prior **1/1** remains historical,
and the initial-home landing/dock repair and full acceptance gates remain.
Completed Cinder Bomber/Hauler role-choice deliveries and Katana cards8/9 are
excluded. Every other unfinished task receives this global renewal under its
existing limit, including parked shader, Arrow, Utopia, Vortex and Salyut work.

Earlier reset history (superseded current counts remain historical):

**Previous owner renewal: 2026-11-18 11:53:45 UTC.** Every task unfinished at this
renewal receives **0 corrections used** against its last positive approved limit,
or **one** if none was recorded. This globally supersedes older current counts
in this roadmap and linked task cards, including active, parked, failed, blocked
and gated tasks. Completed tasks are excluded. Apply once per unfinished task;
branch changes, retries and splitting tasks do not grant another reset.

Historical counts, failures, archives, actual costs, acceptance gates,
dependencies and causal reopening conditions remain unchanged. Active deadlines
and original test/journey caps remain fixed. This reset starts no automatic retry.
The active Katana card10 family receives **0/1 used**, shared across10a/10b;
its **11:21:46→12:51:46 UTC** window remains unchanged. Completed Katana cards8
and9 are excluded. All other unfinished tasks receive this global renewal.

Earlier reset history (superseded current counts remain historical):

**Previous owner renewal: 2026-11-18 08:57:09 UTC.** Every task unfinished at this
renewal receives **0 corrections used** against its last positive approved limit,
or **one** if none was recorded. This globally overrides older current counts
in this roadmap and linked task cards, including active, parked, failed, blocked
and gated tasks. Completed tasks are excluded. Apply once per unfinished task;
branch changes, retries and splitting tasks do not grant another reset.

Preserve historical counts, failures, archives and actual costs. Original
acceptance checks, test/journey caps, dependencies and causal reopening conditions
remain binding. Active deadlines stay unchanged; resumed parked work requires a
fresh bounded all-in window. This reset starts no tests or automatic retries.

Current Katana card8 receives **0/1 used**; its **08:39:13→10:09:13 UTC**
window remains unchanged. All other unfinished tasks receive the same global
reset under their existing limits, including parked station-panel shader,
Arrow complete-static LOD, Utopia card7, Vortex card3 and Salyut card3.

Earlier reset history (superseded current counts remain historical):

**Previous owner renewal: 2026-11-18 05:27:05 UTC.** Every task unfinished at this
renewal has **0 corrections used** against its last positive approved limit,
or **one** if none was recorded. This applies globally to active, parked,
failed, blocked and gated tasks, overriding earlier current-used counts in
this roadmap and linked task cards. Completed tasks are excluded. Apply once
per unfinished task; branch changes, retries and task splitting grant no
additional reset.

Preserve all previous counts, failures, source archives and actual elapsed
cost. Original acceptance checks, per-test/journey caps, causal reopening
conditions, dependencies and external inputs remain binding. Active deadlines
are unchanged; resumed parked work still needs a fresh bounded all-in window.
This renewal starts no tests and declares no task passed or ready.

Current Dynamic card6 receives **0/1 used** under this renewal; its existing
**05:19:32→06:34:32 UTC** window remains unchanged. Parked station-panel shader,
Arrow complete-static LOD and Utopia card7 each receive **0/1 used**. This is
an allowance update only; historical closeouts below remain unchanged.

Earlier reset history (superseded current counts remain historical):

**Previous owner renewal: 2026-11-18 03:44:02 UTC.** Every task still unfinished
at this renewal receives **0 used** against its last positive approved correction
limit, or **one** if none was recorded. This includes active, parked, failed,
blocked and gated tasks, including tasks that consumed allowances since the
previous renewal. Completed tasks are excluded. Apply this renewal once per
unfinished task; retrying, branching or splitting work does not replenish it.

On resumption, record this renewed count and a fresh bounded all-in window under
the existing budget rules. Preserve previous failures, source archives, actual
elapsed cost, historical allowance counts, original acceptance checks and
per-test/journey caps. Actual causal reopening conditions, dependencies and
external inputs remain binding. This reset starts no tests and marks no task
passed or ready; no further approval is needed solely for an exhausted allowance
or expired historical window.

This renewal applies globally to all unfinished tasks, including parked, failed,
blocked and gated tasks. Their effective current count is **0 used**, regardless
of older task-card counts; their last positive approved limit is retained, or
one if none was recorded. All completed tasks are excluded, including Dynamic
lifecycle card8, Dynamic cold recovery card9, Cinder Light role-choice, Cinder
Loadmaster receipt captions and Zenith modern-airframe LOD. Older counts below
and in linked cards are historical where superseded by this renewal.

At this renewal, unfinished Arrow complete-static LOD, Utopia card7 and the
active station-panel shader cold-five-view task each receive **0/1 used**.
Arrow and station-panel shader each consumed **1/1** under the 01:39:01 renewal;
those counts remain historical. Arrow's no-image render failure and Utopia's
execution-cost gate remain binding. The active station-panel task retains its
existing **03:22→04:52 UTC** window and all original acceptance checks; this
reset does not extend an active deadline. Shared fleet audio re-entry repair is
completed and excluded, alongside the other completed tasks listed above.

Earlier reset history:

The previous renewal was **2026-11-18 01:39:01 UTC**. Arrow subsequently
consumed **1/1** for the directed-extrema correction and remains parked after
its original 110-second no-image capture failure. Station-panel shader
subsequently consumed **1/1** for the mapped material-family correction and is
still awaiting runtime acceptance. Both counts are historical under the latest
reset; prior failures, source archives and actual costs remain attached.

The previous renewal was **2026-11-17 23:37:41 UTC**. Arrow subsequently
consumed **1/1**; that count is historical. Cinder Loadmaster receipt captions
and Zenith modern-airframe LOD subsequently completed and remain closed.

The previous renewal was **2026-11-17 21:35:22 UTC**. Utopia card7 consumed
**1/1** before this reset. Dynamic cold recovery card9 and Light role-choice
were subsequently delivered with **1/1** each and remain completed.

The previous renewal was **2026-11-17 18:58:40 UTC**. Utopia card7 and
Cinder Light role-choice subsequently consumed **1/1** each; those counts remain
historical. Dynamic lifecycle card8 was completed under that renewal and stays
completed.

The previous renewal was **2026-11-17 16:53:33 UTC**. Counts consumed since
then, including Dynamic lifecycle card8's **1/1 used**, remain historical.
At the 18:58:40 renewal, that then-unfinished card received **0/1 used**;
its lease-loss blocker and unmerged status were retained until its later delivery.

The previous renewal was **2026-11-17 05:12:56 UTC**. At that renewal,
the then-active Salyut card2 received **0/1 substantive corrections used** while
retaining its existing **05:55:44 UTC** deadline. Its later accepted result is
recorded below; completed work is excluded from the latest reset. Parked tasks
were eligible for a fresh bounded window when selected. Counts subsequently
consumed under that renewal remain historical.

The previous renewal was **2026-11-16 21:02:44 UTC**; its consumed counts remain
historical.

The owner reset correction allowances for **all unfinished tasks**. Each task
then received **0 used** against its last positive approved limit, or **one** if no
positive limit was recorded. Completed tasks are excluded. This is one reset
per unfinished task, not a reset on every retry or new branch. Aurora received
**0/2** at this reset and used **1/2** for the accepted outbound renewal below;
its previous **2/2** remains historical fact.

This authorization supersedes older exhausted-allowance permission requirements
throughout this roadmap, the backlog and linked task records. On selection,
record a fresh bounded all-in window under the existing budget rules; do not ask
again solely because the historical allowance or deadline was exhausted.
Preserve all prior failures, source and cumulative cost. Original acceptance
checks and per-test/journey caps, causal reopening conditions, dependencies and
external inputs remain binding. No task becomes PASS or READY merely from this
reset. Historical records below and in archives remain unchanged.

<a id="titan-parcel-budget-delivered"></a>

### Titan sealed-parcel capacity and handoff — DONE,c7eb060

Accepted source **c7eb060c14709254e00f635f1e6025628fadd4dd**, merged via **f7bd0c92b60383d0f24c0733ba192f2b2861c14c**, is in pushed Main.
The normal fleet terminal now cycles ten pages. Its new parcel page separates
Titan repair-kit parcel capacity4/index.8 from live aboard/free/locker stock.
The reviewed loaded example is2/2/2; fresh custody is0/4/4. Physical supply-locker
load1 and parcel-hold return1 retain their original authority. Other craft/kinds
remain UNKNOWN; cargo stays missing and fullrole NOT_QUALIFIED. These inert
parcels are not healing/currency/general cargo. All prior nine pages remain.

Complete source13/PCK13 pass: nine original300s focused suites, both complete
JoyX/E controller routes900inner/960outer, TitanMain300 with normal UI Quit and
actual primary clean_shutdown/clean/session_ended/conserved parcel pair, plus
TitanCustody120. Original routes/cases/caps/waits remain. Twenty actual10page
component images were inspected from the actual ordinary Titan2/2 snapshot;
[page10 preview](builds/windows/MuddsShipyards-c7eb060-titan-parcel-budget-preview.png).
Fresh paired exports, strictstartup3, equal1613maps/five runtime changes/noUIDclass,
exactLinux6members/modes/ELF/ZIPbytes/audit9/eightpublished artifacts pass.
This is software component/input proof. Native Windows and mandatory human
review remain OWNER-EXCLUDED/NOT_RUN; applicable GPU/device/listening and
fullrole/fullcraft/game/all36parents/10phases remain OPEN. CI stays off.

The initial b7fb3afd Main attempt failed38.920s on valid JSON whole floats
compared directly with live integer Dictionaries. Actual saved4.0/0.0 versus
live4/0 reproduced unequal Dictionary comparison; strict whole0..4 normalization
in858ce39 is the one charged production correction. Both independent reviews
approved the measured cause and retained guards. A later858 gameplay pass was
rejected by an incorrect external final-primary2/2 oracle: current and archived
prior runs end4/0 while the earlier loaded snapshot is2/2. The helper now checks
bounded whole quantities/conserved4, with strict clean-state gates unchanged.
That wrapper-rejected run remains archived and was not backfilled as a pass;
the full same-source Titan journey was rerun from a fresh profile and passed.
All failures, raw logs and actual costs remain charged to this card.

A final routine label reconciliation removed the hardcoded HOME E caption:
cargo supports named Interact on remapped keys/controllers, so the header is
binding-neutral. Prior858 source/images/exports remain historical; finalc7eb060
received its own complete required validation. This changes no cargo/input
behavior and does not replenish or consume another substantive correction.

Actual through cleanup 80.07335383minutes;
prior family 246.38729093 retained. Deadline21:20:01
remains fixed; docs/push/final audit elapsed is recorded afterward. Renewal19:40:26
allowance 1/1; historical costs/failures retained.
Archive **93094939bytes/1495members**, SHA256
**64b6fa31e773bad582b0e701f8b13ebe77657a83ad77713a4263c3627533cc07**; all members/eight published hashes verified. Paradoxc743
retained; parked station and pending Katana gates unchanged.

<a id="torrent-boarding-budget-delivered"></a>

### Torrent default home physical-E boarding observation — DONE,3a5ae0e

Accepted source **3a5ae0ed7e791905fa93bfaa13c85e8522c261cf**, merged via **f4673df2758155c4710b54f957045064ed95aa20**, is in pushed Main.
The first qualifying fresh healthy OFFLINE/default closed-canopy Torrent home
handoff records actual consumed physicalE→final settled-pilot monotonic time.
Source observed **2.447813s**; actualWindowsPCK observed
**2.446412s**. These are software-route observations,
not hardware/human speed guarantees or authored-duration sums. Normal exit
retains the valid receipt for fleet terminal page09; other14craft/unobserved/
definition-only rows stay UNKNOWN/unscored. Reset/lifetime/currentness fencing
and detached JSON-safe rawseconds/cost1/(1+s) remain explicit.

Complete source11/PCK11 pass exact markers/exit0/raw0/fourguards: nine retained
suites300s each plus both complete original productioninput sorties900inner/
960outer. JoyX remains unmeasured; physicalE follows the full ordinary flight/
home/exit route and actual console interaction/pages. Source/PCK snapshots are
separate; packaged output does not overwrite pinned source capture input.
Durations(seconds): `{"packed": {"packed-boarding": 35.135, "packed-boarding-observer": 71.848, "packed-bomber": 4.76, "packed-console": 77.268, "packed-controller-production": 58.892, "packed-differentiation": 38.727, "packed-heat": 8.023, "packed-hud": 22.631, "packed-migration": 12.716, "packed-paradox-primary": 18.652, "packed-registry": 4.25}, "source": {"boarding": 41.921, "boarding-observer": 78.763, "bomber": 5.931, "console": 84.615, "controller-production": 67.201, "differentiation": 45.231, "heat": 9.027, "hud": 28.396, "migration": 18.246, "paradox-primary": 19.902, "registry": 5.334}}`.
All18 actual9page×1280/1920 component images were viewed, using unchanged
pinned post-exit input/eightpostdraw/privateX11/Forward+/Dummy. Page09/1280
is the [actual preview](builds/windows/MuddsShipyards-3a5ae0e-torrent-boarding-budget-preview.png).
No whole-world/native/device/human qualification is claimed.

Fresh paired exports, strictstartup3, equal1613maps/fourruntimechanges/noUIDclass,
exactLinux6members/modes/extractedELF/ZIPbytes/audit9/eightpublished artifacts
pass independent review. Main15craft/15homes/all17handling/nine role contracts
and prior8pages remain. Fullrole staysNOT_QUALIFIED; otherboarding/function/
crew/firepower/utility/skill/final17/fullcraft/network/game/all36parents/10phases
remainOPEN. NativeWindows/mandatoryhuman OWNER-EXCLUDED/NOT_RUN; applicable
GPU/device/listening/readability remainOPEN. CI off. Parked station and pending
Katana120→180 gate are unchanged.

Window18:10:15→19:40:15UTC90minutes remains fixed. Actual through cleanup
80.38409207minutes; prior family
163.16750740minutes preserved. Final docs/push/audit cost is
recorded afterward, not assumed on budget. Owner17:44:42 allowance ends
0/1; historical counts/failures remain retained.
Archive `/srv/mudds-work/torrent-boarding-budget-20261118/records.tar.gz`: **73480373bytes/1025members**,
SHA256 **ac303662adbc9584c9ed98b60c4b54a9107f0ed8170df7ab7b5b737921467792**. Every member and all eight published hashes are
verified before cleanup; unique unaccepted Paradoxgunnerc743 remains protected.

<a id="torrent-boarding-budget-current"></a>

#### Historical frozen Torrent card and interim observations — closed by delivery above

Current source candidate **9e908cbde6299f038494a84ac87908bed33edbd2** passes
all9changed-script syntax checks and the complete actual E-input Boot/authored
Torrent sortie/normal home exit/ground walk/physical fleet-console9pages+wrap in
**79.074s** (55assertions, exit0/one marker/raw0/fourguards). The first actual
handoff observation is **2.460511s**, positive monotonic ticks39354317→41814828;
this is one software-route observation, not human/native-device timing. Actual
post-exit detached snapshot SHA256
**3edb26444036f8f2c75388abf4a97f2f5c422ae9c7e1b359c92d074ff7947349**.
The exact final console fixture fails accepted117c specifically on missing
boarding data after its normal dispatch (35.089s/allguards), with no parser or
missing-API surrogate; its unchanged fixture bytes are reused transparently.
Earlier compiler/local-caller failures are retained; only typing/new-caller node/
threshold route repairs occurred, no production semantic correction. Latest
17:44:42 shared-family allowance remains0/1. Original JoyX full route, remaining
source suites,18component images and all package/export gates remain pending.
No new playable build or Main source integration is claimed.

Goal/contract: existing normalized-role boarding_time requirement in docs/design/FLEET_VISUAL_GRAMMAR.md#normalized-role-budget-contract. One Torrent craft/function member, not all15 boarding qualification or final role balance.
Result: after the first qualifying ordinary default physical-E home handoff and normal exit, fleet terminal's normal Interact cycle exposes a ninth page with observed seconds and cost index1/(1+seconds). Other craft/unobserved/default-definition-only rows remain explicit UNKNOWN/unscored; no guessed zero/authoring-duration sum. Eight existing pages/15names/states/font/geometry/legacy data/normal remapped input hint retained; all9pages wrap. Raw observation is not a guarantee of human boarding speed.
Candidate/start: clean117c7e207203c19b2e5de37a54c73a6367ad7e84, freshprofile healthyTorrent OFFLINE at authoritative occupied home, closedcanopy/unpiloted/realplayeronfoot/defaultcontrols/defaultauthored.65open+1.1boarding+.65close. FIRSTMAPPING18:10:15UTC; definition18:25:15; hardALLIN18:10:15→19:40:15UTC90minutes includes allcode/checks/images/exports/review/push/archive/cleanup/docs/finalaudit. Owner17:44:42 sharedunfinishednormalizedrolefamily0/1, completedpilot16:00usage1historical, priorfamily163.1675074minutes retained. No newallowance/deadline fromsplit.
Owner/files: oneHIGH implementer owns exactly9existingGDs: scripts/game/game_flow.gd; scripts/ships/fleet_rated_budget.gd,fleet_role_registry.gd; scripts/interaction/fleet_registry_console.gd; tests/fleet_role_registry_test.gd,fleet_role_differentiation_test.gd,fleet_registry_console_production_test.gd,boarding_confirmation_game_flow_test.gd,controller_physical_sortie_test.gd. IndependentHIGH lifecycle/resource/UI/source/image/package reviewer; ROOTonlyengines/release/integration. NoHeroShip/inputauthority/claim/timing/flight/weapon/collision/pose/UID/class/schema/newvalidator changes. Production observer+consumer only. No nestedagents.
Dependencies: acceptedMain15/15homes, currentTorrent closed-canopy handoff, existing Boot/authored/defaultInput-backed complete controller sortie and fleetterminal handling/footprint/pilot pages. No native physical-device or human qualification claimed; sourceevent synthesis establishes software route only. PendingKatana120→180 proposal remainsunapproved. Stationrender candidate8e8 remainsparked/unmerged; no dependency on it.

| Case | Exact setup/action | Required endpoint |
| --- | --- | --- |
| Observer admission | Fresh default healthy fullhull/components/Engine.time_scale1/OFFLINE Torrent at exact occupiedhome/rigid dock transform, closedcanopy, unpiloted/unseated supportedplayer; normal real input E reaches admitted final _on_interact_requested boarding branch | Capture monotonic event/start ticks with one consumed nonEcho E token matching currentinteractbinding, not walking/spawn time. Bindexactcraft/player/home/transition/component/tree lifetime. No staging ordirectboard qualifies ordinary proof. JoyX and direct_board_ship remain unsampled for this literalE member. |
| Pending/completion | Existing unmodified .65 canopy opening, Player1.1boarding, actual boarding_completed, .65 canopyclosing, then current-generation physicalseat/piloted START_ENGINES andbusyfalse | Until final settledpilot completion UNKNOWN/no numericfield. Then positivefinite monotonic seconds exactly(end-start)/1e6, one first valid receipt. Never sum durations or use delta/physics ticks. No handoff/flight behavior changed. |
| Refusal/stale/lifetime | Existing component fixture negatives: noinput/direct_board_ship, reserved/wrongcraft/opencanopy/damaged/nonhome/nonOFFLINE/nondefaulttiming, cancellation/generationreplacement, reset/destroy/Mainorcraftdetach | No fabricated completion or overwrite. Pending token invalidated on invalidgeneration/actor/seat/lifecycle; completed sample survives ordinary exit/phase changes for console access, but not true ship/component/tree lifetime reset. Getter read-only/deepcopies. Full oldfixture cases remain. |
| Source data/normalization | GameFlow detached get_boarding_time_budget_source(candidate) through optionalfourthboarding_source on existingRegistry/Resource; actualliveidentity/currentreceipt | Only exactTorrent measured sample carries rawseconds/unit s/cost/unit_scale1/source and1/(1+s). Wrongidentity/destroyed/malformed/nonfinite/zero/negative/types UNAVAILABLE/unscored. Missing definition/liveobservation UNKNOWN withno inventedquantities. Boarding_time missingcategory erased only for measuredrow; remainingcategories/fullroleNOT_QUALIFIED preserved. |
| Consumer/atomicity | Normal full existing console physicalwalk/Interact; ninepages+wrap, defaultrefresh/legacy snapshots; malformed nested/offpage fields andJSONroundtrip/detachedmutation | All15names/states fit existing16lines/font40/.0016/screen. Validate everyrow/boardingpayload before changingpage/text/sequence/retainedsnapshot. Badunits/direction/source/raw-index/identity/types/status/context/ticks refuseatomically; finite1e-12 JSONconsistency. Eightpriorpages preservevalues. |
| Ordinary positive/currentcontrol | Full existing controller_physical_sortie_test.gd --production-input-route --boarding-budget-observer uses physicalKEY_E ONLY at boarding, Boot/authoredtuning/defaultsampler/originalroutes; separately original --production-input-route JoyX | All original47assertions/cases/defaultprofile/innerwaits/guidance/normalfullsortie retained, newobserverassertions countedexplicitly. Evariant measuresfirstqualifyinghandoff andwritesactualpost-exitfleet snapshot viaexplicitabsoluteoption forpagecapture; JoyXvariant staysunmeasured. No new Sandbox/all15journey or shortenedflight substitute. Each ordinary900s inner/960s outer per existing rolecontract; original settings-reentry300 unchanged/unselected. |
| Source | Freshimport120; all9editedGDsyntax90each; full original registry/console/HUD/differentiation/boarding/heat/migration/Paradoxprimary/Bomberintegration300each plus BOTH complete productioninput routes900/960 | Exit0/exactoriginalmarkeronce/raw0/source-cache-HEAD-clean guards. Originalmarkers/cases/profiles unchanged. Newassertionsinexistingfixturesonly. Source ordinaryE actualsnapshot andactualtickreceipt preserved. Independentcode/source review beforeexport. |
| Old control | Exactfinalconsolefixture against acceptedbase117c | Compile old APIs and fail first observed missing boarding payload afterordinaryE, not parser/missingAPI surrogate. Original300/caps/fourguards; earlyguard preventsnewAPIparse dependency. |
| Images | Existing sourcefixture component-only branch beforeMainload, pinnedactual post-exit E-route snapshot; privateX11/Forward+/Dummy/originalcamera/eightpostdraw300 | All9pages×1280/1920=18actualimages inspected/pinned; rowbounds/names/font/defaultsettings unchanged. Raw snapshotSHA staysunchanged. Newpage09/1280 actualpreview. Component/readabilitysoftware scope only; noMainworld/native qualification. |
| Packaged/checkpoint | Actualsource11+images/sourceGO then clean pairedsafeexports300internal/360outer/trustedtemplates and strictstartupWinPCK60/Linux300/extracted300 | Eachstartup exit0/exactoneSTARTUP_MENU_READY_OK/raw0, exactLinux6members/modes/ELF/WinZIP. Same11fullfixtures fromactualWindowsPCK/sourceemptycwd/path with exactcommittedfixturegraphs/literaltestpathrelocation+entryguard only; both900/960ordinaryroutes retained. ActualPCK E observation/console readout, no raw productionfallback. |
| Package/close | Completeequal1613Win/Linuxmaps with reviewed4runtimeGDCdelta+metadataonly/noUID/class change;9auditpredicates/8artifactfiles/newactualpreview/notes; independentPACKAGE_GO | Allactualgatespass orwholecardparkedunmerged. AcceptedC containedpushedmain; exactremote/worktreeCAScleanup afterverifiedarchiveallmemberhashes; retainParadoxbranchc743. Recordactualnew+cumulativecost/allowance. Full36parents/10phasegates/nativeWindows/mandatoryhumanNOT_RUN/applicableGPU-device-listening/fullrole/fullcraft remainOPEN. CIoff. |

Stop: firstunexpectedfailure stopsdependents; exactoperands/cumulativecost decision beforecause-backed substantivecorrection (max1 undercurrentrenewal). Routinecompiler/caller/incorrectassertion repairs withinunchangedwindow/caps allowed withoutpermissions. Independentabort/reap/inputrelease; allGodotDummy/headlessorprivateX11. NoUIactualmeasurementpromise withoutordinaryEreceipt. NoDownloads/CIactivation/nativequalification. Anyundeliveredunique source bundle verifiedrestorable beforetaskrefdeletion. No automaticnexttask scheduledatclose.

<a id="station-panel-shader-resume-current"></a>

### Station panel cold five-view rendering — PARKED, unmerged8e8e521

#### Current-owner diagnosis — 2026-11-18, NO_CAUSE_GO

A single instrumented replay on **88c966811e72a58e839b5288906905687ace4e5d**
restored the exact33 parked paths over accepted main1781d5209, with no overlap
with subsequent accepted changes. Import passed20.556s. Independent review
verified that removing only stage logging and the read-only census restores the
original capture bytes: all five views, cameras, frames, Titan opening proof,
1280×720 output and90s cap were preserved. Audio was Dummy on private X11/GLES,
Mesa25 llvmpipe, fresh shader caches; no user desktop or native GPU qualification.

The diagnostic again exited124 after91.865s with four actual PNGs and no success
marker. All four source/HEAD/clean/non-shader-cache guards passed. Main add ended
at32.224s, census ended33.206s (5714owners/676materials/24textures), first view
began66.981s, and mount settling began80.256s. Current GL trace recorded64457draws,
236programs, one context/thread and no program-ID reuse. Completed instrumented
call totals: DRAW21.054s, COMPILE2.123s, LINK8.222s, USE0.049s. Trace overhead is
not isolated; these figures do not qualify rendering or native performance.

The last event was COMPILE_BEGIN for current shader668, GLSL SHA256
`3ca012ff4e45b0a7386da3a1d492847bae7d38edec842e4f7a290f46fa71f04b`.
It had no attachment, material UBO, world transform or draw identity. Related
current shaders662/665 compiled the same material body in15.282/13.397ms;
programs660/663 had not drawn either. Many shader variants were being generated
in the mount phase. A timeout landing inside one compile therefore does not
prove a hung shader or sole material bottleneck. The native feature family still
matches14materials/241owners. Other completed expensive draws remain candidate
only or ambiguous; decoding more custom uniforms would not demonstrate a repair.
Independent causal review returned **NO_CAUSE_GO**. No production correction,
source9/PCK9 qualification, uninstrumented capture, export or new checkpoint was
attempted. Latest playable remains **3a5ae0e**. This is diagnosis, not delivery.

Reopen only with a current expensive call linked to its exact production
producer and a specific mathematically equivalent optimization addressing the
measured cost. Compile-only attribution must preserve the actual program/material
association before a draw; the existing GL draw census cannot identify a material
that has not drawn. Neither shader668's unfinished call, old program583 nor an
unchanged GL-only replay satisfies that condition. Original full gates remain.

First mapping19:34:22UTC; fixed all-in deadline21:04:22UTC, stopped early when
attribution was insufficient. Latest owner19:40:26 renewal remains **0/1 used**;
historical station178.98383205minutes and separate Mainprobe22.5129993minutes
remain charged. Actual cleanup and final docs/push/audit cost are recorded in
`/srv/mudds-work/station-panel-current-owner-20261118/closeout.json`.

Verified archive: `/srv/mudds-work/station-panel-current-owner-20261118/records.tar.gz`,
**200681137bytes/1784members**, SHA256
`715ba25a8bd84f4e103a508f79531e6a10133b232ecd9ae64844c51dc65717da`.
Every payload hash was reread; its self-contained current candidate bundle was
restored in an independent bare repository with strict/full fsck and entire-tree
plus33owned-blob equality. The failed source remains archived rather than merged.
Owned branch, import ref, worktree and processes were removed after verification.
Only unique unaccepted Paradox gunner branchc743 is retained. All36parents/10phase
exits and native/human/full-craft gates remain open; GitHub Actions stays disabled.

#### Earlier source qualification and failure

The complete original nine source suites passed on
**8e8e521421eb97e6bd013173b6b25dd5f2d1ee11**, including full Titan **217.139s** and actual
clean_shutdown/clean/session_ended. Triplanar1564/45/243/1276,
7couriers/35bindings/214-134batches and exact allocation contracts pass.
Full playability44.512s includes15craft/333shapes/6993samples, no Observation or
Salvage intrusions, and the narrowly declared two Titan rail joins. The rendered
source capture separately proves the actual2.48m visible Titan opening.

The original fullMain cold-five-view source capture nevertheless **FAILED**:
exit124 after91.865s at the unchanged90s cap, success marker absent. Only
berth-overview/spur-approach/default-chase/crew-interior PNGs exist; mount-closeup
is missing. All source/HEAD/clean/non-shader-cache guards pass. Four images do
not qualify the five-view gate. Exports, all9 actualPCK fixtures, PCKcold5 and
checkpoint/package acceptance are **NOT_RUN**. No candidate production changes
were merged; latest playable remains070ed59. No source-only delivery is claimed.

Both independent source-cost reviews found no demonstrated remaining draw/program/
shader operand cause. The older CabinetStatus program583 candidate mapping came
from a different Operations-camera probe, not this mount capture. Reopening
requires bounded attribution of the current timed draw/program to exact source,
GLSL and cost through the existing owner instrumentation; another blind cold/warm
replay, timing-only redistribution or feature/frame/camera/cap cut is insufficient.
Historical failed captures, all actual source results and prior source are retained.

The renewed17:44:42 allowance ends **0/1 used**;16:00:18 production identity repair
**1/1** remains historical. Original16:55:58→18:25:58UTC window was not extended.
Actual through verified cleanup **71.80258552minutes**;
prior station105.49452028333333minutes, cumulative through cleanup
**177.29710580minutes**, plus the separately charged
22.5129993minute historical Main probe. Final docs/push/audit cost is recorded
separately in closeout.json after actual completion.

Archive `/srv/mudds-work/station-panel-shader-resume-20261118/records.tar.gz`: **251810345bytes/
1604members**, SHA256
**63080c0143df8c4b0a403ac3a82246391050ca2b747dd1d676de867807cdb087**. The self-contained candidate bundle was restored
in an independent bare repository, strict/full fsck passed, and the entire tree
plus33owned blobs matched. Every archive member was rehashed before exact-tip
owned branch/import-ref/worktree cleanup; no owned engines remain. Only the
existing unaccepted Paradox gunner branchc743 is retained. All36parents/10phase
exits and applicable full-game/native/GPU/device/listening/readability gates stay
OPEN/NOT_RUN. CI remains disabled.

#### Historical frozen resume card and interim observations

Goal: SAME unfinished station-panel shader task, full original Main cold-five-view outcome. Resolve construction-time allocation identity rejection, then all original source/PCK/render/checkpoint gates. A diagnostic report or source-only pass does not deliver this card. Latest owner16:00:18 renewal supplies0/1 for this unfinished shader family; historical1/1 counts and105.49452028333333minutes remain. Separate Mainprobe22.5129993minutes stays charged separately. No allowance from newbranch/restore/split. Latest owner17:44:42 renewal gives this unfinished shader task0/1; earlier16:00:18 usage remains historical. Unfinished normalized-role family work receives the same global reset once; completed pilot-budget delivery remains unchanged. No Katana wait-limit approval.

Firstmapping16:55:58UTC, definition deadline17:10:58; hard ALL-IN **16:55:58→18:25:58UTC,90minutes** including restore/mapping/diagnostic/code/allgates/export/reviews/mergepush/archive/ownedcleanup/docs/finalaudit. Base9e3fb349bb013f06e6d64b7e9bb8920838821350. Restore exact33 archivedpaths af5a29888f755b8f96bad14b14ac55a79cf3a84d against70b0301902fe03d052244733607e96503727bed6 using verifiedbundle/diff; no overlap with later accepted Main paths (checked). Preserve all currentgameplay/pilotbudget8pages/current15craft/homes/source authority and all accepted changes.

Causal prerequisite now measured on5dbf: Aft observed49 materialIDs resolve to
frozen38 native sources with13 proxies; Habitat39 resolves to frozen34 with8
proxies. All34 actual Habitat rejected matches have equal recipes/room/LOD/layers
and canonical sources; only live native/proxy equality fails. Independent causal
GO authorizes the one strict identity repair, preserving physical/allocation
truth and old constants. The16:00:18-renewal **1/1 used** for this repair is historical;
latest owner17:44:42 renewal resets this unfinished task to **0/1 used**;
all source/render/package acceptance remains pending. No deadline/cap change.

Current clean candidate **8e8e521421eb97e6bd013173b6b25dd5f2d1ee11** has
passed full playability in **44.512s**, exit0/one marker/raw0/fourguards. Routine
fixture reconciliation preserves the declared two Titan rail joins and general
.002m intrusion threshold. Headless MultiMesh readbacks were measured as identity,
so headless checks explicitly prove authored inputs; both original rendered
source/PCK captures must separately prove actual post transforms and2.48m opening.
The old nine-craft/157-shape literal is extended to the accepted fifteen-craft/
333-shape roster from independent accepted footprint records; all original nine
counts,7×3 sampling,6993samples and clearance bounds remain. No production geometry
changed. Earlier failed fixture attempts/raw operands remain retained. Remaining
source suites, both original cold-five captures and all packaging gates are
pending; this is not a delivered checkpoint. Latest17:44:42 allowance remains0/1,
with16:00:18 production repair1/1 historical; original18:25:58 deadline unchanged.

Owner/files: root restores33exactpaths (owned-restoration-paths.json), ownsallengines/release/integration. OneHIGH implementer owns diagnostic-only scripts/world/station_route_registry.gd plus production allocation/binding correction within restored world files and existing station_panel_material_binding_test.gd; no other runtime scope. Diagnostic route-registry print is removed/reverted before accepted candidate. Root may own exactdisjointintegrationfiles after actualcause if required. OneHIGH independent review protects original allocation semantics, PBRmath, lifecycle, complete gates. No recursiveagents/no agentengines. Original2newshader/2newscript/focusedtest UIDs restoredexact, not regenerated or invented. No newvalidators/schema/version/testfamilies.

| Case | Setup/action | Required endpoint |
| --- | --- | --- |
| Causal reopening | Restore prioraf5 on currentbase, add temporary diagnostic ONLY immediately after existing station_route_registry::_register_module validate_contract(module), print existing local invalid contract with actualmodulepath/id and nested audit_report/performance_contract/errors. One full original triplanar fixture180s/headless/Dummy; no second audit call/no renderer | Exact actual synchronous rejecting report retained with source/cache/HEAD/clean guards. Expected original known triplanar failure/census may remain; no acceptance credit. No production repair until this report identifies the actual violation and an independent semantic review accepts a cause-backed correction preserving original contracts. Unresolved cause stops/parks, no blind render replay. |
| Production correction | Repair exact demonstrated allocation/binding identity cause; remove diagnostic instrumentation | Preserve actual authored-source allocation identity and actual render/proxy identity truthfully, original module/courier rosters/counts, lifecycle/fallback/cleanup. Do not hide extra physical allocation or weaken an audit to pass. Single substantive correction consumes1/1 when applied; original source/caps/deadline fixed. |
| Source import/syntax | Clean corrected commit; import120 and changedGD checkonly90each | exit0/raw0/cleanHEAD; original restored26GDs plus any measured necessary existing producer correction checked. No engines on mutable candidate. |
| Binding | Full existing station_panel_material_binding_test.gd120, marker ^STATION_PANEL_MATERIAL_BINDING_TEST_PASS$ | All retained source/proxy/cache/unsupported/late/detach/reentry/teardown/family/canonicalidentity cases plus smallest regression for exact measured defect; no case cuts. |
| Station7 | Full triplanar180/STATION_TRIPLANAR_MATERIAL_TEST_OK; finish120/OK station_surface_finish_profile_test; playability300/STATION_SURFACE_PLAYABILITY_TEST_OK; door120/STATION_DOOR_TEST_OK; activity180/STATION_OPERATIONS_ACTIVITY_TEST_OK; activitymesh120/STATION_OPERATIONS_ACTIVITY_MESH_SHARING_TEST_OK; edge120/STATION_STRUCTURAL_EDGE_TREATMENT_TEST_OK | exit0/marker1/raw0/fourguards. Preserve1564/45/243/1276 ordinary/scale roster,7couriers/35bindings and214/134batches; moduleallocation/identity/geometry/light/door/allold contracts unchanged. Prior1529/45/243/1241/231/151 remain historical failures, not revised expectations. |
| Full Titan | Existing default tests/game_flow_titan_integration_test.gd300, GAME_FLOW_TITAN_INTEGRATION_TEST_PASS | Full original ordinary journey, exit0/marker1/raw0/fourguards and actual primary safe_start_recovery clean_shutdown/crash_recovery clean/lastsession_ended. No shortened/staged substitute. |
| Cold source5 | Exact archivedcapture-berth.gd recipe, fullMain/defaultHUD, stockMesa25/privateXvfb explicitx11/GLESopengl3_es/Dummy/disablevsync/freshshader-user-configcache; total90s | All5actual1280x720 PNGs berth-overview/spur-approach/default-chase/crew-interior/mount-closeup, originalcamera/FOV60 explicit/defaultchaseactualshipFOV/poses/eightframes retained. exit0/onePARADOX_RENDER_CAPTURE_OK/raw0/fourguards. All5root+independentview; no partial4pass or newhardware/native qualification. |
| Material parity | Source/render review | Preserve geometry/lights/grain/registeredalbedo/normal/separaterough/ORMAOmetal/mipmap/filter/repeat/normalstrength.32/sharpness4/fourthpowermath/clearcoatfamilies/.18-.48/emissionenergy1.45/doorUVphase/nativeBRDF/scalarcolor/source_color/physical-light-unitguard/culling. NativeRIDs untouched; unsupportedfuturefeatures staynative. No feature/quality/light/backend/camera/frame/cap cuts. CabinetStatus owner mapped, isolatedcost/solecause unproven. |
| Export/startup | Independent source+all5imageGO, existing safepairedexports300internal/360outer/trustedprivateWindows template | Clean exactsource; strict --startup-check WindowsPCK60/Linuxdirect300/extracted300 each0/exactoneSTARTUP_MENU_READY_OK/raw0. No fixedquitframes asproof. |
| ActualPCK9+5 | Samefull9fixtures/originalcaps and actualTitanprimary from sourceemptycwd/path with --main-pack actualWindowsEXE; literalexternaltestpathrelocation+entryguard only, no inlining | Allmarkers/0/raw0/fourguards/isolation1; exactcommittedfixturegraphs/allmemberSHAs. Samefreshcold5view90 andall5actualPNGsviewed, not assumed equal tosource. No rawproductionfallback. |
| Package/closure | CompleteequalWinLinuxmaps/intended33pathdelta+actualnecessaryfix/reviewedmetadata/explicitnewUIDclassmaps, exactLinux6members-modes-extractedELF/ZIPbytes/audit9/eightlocalfiles, actualnewpreview/notes/independentPACKAGE_GO | Acceptedtip containedpushedmain; allarchive members/hash/sourcebundle verified before exactCASownedref/worktree/process cleanup. Keepoldfailedarchive immutable. ProtectParadoxc743f585d0a70beb0e6100b34a47147d16280e08. Rootonlyarchive+closeout afterfinaldocs/push/audit; actualnew+cumulativecost and renewedcounter recorded. |

Proof root /srv/mudds-work/station-panel-shader-resume-20261118. Diagnostic prior/source and corrected candidate kept separate. Firstunexpectedfailure stops dependents; exactcause/cumulativecost decision before correction. Routinecompiler/caller/incorrectassertion fixes keep allendpoints/caps/deadline; no exhaustedallowance retry. No Source/render/packagePASS untilperformed. NoDownloads/CIactivation. NativeWindows/mandatoryhuman OWNER-EXCLUDED/NOT_RUN; applicableGPU/device/listening/readability/fullcraft/network/game/all36parents/10phasegates OPEN. Full original source/render/PCK outcome required or wholecard parked/unmerged, with newsource verifiedarchive/ownedcleanup.

<a id="fleet-pilot-budget-current"></a>

### Actual pilot-weapon budget and live fleet pages — DONE,070ed59

Source **070ed5950468f6ad5a09203667789fcb874e130f** delivers the complete currentMain PILOT
reporting member of the existing [normalized role contract](docs/design/FLEET_VISUAL_GRAMMAR.md#normalized-role-budget-contract).
Exactly10 existingGDs changed:7 runtime owners (HeroShip, Paradox, Bomber,
FleetRatedBudget, Registry, GameFlow, Console) and3 existing fixtures. Changes
are additive read APIs/report construction/consumer only; no fire, registration,
combat authority, tuning, collision, pose, claims, UID/class/newfile/schema changes.
Normal physical E cycles the retained5 pages plus3 pilot pages and wraps. All15
names/states fit the unchanged3.76×1.46screen/font40/.0016/16lines. The new
[preview](builds/windows/MuddsShipyards-070ed59-fleet-pilot-budget-preview.png)
is the reviewed actual page06/1280.

GameFlow reads the actual registered weapon profile only after current sourceID,
faction and exact production registration match. Both Torrent combat34 and
tutorial50 trigger budgets are retained, with the existing phase rule selecting
which is displayed. Range is resolver range, not aiming convergence; scatter
uses trigger damage. HeroShip supplies healthy firing constraints from existing
runtime values; native heat retains.28/1/.50/1/.35 provenance. Paradox has no
inherited heat. Bomber is payload-only:80damage/900m/1s/four-round initialcapacity,
refill only on pilot retake, never the unrelated.85s rated cooldown. MainKatana
stays fitted; Predator is explicitlyUNARMED without fabricated numeric weapon.
Warmup is distinct from engine spool. Ordinary ammunition is explicitly
unbounded/normalized1 with no Infinity/fakezero; finite4 normalizes4/5. Required
operators1 is a cost axis. This is configured capacity, not current stock,
readiness or guaranteed-hit information.

| Fixed acceptance | Actual result |
| --- | --- |
| Static preflight | First96 import passed20.596s; independent review caught early heterogeneous comparisons, two incorrect Bulwark oracle keys and exact normalized float equality. All records retained. Corrected clean070 guards types/adds direct and nested negatives, uses actual stable IDs and the existing1e-12 normalized-only JSON tolerance. No thresholds/caps or source fields rounded. Independent STATIC_GO. |
| Exact old control | Exact final console fixture on old8344 compiles old APIs and fails actual missing pilot budget after normalE in35.072s, not parser/missingAPI; four guards retained. |
| Source9 | registry 5.276s, console 80.34s, hud 28.369s, differentiation 45.453s, boarding 41.766s, heat 8.936s, migration 18.252s, paradox-primary 19.751s, bomber 5.576s. Syntax10 and all9 full suites pass original outer300s/innercases (including Paradox180), original markers, exit0/raw0/fourguards. Independent literal15/current registered-profile/thermal/ammo/context/JSON/free/legacy/atomic checks retain all earlier routes and invariants. |
| Component16 | First accepted15-row sequence1 snapshot SHA702df90c8e02bb1e89ede79130b73a98244d552a97f544caee9f54b0ce9f1c26. Separate39.305s capture uses that unchanged exact input and productionConsole only beforeMainload, privateX11/Forward+/softwareVulkan/Dummy/originalcamera/eightpostdraw. All16 actual8page×1280/1920 images root+independently viewed and byte/hash/dimension pinned. |
| Actual WindowsPCK9 | registry 4.287s, console 73.035s, hud 22.354s, differentiation 44.065s, boarding 39.47s, heat 8.813s, migration 14.268s, paradox-primary 19.029s, bomber 5.424s. Same full exact fixture graphs, literal path relocation+entryguard only, all source/adapted SHAs pinned; original outer300/innercases/markers, exit0/raw0/fourguards/isolation1, no inlining or raw production fallback. |
| Fresh checkpoint | windows-export 28.665s, linux-export 26.498s, windows-payload-startup 30.513s, linux-direct-startup 25.748s, linux-archive-startup 25.489s. Trusted privateWindows template, strictstartup3 each exit0/exactoneSTARTUP_MENU_READY_OK/raw0. Complete equal1613maps, exactly7 runtimeGDC changes/82 typednode_ids-only scenes, zero added/removed/UID/class changes. ExactLinux6members/modes/extractedELF/ZIPbytes/audit9/eightlocalfiles and independentPACKAGE_GO. |

Accepted work merged/pushed before cleanup. Every archive member was byte/hash
verified before ownedworktree/ref/process cleanup. Archive `/srv/mudds-work/fleet-pilot-budget-20261118/records.tar.gz`:
**45946953bytes/769members**, SHA**7f72a743148d3ada66175aec2993af43dd34fccfca4a42648b99da4ac3411418**.
Actual through verifiedcleanup **41.76615432minutes**,
plus prior family118.49901433333334 => **160.26516865minutes**
cumulative. Finaldocs/push/audit cost is retained in closeout.json. Original
**16:10:36→17:40:36UTC,90minutes** all-in window remained fixed. Shared owner16:00:18
allowance ends **1/1 used**: the combined96→070 production validation repair
consumed one allowance; the Bulwark oracle correction was routine fixture work.
No unexpected runtime test failure occurred. The initial cleanup draft classified
this as0/1; closeout.json preserves that historical classification and corrects
the final count separately. Archive/history/cost are unchanged; no branch/split reset.

Every fullrole status staysNOT_QUALIFIED: 7 live-footprint or8 definition-only missing categories; firepower_and_range remains missing because crew weapons are unsourced.
Handling16/13indices/3feel, complete live15 footprints/all9contracts/current15homes
are retained. Fullcrew/firepower/utility/vector/boarding/skill/metadata/final17
balance/fullcraft/network/game/all36parents/10phaseexits remainOPEN. NativeWindows/
mandatoryhuman OWNER-EXCLUDED/NOT_RUN; applicableGPU/device/listening/readability/
worldrender OPEN. CI disabled/noDownloads. Katana120→180proposal pending/unapplied;
no unaccepted Katana source merged. Retained exception work/paradox-gunner-1116,
exactc743f585d0a70beb0e6100b34a47147d16280e08: unique unaccepted gunner source,
no worktree, preserved.

<a id="fleet-collision-footprint-current"></a>

### Actual enabled-root collision footprint and fifth fleet page — DONE,167aee6

Source **167aee6ca724553ad9150d95cd8afa004f9653b8** extends the existing FleetRatedBudget,
registry factory, GameFlow and physical console. Exactly7 existingGDs changed:
4 runtime owners and3 existing fixtures; no UID/class/newfile/physics/shape/
pose/authority/stat changes. Normal E now cycles the existing4 handling pages
plus COLLISION span/height/length and wraps, retaining all15 names/states and the
original screen/font/16lines. New [preview](builds/windows/MuddsShipyards-167aee6-fleet-collision-footprint-preview.png)
is the independently reviewed actual page05/1280 image.

The production report reads every actual enabled direct rootCollisionShape3D:
box corners, actual convex points and analytic cylinder/sphere/capsule extrema.
It ignores disabled shapes and rejects invalid/unsupported/null/empty/singular
geometry as a whole. It does not use art, a primary box or virtual landing
clearance; Jovian's disabled ramp clearance is excluded. Matching live healthy
craft and proper rigid root are required. Snapshot bounds/count/identity are
JSON-safe detached scalars; no live object references. Shape count is metadata,
not another UI column. Metres use cost indices1/(1+x). Definition-only17 stay
UNKNOWN/missing8; valid actualMain15 are MEASURED/missing7. Every full-role
status remains NOT_QUALIFIED.

| Fixed acceptance | Actual result |
| --- | --- |
| Exact old control | Final console fixture on old4487 compiles old APIs and fails actual missing footprint after normal E in34.735s, not parser/missingAPI; original guard records retained. |
| Source | Clean167 syntax7 and all5 full suites: registry5.341s, console38.274s, HUD28.468s, differentiation45.084s, boarding41.729s. Original300s caps/markers, exit0/raw0/fourguards. Literal independent geometry, all15 live support-point unions, frozen/JSON states, malformed atomic refusal, legacy, normalE5+wrap and existing routes pass. |
| Component images | First accepted15-row sequence1 snapshot SHA3abb64cf8089552cd631d28bf9cff47d445680cd9513b8b3c7788b83b2e2804c. Separate35.302s production-console-only capture beforeMainload, privateX11/Forward+/softwareVulkan/Dummy/eightpostdraw. All10 actual5page×1280/1920 images root+independently viewed and byte/hash/dimension pinned; input unchanged. Fifth page2.456×1.408m fits original3.76×1.46m. |
| Actual Windows PCK | The same5 full fixtures pass original300s caps/markers, exit0/raw0/fourguards plus exact isolation marker. Literal graph path relocation/entryguards only; no inlining or production source fallback. |
| Fresh checkpoint | Clean paired exports, trusted privateWindows template and strictstartup3 each exit0/exactoneSTARTUP_MENU_READY_OK/raw0. Complete equal1613maps, exactly4 runtimeGDC changes plus reviewed typed-node_ids-only scenes, zero added/removed/UID/class changes. ExactLinux6members/modes/extractedELF, ZIP bytes, audit9/eightlocalfiles and independent PACKAGE_GO. |

Accepted work merged/pushed before cleanup. Entire record archive verified by
all-member byte/hash comparison before owned worktrees/local/remote ref/process
cleanup. Archive `/srv/mudds-work/fleet-collision-footprint-20261118/records.tar.gz`: **31379279bytes/707members**, SHA
**6f29259b017a11e41d4b3abd2bf8f52a403a6604feb1b59593633f5b618e8089**. Actual through verified cleanup **44.68048410minutes**,
plus prior family73.07255108333334 => **117.75303518minutes** cumulative;
final documentation/push/audit cost is retained in closeout.json. The original
**15:24:57→16:54:57UTC,90minutes** all-in window remained fixed. Owner16:00:18
renewal ends **0/1 used**; prior13:57:23 count0/1 stays historical. No unexpected
runtime failure or substantive correction. No test/journey cap relaxation.

CurrentMain15/15homes, handling16/13indices/3feel and all9contracts remain.
Fullcomponent-consequence/repair/firepower/cargo/crew/support/boardingtime/skill/
role-capabilitymetadata/final17 balance,
fullcraft/network/game/all36parents/10phaseexits remain OPEN. NativeWindows/
mandatoryhuman remain OWNER-EXCLUDED/NOT_RUN; applicableGPU/device/listening/
readability/wholeworld rendering remain open. CI disabled. Katana's120→180
completion-limit proposal remains pending/unapplied; no unaccepted Katana code
merged. Retained branch exception: `work/paradox-gunner-1116`, exactc743f585d0a70beb0e6100b34a47147d16280e08,
unique unaccepted gunner source, preserved without a worktree.

<a id="fleet-handling-pages-current"></a>

### Complete authored handling and four-page fleet terminal — DONE,89b53a8

Accepted source **89b53a87d96c91ee7a224faac11310c1b54382d4**, integrated and pushed
through **f8e77ad56b01f3f50ccdedd24a998622b94a468f**. This completes the authored
rated-handling function of the [full-role contract](docs/design/FLEET_VISUAL_GRAMMAR.md#normalized-role-budget-contract).
Actual function/role/utility/demand metrics and final balance remain unfinished.

The existing FleetRatedBudget Resource copies all16 actual ShipDefinition fields
with raw units and provenance. Ten benefit and three cost axes use full-precision
x/(1+x) or1/(1+x), fixedunit1. Flight assist, cosmetic bank and mouse-turn clamp
are undirected raw feel values with no invented index. Passive drag uses actual
acceleration units m/s2; throttle/assist use1/s. Null/invalid definitions remain
explicitly invalid; public snapshots detach. All17 authored definitions source
the data; Main remains15craft/15homes. All nine role contracts, six original
signatures,13-axis non-dominance,14of16 distinctness and Cinder cards are unchanged.

Normal Interact(defaultE) cycles four pages and wraps: speed/hull/boost/thrust;
yaw/roll/brake/drag; thrustmult/landinglimit/spool/rated profilecooldown;
throttle plus3FEEL RAW fields. Each page keeps all15 names/states, units,
RATED/page/RAW-INDEX0..1/INTERACT:NEXT labels, and the original3.76×1.46screen,
font40/pixel.0016/16lines. Direct refresh stays on the current page. Every
field, including off-page values, validates before committing page/text/sequence/
snapshot; malformed/live-reference/identity/unit/direction/nonfinite/normalization/
missing-field/false-feel-index inputs refuse atomically without advancing.
All-budget-absent legacy snapshots retain exact status-only text and page.

Every full-role status remains **NOT_QUALIFIED**, with the8 actual-role missing
categories explicit. Only the3 now-sourced rated categories were removed. No
zero substitute, overall score, pair qualification, actor/control/stock/berth/save/
network change or Vortex/Salyut Main registration. Three runtime scripts and
three existing fixtures changed; Registry policy, UID/class metadata and authored
stats remain untouched.

| Frozen proof | Actual accepted result |
| --- | --- |
| Full source5, original300 caps | Registry2.714s; ordinary console36.539s; HUD28.978s; differentiation45.394s; boarding41.535s. Each exit0/original marker once/raw0/source-cache-HEAD-clean guards. |
| Physical four-page consumer | Original outside4.6stage/actual walk/ordinary interaction, four pages+wrap/defaultrefresh/all15states and berth/regen conservation. Glyph widths2.7376/2.7936/2.896/3.136m and height1.408m fit the unchanged3.76×1.46screen/font40/.0016/16lines on every page. |
| Exact old control | Exact final console fixture on olda906 (accepted0c runtime) fails actual missing14handling fields after ordinary E in34.883s, with no parser/missing-API substitute and all four guards. New API checks are guarded after completeness. |
| Actual component pixels | First accepted15-row snapshot, sequence1/SHA766bb51e094f6ce6e526bcb85a33665ef4f9e7651fe091cf45db423412e1bcdd, written only after full console case succeeds. Separate33.643s command renders productionConsole only before runtimeMainload, samecamera/eightpostdraw at all4pages×1280/1920. All8 actual images independently viewed and byte/hash/dimension pinned; snapshot unchanged before/after. PrivateX11/Forward+/softwareVulkan/Dummy, no world/native qualification. |
| Actual Windows-PCK5 | Registry2.525s; console29.767s; HUD22.678s; differentiation38.879s; boarding35.022s. Original300caps/cases/markers, exit0/raw0/fourguards/isolation1. Exact committed external fixture graphs, only literal test-path relocation+entry guards, every original/adapted SHA checked; no inlining or raw-source fallback. |
| Fresh playable build | Clean Windows27.713s/Linux26.514s exports, owned300s/outer360 and trusted private template. StrictstartupWin30.213s/Linux25.536s/extracted25.547s each exit0/exactone STARTUP_MENU_READY_OK/raw0. Complete equal1613maps, exactly3GDCchanges/82typed-node_ids-only scenes, zero added/removed/UID/class changes. ExactLinux6members/modes/extractedELF, ZIPEXE+notes, audit9 and8current repo-local files accepted. New preview is the reviewed page01/1280 pixels. |

Initial36887 static review found missing visible0..1 labels and use of a later
refreshed capture snapshot;89b53 fixes those before any Main trial. No unexpected
runtime failure or substantive correction occurred; allowance remains **0/1**.
Six changed scripts pass current-pin syntax. Independent source/image and final
package review accept89b53. Every automated engine uses Dummy and headless or
privateX11 with owned abort/reap/input release. CI remains OFF; no Downloads.

Basea9063341547422dc50ebc388d5f08c3ef3bf6806, first mapping14:50:04UTC, original
hard all-in **14:50:04→16:20:04UTC,90minutes** unchanged. Retain latest13:57:23
unused0/1 from the accepted initialResource member; no reset from branch/split.
Prior initialResource cost **38.74157571666667minutes** retained. Actual through
verified cleanup **28.783894minutes**, cumulative
**67.525470minutes**; final docs/push/verification stay billed
to this window and are recorded in the task closeout. Verified archive:
`/srv/mudds-work/fleet-handling-pages-20261118/records.tar.gz`,
**30,754,826bytes/700members**, SHA256
`c4eb2b2bf2cd24c45f2d9e748fda4cbbbf32983d0ba7ddc3facb29c65baff82a`. Every member rehashed before owned worktree/process/
exact-tip local+remote branch cleanup. Only protected unaccepted Paradox gunner
c743f585d remains as a branch exception; Katana's separate gate proposal remains
unapplied/parked and no code from that candidate is included.

**Still OPEN:** actual firepower/range, cargo/crew/support, component consequences/
repair, footprint, boarding time, skill-demand/full-role metadata, final17 balance,
fullcraft/network/game/all36parents/10phase exits. NativeWindows/mandatoryhuman
remain OWNER-EXCLUDED/NOT_RUN; applicable GPU/device/listening/readability/whole-
world render gates remain open. This closes authored handling, not those gates.

<a id="fleet-rated-budget-current"></a>

### Typed rated speed/hull budget and live fleet-terminal columns — DONE,0c429cb

Source **0c429cbed6667cdabc3e424a667af5ae5415e155**, integrated and pushed through
**1991ee85044754ee81581f881aafd1abc7b14851**. This delivers the initial real Resource
and live consumer in the [normalized full-role contract](docs/design/FLEET_VISUAL_GRAMMAR.md#normalized-role-budget-contract),
not the complete role vector or balance qualification.

FleetRatedBudget copies actual ShipDefinition maximum_speed/maximum_hull into
typed finite positive fields. Public snapshots are detached and retain identity,
raw m/s/hull-point values, benefit direction, unit1 and full-precision n=x/(1+x).
Null/invalid definitions are explicitly invalid. All17 authored definitions
support the subset. GameFlow supplies its actual15 rows to the existing physical
FleetRegistryConsole, which displays raw values and three-decimal indices beside
every inherited name/state. Legacy all-budget-absent snapshots keep their exact
old presentation; mixed/malformed/object-bearing/foreign-ID/wrong-unit/nonfinite/
raw-index mismatches refuse atomically. No handling, weapons, geometry, saves,
stock, berth, regeneration or network authority changes.

Every full-role status remains **NOT_QUALIFIED**, with all11 missing-dimension
categories explicit. No zero substitutes, overall score, pair qualification or
registration of Vortex/Salyut in Main. All nine existing role contracts, original
six global signatures, non-dominance, minimum14of16 and Cinder cards remain intact.

| Required observation | Actual accepted result |
| --- | --- |
| Full source5, original300s caps | Registry2.774s; physical console35.436s; HUD28.411s; differentiation45.088s; boarding42.072s. Each exit0/original marker once/raw0/source-cache-HEAD-clean guards. |
| Ordinary physical terminal | Same outside-reach stage, actual walk/normal E, all15 current states and definition-backed values, berth/regen conservation and all original cases. Actual glyph1.8448×1.408 fits unchanged3.76×1.46screen, font40/pixel.0016/16lines. |
| Exact old control | Exact final console fixture on clean0ef8 baseline fails actual missing rated data after ordinary E in35.312s; no parser/missing-API substitute. Four guards pass. Reused only after proving final fixture bytes and baseline identical. |
| Separate component images | Full console case writes its first actual accepted15-row snapshot after passing. Snapshot SHA7655dd118f17faeaa5c8291d301a988075b331fd8328d5e6aabf28e73939ae1a is pinned before/after a separate30.867s capture. Production terminal only, privateX11/Forward+/llvmpipe,1280/1920/eightpostdraw; both images inspected without clipping. No Main/world/native claim. |
| Actual Windows-PCK5 | Registry2.720s; console29.324s; HUD22.210s; differentiation38.649s; boarding34.787s. All original300caps/cases/markers, raw0/fourguards/source-isolation1. Exact committed external fixture graphs; only literal test-path relocation and entry guards, every original/adapted hash checked. |
| Playable checkpoint | Clean Windows27.710s/Linux25.858s exports; owned300s export supervision/outer360 preserved. Trusted private template. Strict startup Windows30.409s/Linux25.593s/extracted25.848s each exit0/exact-one STARTUP_MENU_READY_OK/raw0. Complete1613-entry maps equal: new Resource GDC/remap, three existing GDC changes, one UID/class addition and82 typed-node_ids-only scene changes. ExactLinux6members/modes/extractedELF, ZIP EXE+notes, audit9 and eight published files reviewed. |

The initial3938568 registry run failed in **2.713s** because its fixture referenced
nonexistent vortex_new_design/salyut_new_design resource paths. Dependents stopped;
0c429cb corrects only those references to the actual provisional definitions,
retaining coverage of all17 definitions and every prior case. This routine
fixture repair changes no production
behavior and consumes no substantive correction. All raw failures remain archived.
Seven changed scripts pass syntax checks; unchanged-script reuse is tied to exact
committed blobs. Independent source/image and package review both accepted final0c429cb.

First mapping **13:38:01UTC**, original hard all-in window
**13:38:01→15:08:01UTC,90minutes** unchanged. Latest owner13:57:23 renewal ends
**0/1 substantive corrections used**; earlier11:53:45 count0/1 remains historical.
Actual through verified archive/worktree/ref/process cleanup **36.258094minutes**;
final documentation/push/verification remain billed to that same window and are
recorded in the task closeout. Verified archive:
`/srv/mudds-work/fleet-rated-budget-20261118/records.tar.gz`, **29,955,036bytes/713members**, SHA256
`5d8de31363ae7a34a856afa1e3cc49eea04ce3a80f014b215af5eebaf6ad4efb`. Every member was rehashed before owned cleanup.
Task branch local/remote absent; both worktrees and owned processes removed.
Only protected unaccepted Paradox gunner c743f585d remains as a branch exception.

**Still OPEN:** full normalized role vector, actual function/utility/firepower/
crew/footprint/boarding-time/skill-demand consumers, final17 role/balance pairs,
ordinary full-craft/network/game, all36 parents and10 phase exits. NativeWindows/
mandatoryhuman remain OWNER-EXCLUDED/NOT_RUN; applicable GPU/device/listening/
readability/whole-world rendering remain open. Latest allowance renewal does not
waive any parked task's causal reopening conditions.

<a id="cinder-hauler-choice-current"></a>

### Cinder Hauler live role-choice and ninth registry contract — DONE,51a2a98

Accepted source **51a2a981d828ed21a48583c1c006c52fb959ec84**, integrated/pushed
via **1ee15f414c17750a8821cf82a964ac9e71b2d988**, ships in checkpoint51a2a98.
Hauler approach/available now show **HULL & LOW DRAG // SLOW SPEED / THRUST**,
complete Cinder Cargo Hauler identity, original instruction,64M/S BASE /
MAX HULL220 ratings and actual observed shape/state. Facts are sourced from
accepted speed64/hull220/thrust14/drag1.5; no tuning, cargo/crew or gameplay
permission changes. Drag1.5 is below Bomber1.8/Light3; hull220 exceeds Light110
but remains below Bomber240. Speed64/thrust14 are below both siblings, while
Jovian56 preserves the original global minimum-speed signature. Hauler's drag
minimum has explicit Cinder-sibling scope. All original six globals, Light/
Bomber exact views/signatures, non-dominance/minimum14of16 and17profiles remain.

**All three Cinder choice/registry members are now delivered:** Light6e15126,
Bomber9f88df6 and Hauler51a2a98. The existing role registry now has all nine
original/Cinder contracts. This does not close the full seventeen-craft typed
role-budget resource/vector, actual utility/function or complete craft acceptance.

All four full source and all four actual exported-PCK suites pass original300s
caps/exit0/exactone originalmarker/raw0/source-cache-HEAD-clean guards.
Actual seconds: source registry2.521/HUD28.671/differentiation44.977/boarding41.942;
PCK2.564/22.454/38.640/34.941. Full malformed/foreign/mismatched/nonfinite facts
fall back without diagnostics or authority mutation. Both Hauler states fit all
six existing viewport/scale cells, unchanged396×112/base16/11fonts/1pxbody
limits, no ellipsis/overlap/scroll; every Light/Bomber/default case remains.
Two actual1280/1920 available-card images atUI1/eightpostdraw were inspected.
Component HUD setup only, not a full Main/native readability qualification.

Exact committed external fixture graphs preserve methods, dependencies,
assertions and caps; only test-resource path relocation and entry source guards,
with all original/adapted member hashes pinned. Final registry fixture on old
6e31 base fails the actual missing Hauler contract in2.618s, exit1/marker0,
no parser/missing-API substitute, all four guards. No unexpected positive trial
failure occurred; owner11:53:45 allowance ends **0/1 used**.

Fresh exports27.608/25.551s; strictstartupWin31.365/Linux25.399/extracted25.396s
all exit0/raw0/exactoneSTARTUP_MENU_READY_OK. Complete equal1611maps,3intended
runtime GDC changes/82typednode_ids-only metadata/noUID/class changes, exact
ZIPEXE+notes/Linux6members+modes+extractedELF and existing audit9/eightpublished
repo-local artifacts pass independent source/image/package review. Main remains
15craft/15homes. Owned worktrees/processes/exact-tip local+remote task refs are
cleaned; protected Paradox gunner remains. Katana10a source stays unmerged.

Original all-in **13:07:26→14:07:26UTC,60minutes** retained; actual through
verified cleanup **25.993014minutes**,
with finaldocs/push/verification billed to the same window. Frozen card/raw/
source/PCK/capture/package records archived at `/srv/mudds-work/cinder-hauler-choice-20261118/records.tar.gz`
(**23,402,388bytes/491members**, SHA256
`d41364e5fae257a460174d52fa2e560dd3d1bcae3ec94892d2578fd297ae8e38`); every member rehashed before
worktree/ref cleanup. No completed child receives another reset.

Full normalized resource/vector/firepower/utility/footprint/boardingtime/skillfloor,
final17balance/fullcraft/ordinaryworld/network/game/all36parents/10phase exits
remain OPEN. NativeWindows/mandatoryhuman remain OWNER-EXCLUDED/NOT_RUN;
applicableGPU/device/listening/readability gates remain open. CI stays disabled.
No parked Katana/shared dock-state correction or automatic retry is included.

<a id="cinder-bomber-choice-current"></a>

### Cinder Bomber live role-choice card — DONE,9f88df6

Accepted source **9f88df6da7da3741b0fa22a0e70eed87f20897b2**, integrated/pushed
via **c32d5aef2d437a96cbb51a5a442a382150547b25**, ships in fresh checkpoint9f88df6.
Approach/available now show **TOUGH HULL & BRAKES // SLOW TURN / FIRE**, complete
Cinder Long-Range Bomber identity, original instruction, literal72M/S BASE /
MAX HULL240 facts and actual observed shape/state. Rated hull240/brake28/yaw28/
roll34/cooldown.85 come from the existing definition; no tuning or authority
changes. Hull/turn/cadence signatures compare the explicit Cinder sibling group.
Braking28 exceeds Hauler22 and is below Light40: no maximum-braking claim.
The original six global signatures/non-dominance/minimum14of16 and Light's
small-band speed signature/exact cards remain. Registry now has eight role
contracts; Hauler's contract and the full normalized resource remain OPEN.

All four full source and all four exact exported-PCK suites pass their original
300s caps, exit0/exactone originalmarker/raw0/source-cache-HEAD-clean guards.
Actual seconds: source registry2.684/HUD29.279/differentiation45.982/boarding41.778;
PCK2.764/22.189/38.097/34.606. Both Bomber states fit all six existing viewport/
scale cells with unchanged396×112card/normal16/11fonts/1pxbody tolerance,
no ellipsis/overlap/scroll. All original/Light cases run before two actual
1280/1920 available captures atUI1/eightpostdraw; both inspected. These are
production HUD component images, not ordinary Main/native qualification.
Exact external fixture graphs preserve methods/dependencies/assertions/caps,
with only literal test-path relocation and entry source isolation; every
original/adapted member is hash pinned. No helper inlining or new test family.

Fresh paired exports26.511/25.308s; strictstartupWin30.110/Linux25.448/extracted
25.748s, all exit0/raw0/exactoneSTARTUP_MENU_READY_OK. Complete equal1611maps,
intended3GDC changes and82typednode_ids-only metadata/noUID/class changes,
exactZIPEXE+notes/Linux6members+modes+extractedELF and existing packageaudit9
pass independent source/image/package review. Eight actual repo-local artifacts
are published; Main15craft/15homes/all17profiles remain intact.

Initial9744f7231 registry passes2.479s, then HUD fails27.845s because an Array
source_axes is compared directly to Dictionary. Sole substantive correction
9f88df6d validates Bomber field/nested-axis types and keeps ordinary fallback;
all original cases retained. Root's separate split --output-dir invocation
mistake was corrected to the unchanged --output-dir=/abs caller convention.
Exact final registry fixture fails old5be79 base at actual missing Bomber
role contract in2.459s, no parser/missing-API substitute, all four guards.
Prior raw/failures/costs remain. Owner11:53:45 allowance ends **1/1 used**.

Conservative all-in window **12:32:05→13:32:05UTC,60minutes** retained; actual
through verified cleanup **28.681353minutes**,
with final docs/push/verification billed to that same window. Frozen contract,
source/PCK/capture/raw/package records and every hashed member are archived at
`/srv/mudds-work/cinder-bomber-choice-20261118/records.tar.gz`
(**31,331,363bytes/693members**, SHA256
`4c6e436262cb408c33681916ccbcb20a24dadbe72a88601f7e2af1f1f618b6f1`). Owned worktrees/processes/exact-tip
local+remote branch cleanup is complete. Protected Paradox gunner remains.

Only this visible UI member is closed. Full normalized role budget/vector,
actual function/utility/firepower/footprint/boarding-time/skill-floor/final17
balance, Hauler/other Cinder/fullcraft/ordinaryworld/network/game/all36parents/
10phase exits remain OPEN. NativeWindows/mandatoryhuman retain OWNER-EXCLUDED/
NOT_RUN; applicableGPU/device/listening/readability remain open. CI stays OFF.
Parked Katana10a and its1/1 allowance/initial-dock reopening conditions are
unchanged; no source from that unaccepted candidate is merged.

<a id="katana-network-ground-current"></a>

### Katana card10a — network ground access and physical pilot handoff, PARKED / completion-limit decision

**Latest candidate82e21e1a57f45e659255d5d79f946771faeeed3f is NOT merged.**
The complete source ground run fails its canonical coordinator wait in236.873s,
exit143/marker0, despite all three actual game actors finishing their routes,
recording no failures and exiting0. Their PIDs978952/979129/979148 are absent.
Source/cache/HEAD/clean guards all pass. This is partial runtime evidence,
not an accepted source suite or playable checkpoint.

Actual playing host and both remote pilots completed the required physical
station/port/ramp/helm approach, opening/claiming/sealing, supported inside release,
full walkout and outside closure, reciprocal peer observations, ownership
refusals and exact other14craft/homes conservation. Actor check counts51/66/69
are recorded only to identify those receipts. The coordinator begins its inherited
**120s client.done wait after both clients reach Main-ready**. Client A's actual
ready1795012599.160284→done1795012739.882210 is **140.721926s**: A retains its actor
until B's sequential turn and reciprocal observations finish. The actual gate
fails; no clock shift, input/speed/waypoint reduction or delayed precondition
is accepted. Independent review explicitly rejects those as a routine caller fix.

The single production correction fixes the prior measured initial-home defect.
PhaseA61c43ada3,146.213s, retained actual rejected startup publication
landing_state_not_committed, authorityflying/no committed record, incoming
landed=true/docked=false/OFFLINE and EXIT LOCKED/no pressurised cabin on ordinary
Interact. The new Katana-only exact occupied-home/token/fit/current dock/support/
unpiloted-OFFLINE proof sets only its inherited dock latch; existing initial-state
registration/publication now succeeds. Actual client receives the committed
landed record and both inside exits pass. No HeroShip, cabin, LandingContract,
pose/velocity/flight/fire or physics changes. Wrong-token/actual foreign-home
refusals preserve contract, pose, lease, ledger and all14neighbors.

Current base81cde865399322f86e7110a1b88a1f555ec204d5. First mapping14:17:08UTC,
original selected **14:17:08→15:47:08UTC,90minutes all-in** unchanged. Latest
owner13:57:23 allowance ends **1/1 used**, shared across the entire card10family;
prior11:53:45 **1/1** and **70.31434235minutes** stay historical. Actual through
verified cleanup **29.430580minutes**, cumulative
**99.744922minutes**; final docs/push/verification remain
billed to this same window and are recorded in the closeout.

Exact final fixture on old60fb fails the real missing Katana/pilot registration
in56.049s, with no parser/missing-API substitute and all four guards. Valid final
syntax covers all8scripts; the raced e965 check was rejected by its HEAD guard
and excluded. The three changed scripts were rechecked against frozen82; five
unchanged rows are tied to valid61PhaseA blobs, with the trailing receipt-row
completion explicitly recorded. Remaining **source7, all PCK6, exports/startups/
delta/audit/new artifact publication are NOT_RUN** after the first suite failure.
Accepted runtime and checkpoint **0c429cb** remain unchanged.

Unique unaccepted source is preserved in **resumed-unaccepted-source.bundle**,
actually restored into an independent81cde-only repository, strict-connectivity
checked and matched against its full tree/all8changed files before cleanup.
Archive `/srv/mudds-work/katana-network-ground-resume-20261118/records.tar.gz`,
**11,194,170bytes/254members**, SHA256
`661093b62fa7063bdf712c5dcd3a5fd06e10141077b114bdac3b29616da718a1`. Every archived member was rehashed before exact-tip
local/remote task-ref and both worktree cleanup. All owned processes are gone;
only protected unaccepted Paradox gunner c743f585d remains as a branch exception.
The original restoration bundle, diagnostic data, both failed coordinator runs,
rejected syntax run, source proof and unapplied proposed patch remain archived.

**Owner decision pending:** permit only Katana's first coordinator completion
wait to be180s instead of120s, retaining every route/assertion/input/waypoint,
actor300/coordinator300/supervisor360, full source8/PCK6/release gates, current
15:47:08deadline and no extra production correction. The exact proposed patch
is prepared but **NOT APPLIED**. The allowance reset does not authorize changing
frozen test limits. No automatic retry/clock shift/10b successor is selected;
without that explicit approval this task remains parked. Any later resumption
must also fit a valid bounded all-in window and retain all costs/failures.
Full10/10b/11–13/fullcraft/network capacity/adversity/endurance/all36parents/
10phase exits remain OPEN; nativeWindows/mandatoryhuman OWNER-EXCLUDED/NOT_RUN,
applicableGPU/device/listening/readability/world-render gates unchanged. CI OFF.

#### Prior attempt — historical11:21:46→12:51:46UTC record

**Terminal source candidate0d61feae36b61146258044afb922ba78ead77fab is NOT merged.**
Latest complete source ground profile failed after **146.536s**, at the first
remote pilot's supported inside exit. The same real Player remains seated,
piloting, with its exact authenticated claim and host ledger occupancy; transition
is idle. Host playing/walking, both real remote browser admissions, A's complete
station/port/ramp/helm approach, authoritative opening/duplicate refusal/pilot
claim/sealing and all-three-peer open/sealed agreement were observed. Neither
A's full exit/walkout/closure nor B's pilot handoff completed. No source suite
PASS is claimed. All four source/cache/HEAD/clean guards pass; owned abort143,
actual three Godot actors absent, first-failure snapshots and secondary abort
engine diagnostics remain retained.

Read-only source diagnosis finds two concrete missing initial-home semantics:
`_publish_network_landing_state(landed)` registers without an initial state,
which defaults to flying and makes the different-state publication refuse with
`landing_state_not_committed`; startup ignores that return. Fresh HeroShip also
starts landed=true/docked_latch=false and publishes docked from that latch, which
only actual reset or completed landing sets. The network exit guard needs both
operational landed+docked and committed landing; its alternative cabin route is
correctly unavailable on Katana. **The actual failing operation sample,
publication return and toast were not captured**, so the precise executed exit
guard remains UNMEASURED; the two source defects are not a manufactured live
operand. No additional engine trial or production correction followed.

Renewal11:53:45 remains **1/1 used**, shared across the whole card10 family.
The source startup-order correction and routine compiler/type/cast caller fixes
retain their actual failed costs:87.893s first startup failure,131.667s null-craft
caller failure,2.588s isolated precedence proof, final146.536s exit failure.
Exact final fixture on old60fb base fails the actual missing Katana registration
and sole-seat assertion in56.085s, with no parser/missing-API substitute and all
four guards. Eight changed scripts pass syntax; remaining seven source cases,
all six PCK cases, exports/startups/delta/audit/new artifact publication are
**NOT_RUN** after the first failure. Latest accepted checkpoint stays9694a33.

Owned worktrees/processes and exact-tip local/remote task refs are cleaned;
unique unaccepted source is preserved in `unaccepted-source.bundle`, actually
restored into an independent baseline-only repository, strict-connectivity
checked and matched against the full tree/eight changed files before cleanup.
Every archive member was rehashed before ref/worktree deletion. Archive:
`/srv/mudds-work/katana-network-ground-20261118/records.tar.gz`, **34,423,813bytes/374members**, SHA256
`98e7198ed785ce0c51b13f4c1ed77b3819f604951aec0d6bd70a977ff6ab800b`. Actual through verified cleanup
**67.744558minutes** from11:21:46UTC;
final docs/push/verification remain billed to the same12:51:46 deadline.
Only protected Paradox gunner c743f585d remains as an unaccepted branch exception.

**Renewal initial state — 2026-11-18 13:57:23 UTC:** **0/1 used**, shared across the entire card10 family. The resumed attempt above subsequently consumed1/1. The former11:53:45 **1/1** remains historical. This satisfies the allowance prerequisite only; all causal and acceptance conditions below remain binding.

**Reopening:** a fresh bounded
all-in window; restore the archived candidate, establish valid initial-home
landing registration and operational dock semantics through the existing exact
occupied-home/fit/support owners (no fake completed LandingContract or cabin),
capture the actual exit publication/operation/refusal operands, and pass the
unchanged full source8/PCK6/checkpoint/integration/cleanup contract below.
Preserve all prior cost/failures. No automatic retry or10b successor is selected;
full10/10b/11–13/fullcraft/network/all36parents/10phase exits remain OPEN.

**Frozen before-code contract retained below:**

Before-code split of the adopted card10 into two genuine runtime dependencies.
10a delivers authoritative ground access/one pilot/inside exit/handoff. 10b adds
validated remote primary transport/emission and proves the ORIGINAL complete
playing-host/two-remotes approach/claim/flight/fire/home/OFFLINE/exit/handoff route.
Card10 remains OPEN until10b passes that unchanged full contract. This does not
substitute ground evidence for flight/fire, the original nonplaying dedicated/
two-client baseline, adversity/endurance or global SCOPE-LIMIT capacity.

Dependencies cards1–9 accepted. Clean base **60fb8f9e2b8268b36cce5e80884dfe7313500f1b**, runtime9694a3310110f32e1337b52bb709dd385d7c185b.
First mapping **2026-11-18 11:21:46UTC** counts in10a. Hard all-in window
**11:21:46→12:51:46UTC,90minutes** covers mapping/code/review/source/PCK/checkpoint/
merge/push/archive/process/worktree/branch cleanup/finaldocs and finalverification.
The entire card10 FAMILY shares the owner11:53:45 renewal **1/1 substantive
corrections used**, limit1; splitting/branches do not replenish it for10b. Keep
cumulative card10 cost and all failures. No failed10a automatic successor/retry.

First source ground trial **8ad3adff6**, **87.893s**, stopped at host
`client.admitted`: the new caller started its30s admission wait before the two
cold remote Main scenes finished. Actual host ready1795003789.39697, client script
ready1795003809.37271/3809.52583, failure1795003819.53598; neither client had
`main_ready`. Source/cache/HEAD/clean guards passed; owned abort143 and secondary
client-B `use_dynamic_gi` abort diagnostic remain retained, no route PASS.
The one causal correction **6665f42fb** restores the existing legacy60s
`main_ready` precondition before unchanged30s admission; transition8s,
actor300s/supervisor360s and every physical route/assertion remain unchanged.
Independent causal/static review approves that ordering repair. Corrected
candidate remains UNACCEPTED until the original source8/PCK6/package gates pass.
All compiler caller failures and actual elapsed cost remain retained under the
same11:21:46→12:51:46 window. No fresh allowance is granted to10b by the split.

One HIGH implementer owns ONLY scripts/game/game_flow.gd,
scripts/interaction/ship_cabin_hatch.gd, scripts/ships/katana_fighter.gd,
scripts/network/network_boarding_intent.gd, network_boarding_authority.gd and
network_enet_session_adapter.gd, tests/network/jovian_network_two_client_boarding_test.gd
(Katana opt-in profile; unchanged legacy default) and
 tests/network/network_boarding_authority_test.gd (small new action cases).
Root owns engines/release/integration. Independent HIGH review covers transport,
access ownership, replica state and negative paths. No engines in mutable source.
No movement/fire wire or remote primary permission changes in10a; no fake cabin,
passenger berths, station-walker admission, new capacities or physics tuning.

| Frozen outcome | Acceptance and stop |
| --- | --- |
| Production gap/control | Actual live production host startup currently omits Katana from boarding registration because it lacks a travelling cabin. Exact final opt-in three-peer fixture on old60fb base first proves actual missing katana_provisional ship/pilot seat in existing host ledger snapshot, before any candidate-only API/constant.300s actor/360s supervisor caps; no compiler/missing-method or fabricated dictionary substitute. |
| Scope/authority | Existing pilot contract: clients walk physical normal Main and use ordinary Interact; authenticated host ledger owns seat/ship identity. Do not claim server-simulated station walking (no such admission exists) or create a cabin to obtain it. Playing host enters normal Begin Shift and demonstrably walks supported on foot; two actual remote Main clients remain supported on foot except the one actual pilot. |
| Exact registration | Host registers exactly one Katana pilot seat and ZERO guest/cabin berths through existing registration/ownership owners. No other craft roles/seats/sources/profiles change; preserve15craft/15homes and all14othercraft/current leases/poses/settings/sourceIDs. |
| Access messages | Extend the ONE existing authenticated NetworkBoardingIntent/RPC and authority with explicit access-open/access-close actions, same record/schema/peer/tick/sequence/generation checks. No new parallel RPC/validator family. Host checks exact Katana/healthy grounded supported/OFFLINE/current ownership/access phase, then animates the real canopy/ramp. Access answers cannot accidentally create a pilot claim. Existing four boarding actions/defaults remain unchanged. |
| Canopy agreement | Actual host canopy open/close, logical open bool, fraction and collision agree on all three peers through existing operation replication. Client hatch controls route through host; other craft hatch behavior stays unchanged. Seated closure and post-exit opening use the actual authority and natural motion, no local-only success. |
| Inside exit/handoff | Publish initial landed only from real exact occupied home/fit/support proof using existing publication, not a fabricated completed landing contract. Current pilot A enters through full station/port ramp/helm, seals; ordinary grounded OFFLINE exit needs host-confirmed state, releases the actual seat, restores same supported inside Player/capsule/camera/input, then walks fully out along ramp. Retain access ownership until real outside close acknowledgement, so B/host cannot steal/close during A exit. B then physically opens/walks/claims/exits/walks out; stale A/duplicates/foreign ownership refuse atomically with existing feedback. No guest role or exterior teleport shortcut. |
| New complete ground profile | New opt-in Katana profile in existing3OS Main harness: actual playing host +two remote actors A→B sequential physical pilots, both complete ground entry/seal/inside-release/walkout/closure; playing host walks normally. Initial outside/sealed boarding, foreign-held/duplicate/stale/access-phase requests refuse without state mutation; host currentness/replica facts and zero cabin claims agree. Existing per-transition8s, physical route bounds/caps inherited; input only after initial setup, no pose/velocity/authority/clock/engine forcing.300s full actor profile/360s owned supervisor; all actual OS exits0, canonical coordinator marker once, actor success and PID/display/process cleanup. |
| Source eight | New Katana ground profile300/outer360; unchanged complete Jovian return --postdock-redepart profile300/outer360; existing network_boarding_authority_test120, network_remote_craft_pose_test120, network_ship_ownership_authority_test120; exact Katana full --main--combat300, --main--component-service300, --main--lifecycle300. Every original assertion/route/threshold remains; new ground is not fullcard10 proof. All Main/network invocations alone. |
| PCK six | Exact same newground and unchanged fullJovian profiles300/360, same boarding authority120, same three fullKatana journeys300each, actual new WindowsPCK from empty production-source paths. Relocate exact committed fixture inheritance/resources only as necessary; pin every fixture and retain all assertions/caps. Each peer must prove requestedpack loaded; no source fallback. |
| Diagnostics/display | Every Godot invocation Dummy. Headless or isolated Xvfb/explicitx11, stripped inherited desktop displays, independent abort/release/reap and private profiles. Require exact success markers/exit0/raw0/source-cache-HEAD-clean; normal solo Main primaries clean_shutdown/clean/session_ended. Network protocol shutdowns prove their own actual OS results, no invented clean-save claim. No nativeGPU/desktop/performance qualification. |
| Checkpoint/close | All selected sourceGO then fresh paired safeexports/trusted private template/strictstartup3/equal complete maps/intended production payloads+independently reviewed metadata/exactZIP+TAR bytes/existing audit9/eight local artifacts. Reuse accepted reference image with explicit attribution; no new render qualification for this networking change. Then accepted10a merge/push, verify every archived member/hash before owned worktree/exacttip local+remote branch cleanup. Paradox gunner stays protected. Full10/10b,11–13/fullcraft/network capacity/adversity/endurance/all36parents/10phasegates remain OPEN. Native Windows/mandatoryhuman OWNER-EXCLUDED/NOT_RUN and applicable GPU/device/listening/readability gates unchanged. CI remains OFF. |

<a id="katana-cold-recovery-current"></a>

### Katana committed, refused and interrupted cold continuation — card9 DONE,9694a33

Accepted source **9694a3310110f32e1337b52bb709dd385d7c185b**, integrated via **062add8a841dba5aff179b4fafa5eedb65791b03**, is contained in pushed Main.
Fresh checkpoint **9694a33** preserves Katana's named home preference after actual
pilot use. A fresh process offers honest recovery and starts supported on foot at
the station, without restoring helm/seat authority, flight pose or damaged hull.
Normal physical walking/opening/reboarding remains required. Legacy pilot and
on-foot records remain compatible; replay cannot teleport or reclaim the helm.

Source **18** processes (eight ordinary + eight Katana cold + two Dynamic cold)
and actual source-isolated Windows-PCK **14** (four ordinary + the same ten cold)
pass the frozen cases/caps. Every cold process retains its300s cap. Six complete
normal Main journeys persist clean_shutdown/clean/session_ended; intentional
cold exits and the owned partial-write kill retain unfinished-session boundaries.
Committed writer/readers, real temporary-directory refusal/removal/retry and an
owned process killed after32 flushed invalid temporary bytes preserve the exact
last accepted primary. Separate readers recover and retry. All unrelated payload
slots, actual FOV87/tutorial progress/four Titan parcels remain intact. Existing
Dynamic committed restart behavior and Katana combat/service/lifecycle remain.
Three named safe-start negative warnings and the deliberate partial-reader JSON
error are retained as exact reviewed expectations; no unexpected diagnostic is
accepted, and these cases are not described as raw-zero. The final writer fixture
fails the old73eec baseline at actual pilot-preference persistence after physical
helm claim, not compilation or an unavailable API.

Ordinary durations(seconds): `{"packed": {"packed-lifecycle-fixture": 16.455, "packed-main-combat": 198.451, "packed-main-lifecycle": 243.696, "packed-main-service": 186.375}, "source": {"lifecycle-fixture": 22.348, "main-combat": 204.94, "main-lifecycle": 251.91, "main-service": 195.145, "safe-start-policy": 3.336, "safe-start-production": 46.33, "store": 2.785, "store-crash": 6.201}}`.
Cold group totals(seconds): `{"packed-dynamic": 153.635, "packed-katana": 561.979, "source-dynamic": 166.707, "source-katana": 616.379}`.
Fresh clean paired exports, strict startup3, complete equal payload maps,
GameFlow-only production delta, Linux6-member/archive/ELF and ZIP checks, existing
package audit9 and eight published artifacts pass independent scoped review.
[Reference appearance](builds/windows/MuddsShipyards-9694a33-katana-reference-preview.png)
is copied unchanged from accepted5fc94ca (SHA256 `63194b106145b0e246b8066cce775ca8136f81cdf96b33793581fd2950c527b2`);
this save-only checkpoint claims no new rendering qualification.

Original window **2026-11-18 10:09:56→11:39:56UTC**,90minutes ALL-IN retained.
Actual through verified cleanup **67.308292minutes**; owner08:57:09 renewal
**0/1 used**, applied once, with failures/cost preserved. Prior card8's final
audit finished90.135minutes,8.07seconds over its own window; that historical
cost/overrun is retained and is not charged again to card9.
Verified archive `/srv/mudds-work/katana-cold-recovery-20261118/records.tar.gz`: **43757797bytes/387members**,
SHA256 `490a5326eb33ef69d8b728a2711d0299072ec3702eae82c0a53f07c5f9896dda`. Accepted source is in pushed Main; owned
branch/worktrees/process cleanup is complete and published hashes verified.
Unaccepted Paradox gunner remains protected. Main stays15 usable craft/15 occupied
homes; all14 neighbours and17profiles remain. Cards10–13/full normalized roles/
hull-service/craft/network/game/all36parents/10phasegates remain OPEN. Actual native
Windows and mandatory human review remain OWNER-EXCLUDED/NOT_RUN; applicable
GPU/device/listening/readability gates remain open. CI remains disabled.

<details>
<summary>Frozen contract and retained intermediate history</summary>

#### Frozen card9 assignment and intermediate validation history (historical)

**Validation checkpoint:** clean candidate9694a3310110f32e1337b52bb709dd385d7c185b
passes import/syntax/static review and all eight actual Katana source cold cases,
including committed/legacy/refused and owned killed-partial/readback. Old73eec
control fails actual physical-claim persistedpilot mode in82.178s with all four
guards stable. Dynamic committed source writer also passes. Remaining Dynamic
reader, ordinary source regressions and actual PCK/checkpoint gates are pending;
no scoped delivery is claimed yet. Owner08:57:09 allowance remains0/1 used.

Existing BUILD-SPLIT-KATANA/card9. Result: saving after ordinary Katana use retains
its named home preference; a fresh process offers honest recovery and starts the
same player supported on foot at the station, with normal Katana availability.
No saved pilot/seat/flight position, damaged hull, inventory bonus or network
continuity is restored. Last good progress survives refused and interrupted writes.

Dependencies cards1–8 accepted. Clean base73eec854ff4841633f5cd8768721c68e2c28abcb,
runtime5fc94caf21f485fb9014ed4f057809f336f60f9f. First mapping10:09:56UTC is included.
Window **2026-11-18 10:09:56→11:39:56UTC,90minutes ALL-IN**, including mapping,
code/review, exact old control/import/syntax, all source/PCK, checkpoint, merge/push,
archive/process/worktree/branch cleanup and final docs/verification. Freeze before
code. Owner08:57:09 renewal applied once: **0/1 substantive corrections used**.
Do not extend this deadline or original per-process caps. Stop dependent cases
on first unexpected failure; measure cause before correction. Routine caller/
compiler maintenance consumes time, not an extra production correction.

Bounded ownership: one HIGH implementer owns ONLY scripts/game/game_flow.gd
(the five existing Dynamic conservative recovery consumers, adding exact Katana
identity) and tests/katana_fighter_journey_test.gd (cold modes in existing fixture).
UserDataStore/filesystem/schema/diagnostics/shared generic and other craft
policies remain unchanged. Existing Dynamic behavior stays identical; one HIGH
independent reviewer covers the shared policy and transaction/fault fixture.
Root owns all engines/release helpers/integration. No engines in mutable worktree.

| Frozen contract | Proof and stopping condition |
| --- | --- |
| Real production gap | Actual current Katana pilot capture writes mode=pilot; cold sealed Katana fails generic boardability resolution, loses named home offer/preference and can be replaced by default Torrent. Add Katana to existing exact-home conservative policy, not a new recovery owner. |
| Context/offer | Same existing four fields: location=mudds_home_berth, mode=on_foot, craft_id=katana_provisional, berth_id=katana_home_berth. Even actual pilot use records only preference. Healthy/unpiloted/supported/stationary exact occupied home and live enabled unreserved area may resolve while sealed; ordinary access still must open before boarding. Offer says station walking/no saved helm or flight pose. Existing pilot/on_foot records remain compatible; replayed shift/recovery grants no authority/teleport/duplicate. |
| Eight real restart cases | Each process300s, existing real Boot/title/Begin Shift/normal physical station route/port ramp/helm claim. Independent committed profile write→fresh read→legacy-pilot→legacy-on-foot; refused profile refuse→fresh read; interrupted profile interrupt→fresh read. Same player/capsule/masks/gravity/camera supported and clear, no stale seat/pilot/claim, one Katana/fifteen homes and all14othercraft owners/poses/settings/sources. Cold modes deliberately exit without normal shutdown so actual next process sees unfinished session; they do not qualify normal clean Quit. |
| Durable progress | FOV87 through actual settings owner, real cinder_debris_beacon_traversal tutorial progress, actual initialized Titan cargo owner four locker parcels/zero aboard before baseline. Compare ALL non-recovery payload slots across processes. No fake inventory ledger, pose/velocity/clock/retry timestamp or generation writes. |
| Refusal | Real .tmp directory blocks publication. Primary SHA/bytes/generation/context and unrelated data remain exact, existing retry arms; remove blocker and observe ordinary retry through existing driver ticks. No storage semantics change or silent mutation. |
| Interrupted write | Existing fixture filesystem seam flushes exactly32 incomplete .tmp bytes and records actual primary/generation/context before backup/publication. Root verifies marker/PID/ancestry/start identity and bytes then SIGKILLs only owned Godot; expect supervisor137/no success marker. Fresh reader proves exact last accepted primary survived plus invalid temporary, then actual recovery/retry commits normally. Original300s caps; independent abort/reap/input release. |
| Specific old control | Exact final committed Katana cold write fixture on old73eec base,300s, after actual physical helm claim; expect old persisted pilot mode rather than on_foot and explicit exact-context failure with real store/actor/receipt operands. No missing API/compiler or manufactured dictionary failure qualifies. Preserve source/cache/HEAD/clean guards. |
| Source eight ordinary checks | user_data_store_test120, user_data_store_crash_points_test120, safe_start_production_recovery_test120, safe_start_recovery_policy_test120; full Katana lifecycle-fixture120, --main--combat300, --main--component-service300, --main--lifecycle300. Every original assertion/route/marker remains. PLUS Katana eight cold cases300each and unchanged Dynamic committed write/read pair300each (fresh independent profile), total18 processes. Dynamic's other existing cases/caps remain unchanged; no broad full-craft claim. |
| PCK fourteen | Exact source fixtures plus existing entry isolation/necessary immutable test constants only, from empty source directories, new actual Windows EXE. Same four Katana ordinary journeys120/300/300/300 plus same eight Katana cold cases300each plus Dynamic committed write/read pair300each. All Main/cold invocations run ALONE. Actual normal gameplay primaries require clean_shutdown/clean/session_ended; intentional cold/kill cases retain their explicit boundary expectations. |
| Diagnostics and guards | Exit0/exactone canonical markers and source/cache/HEAD/clean for ordinary cases; exact interrupted137/no marker only for owned kill. Source/PCK cold wrappers preserve all raw output and all4guards. Existing named safe-start negative warnings and the deliberate partial-reader JSON parser diagnostic are allowed ONLY by exact case/message/trace and proven fault operands; reject every unexpected diagnostic. Do not report raw0 where expected diagnostics occurred. |
| Checkpoint | After all selectedsourceGO, fresh clean paired safeexports300internal/360outer, trusted private Windows template, strict Windowspayload60/Linuxdirect300/extracted300 exit0/exactone STARTUP_MENU_READY_OK. Complete equal inventories/intended GameFlow-only script delta + reviewed metadata, exact Linux6members/modes/extractedELF/ZIPbytes/existing audit9/eight repo-local artifacts. Reuse hash-verified accepted5fc regenerated preview63194b106145b0e246b8066cce775ca8136f81cdf96b33793581fd2950c527b2 with explicit reference attribution; no new rendering qualification for save-only change. No Downloads/CI activation. |
| Close | Runtime/source/package GO then accepted merge/push, published hashes, every raw/archive member rehashed before exact-tip owned branch/worktree/process cleanup. Preserve all failures/actual cost. Paradox gunnerc743 stays protected. Katana10–13/full normalized roles/hull-service/craft/network/game/36parents/10phasegates remain OPEN; actual native Windows/mandatory human remain OWNER-EXCLUDED/NOT_RUN and applicable GPU/device/listening/readability gates OPEN. |

Previous card8 delivered before its final documentation push at89.817minutes;
its additional final verification finished at90.135minutes (8.07s over the90-minute
window). That overrun is retained in its closeout, not claimed on-budget or reset.


</details>

<a id="katana-lifecycle-current"></a>

### Katana destruction, guarded home recall and physical reuse — card8 DONE,5fc94ca

Accepted source **5fc94caf21f485fb9014ed4f057809f336f60f9f**, merged and pushed as **d21da281633b2743bd794a7fbf12b5800c788ec9**.
Katana-only hooks and its new GameFlow guard use the existing shared receipt,
lease, component and regeneration owners. Shared HeroShip, Dynamic/Titan guards,
geometry, weapons and profiles remain unchanged. Main retains15craft/15homes.

Actual terminal damage releases the same pilot to supported walking, retires
colliders and both visual roots, then ordinary mature recovery waits for a
competing real home lease before restoring one same-instance145-hull Katana.
All five components are nominal, cues clear, access sealed, propulsion OFFLINE
and input/component generations fresh. Old commands, shot replay, receipts and
hide callbacks cannot act on the new life. Physical reboarding,2.3s startup,
fire, strict-home landing and inside release remain usable.

Occupied/remote/reservation-only, moving access, active landing, queued collider
retirement, premature/cancelled/mismatched/stale authorization, changed guard,
wrong pose, incompatible home, foreign lease and a real standing destination
capsule refuse atomically. Safe healthy return reset retains the identical
occupied token through both public callbacks and refuses nested reset. Another
full sortie retires that old token on departure and lands with a fresh lease.
All14 neighbours retain their original poses/settings/sources/home owners/tokens;
the full reverse station walk ends through normal UI Quit and clean saves.

Complete source16 and actual Windows-PCK12 pass at the exact accepted commit,
exit0/exact markers/raw0/source-cache-HEAD-clean. Main profiles run alone and all
ten source/PCK Main primaries persist clean_shutdown/clean/session_ended. New
lifecycle source: focused22.346s, full256.451s under original120/300s caps.
Exact committed fixture on old555c879 fails the actual seated occupied-reset
assertion in18.933s, with real accepted receipt/actor/area/ledger and all four
guards stable; no compiler or missing-method substitute.

Three fresh cold nominal/dead/regenerated standalone views pass original90s
caps at960×540/FOV52/camera(18,13,20)→(0,1.7,0), eight unique post-draw events,
privateXvfb/explicitx11/OpenGL software/Dummy. Real terminal retirement/public
reset and normal scene-timer stale-hide survival are observed before freezing
only the completed capture snapshot. [Actual regenerated preview](builds/windows/MuddsShipyards-5fc94ca-katana-lifecycle-preview.png).
This does not qualify Main rendering or native GPU performance.

Paired clean exports, trusted private Windows template, strict startup3,
complete equal1611-entry Windows/Linux maps, intended Katana+GameFlow
script delta and reviewed metadata, exact archive/ZIP bytes, existing audit9
and eight published repository-local artifacts pass. Build notes record actual
validation and open gates. Source/PCK durations: {"packed": {"count": 12, "seconds": {"packed-access-identity": 58.889, "packed-access-transformed": 58.731, "packed-audio-binding": 5.375, "packed-components": 83.874, "packed-foundation": 51.326, "packed-hero-reset": 7.441, "packed-lifecycle-fixture": 16.802, "packed-main-combat": 195.701, "packed-main-dynamic-lifecycle": 230.944, "packed-main-lifecycle": 244.021, "packed-main-service": 187.422, "packed-main-titan": 159.111}}, "source": {"count": 16, "seconds": {"access-identity": 64.563, "access-transformed": 64.602, "audio-binding": 6.348, "components": 90.638, "definitions": 2.99, "differentiation": 45.184, "dynamic-lifecycle-fixture": 19.198, "foundation": 57.191, "hero-reset": 8.617, "lifecycle-fixture": 22.346, "main-combat": 208.404, "main-dynamic-lifecycle": 238.707, "main-lifecycle": 256.451, "main-service": 195.727, "main-titan": 166.62, "registry": 2.682}}}.
Cold-view seconds: {"dead": 11.577, "nominal": 9.33, "regenerated": 12.543}.
Checkpoint seconds: {"linux-archive-startup": 25.748, "linux-direct-startup": 25.549, "linux-export": 25.505, "windows-export": 27.61, "windows-payload-startup": 30.213}.

Owner08:57:09 renewal ends **1/1 substantive corrections used**. Preserve the
21.570s original focused failure and21.598s diagnostic: every healthy flag passed,
ledger1→2, but unpiloted reset retained stream8→8. The sole production repair
invalidates commands through the existing owner in Katana's accepted commit.
The missing incompatible-home caller check and6.337s explicit-bool parse failure
remain historical. Main163.389s observer failure and142.473s cause diagnostic
also remain: intentional rejected dead fire contaminated the live-shot counter.
A narrow synchronous negative observer now asserts that exact event separately;
all normal fire checks remain strict and no extra product allowance was granted.

Original all-in window08:39:13→10:09:13UTC. Actual through verified cleanup:
**89.371minutes**; documentation cost is
recorded in closeout.json after this commit/push. Verified archive
`/srv/mudds-work/katana-lifecycle-20261118/records.tar.gz`: **79652827bytes/1248members**,
SHA256 **05e624930f1ccc583e5b9dd734ec1ca6dacb9fd5e63a74d0bca0c40cc011a84f**; all members rehashed before removing owned
processes/worktrees and the completed branch. Exact artifacts/hashes remain in
its artifact-publication.json. Unaccepted Paradox gunnerc743f585 remains protected.

Only card8 closes. Cards9–13, full normalized roles/hull-service/craft/network/game,
all36 parent outcomes and ten phase exits stay OPEN. Actual native Windows and
mandatory human review remain OWNER-EXCLUDED/NOT_RUN; applicable GPU/device/
listening/readability gates stay open. CI remains disabled.

<details>
<summary>Frozen contract and retained intermediate history</summary>

#### Frozen card8 assignment and intermediate validation history (historical)

Existing BUILD-SPLIT-KATANA/card8, adopted destruction/reset/recall contract.
Result: actual terminal damage releases pilot/body/control/camera/claim to safe
supported walking; ordinary timer recovery returns exactly one healthy same
Katana at its own live home with fresh generations; physically reuse it. Atomic
reset refusals and healthy ordinary-return reset must preserve the exact occupied
lease through callbacks, then another usable flight/home/exit must work.

Dependencies cards1–7 accepted, base555c87977/runtime4ad278b. First mapping
08:39:13UTC is included. Window **2026-11-18 08:39:13→10:09:13UTC,90minutes ALL-IN**:
mapping/code/review, exact baseline control/import/syntax, all source/PCK/views,
fresh checkpoint, integration/push, verified archive/process/worktree/branch
cleanup and finaldocs. Freeze before code. Owner08:57:09 renewal applied once:
**1/1 substantive corrections used**, approvedlimit1. Previous05:27:05-renewal
0/1 remains historical; the new renewal changes no deadline or acceptance check. Preserve original caps;
real failure stops dependent cases until measured cause; routine caller/compiler
maintenance stays in this window. No route/cap/physics/geometry/definition/heat/
health/owner/acceptance waiver, partial source-only delivery or blind retry.

One HIGH implementer owns ONLY scripts/ships/katana_fighter.gd,
scripts/game/game_flow.gd (newKatana-only guard/binding, existingcoordinator and
Dynamic/Titan guards untouched) and tests/katana_fighter_journey_test.gd.
Current clean candidate **a6e760c663a325c3fd1ae1ecdae62c8baabd615d** is
under validation, not accepted. First focused source failure at21.570s and
bounded diagnostic at21.598s proved healthy restored hull/sections/roots/shapes
and ledger1→2, but retained input stream8→8. The sole substantive correction
invalidates command delivery through its existing owner at Katana's accepted
reset hook; no shared Hero/Dynamic/Titan/coordinator change or assertion waiver.
Earlier missing incompatible-home assertion and explicit-bool caller parse
failure remain preserved. Full final source16/PCK12/views/release are pending.

Candidate mirrors accepted Dynamic serial-safe separate-shell retirement/restore,
retained disabled-rootshape bounds, variant reset fence and healthy exact-home
landing-lease retention. GameFlow authorizes exactKatana1114/katana_home_berth,
realbounds/compatibility/capsuleclearance and process-owned matured pending entry
at both preflight/commit; keep generic receipt/lease/regeneration owner unchanged.
HeroShip/models/shareddamage/service/visual/audio/network/berths/geometry/profile/
weapon/registry/storage files are read-only. One HIGH independent reviewer; root
owns engines/captures/release/docs/integration/cleanup. No nested agents.

| Case | Fixed action and expected result |
| --- | --- |
| Occupancy/transition refusal | Actual supported reserved/seatedPlayer and piloted or remote/reservation-only claims reject before state/generation/receipt/lease/camera changes; movingaccess andactivelanding reject. Focusedfixture usespublicphysicalclaim/seat; no syntheticpilotedflag-only positive proof. |
| Terminal transition | Actualregisteredopponent, nativecadence/heat and realenginehits destroy MainKatana; stopcontrol/fire, releasebody/camera/helm/reservation, supportedwalking samePlayer. Queuedcollider-disable writes must finish before reset can commit; serial-safe delayed hide retires bothsolidShell+cosmeticrig. Fresh reuse survives stalehidecallback, no olddisablewrite disables restored shapes. |
| Atomic guarded reset | Premature timer, cancelled/mismatched/stale receipt, changed guard, wrongtransform/incompatiblehome, occupied/foreignlease and actualstandingcapsule in destination refuse atomically. Retain rootshape bounds even disabled; exactauthoredhomepose/fit and source/currentness required twice. No fake generation/ledger/clock/input or pendingreadytimestamp writes. |
| Ordinary regeneration | Actualcompetingpublichomelease holds timer recovery; release permits exactly one same-instance health145/nominal5components/clearcues/OFFLINE/sealed/unpilotedhome craft, freshcomponent/control generations and exact current occupiedlease. No clone/reseed/unownedhome success. Playerphysically walks back, boards/seals, actual2.3sstartup, departs/fires/strict-home/OFFLINE/inside release/full ramp exit; stale oldshot/command/claim cannot act. |
| Healthy home reuse | StandingrealPlayer inside destination blocks reset, supportedoutside permits it. Originaloccupiedhometoken remainsidentical through BOTHpublicresetcallbacks; nestedresetrefuses. Reset retires completedlanding snapshot without releasinglivelease. Subsequentphysicalboarding/start/departure/fire/strictlanding/OFFLINE/exit usable; departure retiresoldtoken andlanding hasfreshcurrenttoken. |
| Preserved integration | SamePlayer/capsule/masks/gravity/cameras; all14othercraft/sourceIDs/profiles/poses/settings/currenthomeowners/tokens; all17profiles/7existingroles. Current1114/480m24/.38singlecurrentpilotguard, mapped5component/consequences/home-service remain. Full original route/endpoints and normal UI Quit persist actualclean_shutdown/clean/lastsession_ended; no pose/velocity/time/engine/state forcing after initialfixture setup. Normal production recall/reset movement is observed, not injected by caller. |
| Exact baseline control | Exactcommitted --lifecycle-fixture120 onaccepted555c base first exercisesactualsupportedreservedseatedpilot resetpreflight. Expect oldpreflight incorrectlyaccepted; fail explicitatomicoccupiedresetrefusal with realreceipt/actor/area/ledger operands before any candidate-only method/property API. No compiler/missingmethod or syntheticdictionary qualifies; all4source/cache/HEAD/clean guards. |
| Source16 | NewKatana lifecyclefixture120 markerKATANA_LIFECYCLE_FIXTURE_TEST_OK; newfullMainlifecycle300 markerKATANA_LIFECYCLE_MAIN_TEST_OK; Katana components120/Mainservice300/foundation90/accessidentity180/transformed180/Maincombat300; Dynamiclifecyclefixture120/fullMainlifecycle300; existingHeroReset300; definitions120/registry180/differentiation300; unchangeddefaultTitan300; audio_binding180. Alloriginalmarkers/cases/caps retained; exit0/exactone/raw0/all4guards. ALLMainalone, actualcleanprimaries. NewKatana full cap300 fixed now; no oldDynamic360 substitute. |
| Actual PCK12 | ExactcommittedKatana lifecyclefixture120/Mainlifecycle300/components120/Mainservice300/foundation90/access2×180/Maincombat300, fullDynamicMainlifecycle300, HeroReset300/defaultTitan300/audio_binding180. Source-isolation entryguard/necessaryimmutableTitanconstants only, actualnewWindowsEXE source-empty path/cwd; sameinputs/assertions/caps/markers/4guards and cleanMain endpoints. ALLMainalone. |
| Incoming cadence | Derive ceil(60/actualopponentcadence) realphysicsdeadline, waitcompletedownerphysics then normalprocessprogress for actualresolverheat. Retainall14 native11damage incoming hits(lastremaining2damage) requiredfor145hull, actualheat/vent polling. No pairedphysics/process-iteration counter pretendingto countticks, no maxphysicssteps/time_scale/weapon/heat forcing. |
| Three cold views | Separatefreshstandalone nominal/dead/regenerated invocations90each atactual960×540/FOV52/camera(18,13,20)→(0,1.7,0), eightuniquepostdraw events. Realterminalray/damage, actualcollider retirement/delayedshellhide; publicguardedreset and healthyfreshstate/stalehide survival. Onlyphysicspaused afteractualcompletedstagedsnapshot. PrivateXvfb/explicitx11/GLcompat/Dummy/independentabort/reap/inputrelease. RootinspectsallactualPNGs; no Main/nativeGPU/human qualification. |
| Fresh checkpoint | SourceGO then safe cleanpairedexports300internal/360outer, actualprivate trustedWindows preflight, strictWindows-payload60/Linuxdirect300/extracted300 exit0/exactoneSTARTUP_MENU_READY_OK/raw0, completeequalmaps/intendedKatana+GameFlow-onlyscriptdelta+reviewedmetadata, exactLinux6members/modes/extractedELF/ZIPbytes/existingaudit9/eightrepo-localEXE/ZIP/notes/newregeneratedpreview+LinuxELF/TAR/exportJSON/notes. NoDownloads. |
| Close | Scopedsource/view/packageGO thenacceptedmerge/push,8actualpublishedhashes, everyretainedraw/sourcearchivememberrehashed before exacttipbranch/ownedWT/processcleanup. Allfailures/elapsedcost/history retained; Paradoxgunnerc743 staysprotected. Katana cold9/network10–11/integrated12/final13/fullnormalizedroles/hull-service/craft/game/36parents/10phasegates remainopen; actualnativeWindows/mandatoryhuman retainowner-excludedNOT_RUN, applicableGPU/device/listening/readabilityopen. CIstaysOFF. |


</details>

<a id="katana-components-current"></a>

### Katana component damage and home service — card7 DONE,4ad278b

Accepted source **4ad278b396b94fba315299350d6872fa396cd905**, merged and pushed
as **8b6146f554f970dfbdc24ece20aed65ee75373f5**. Only the Katana script and its
existing journey fixture change; shared damage/service/visual/audio owners,
physical geometry, profiles, weapons, current-pilot guard and source1114 remain.

The existing five-section ledger now anchors onto the actual BluntNose,
Port/StarboardAftOutrigger, AftCockpitWall and engine housing. Both real housings
and narrower exhausts route to the same existing engine channel, using their
exact authored union and inherited candidate/nearest fallback elsewhere. All
IDs/radii/health/stages/repair rates stay shared. Actual named-solid contacts,
fresh identity/transformed paired-engine faces and localized failure audio pass.
Forward hull damage adds no mobility effect; damaged wings change actual pilot
cadence23→37ticks then refuse failed fire; core convergence480→352.32→144m.
Actual engine thrust/turn weaken and failed drive stops, while shared emergency
braking remains available. Normal-command matched30m/s stopping measurements:

| Engine state | Distance metres | Seconds |
| --- | ---: | ---: |
| Nominal | 6.78200 | .48333 |
| Impaired | 9.08887 | .63333 |
| Failed | 19.83938 | 1.35000 |

All start29.999525m/s on tick4003; no post-setup pose/velocity/clock/engine/ledger
forcing establishes the result. Shared impaired.62 engine power yields.753
manual-brake factor; failed retains.35. New localized shared presentation uses
actual solid anchors and one ledger/owner, with no new damage framework.

Full ordinary Main service preserves Boot/BeginShift/station/ramp/helm/two
usable2.3s-start flight/home/OFFLINE/physical-exit sorties/thirdclaim/fullreverse/
normalQuit. Real airborne damage and refused access preserve ledger/hull; exact
occupied-home service repairs components/cues, restores23tick fire and retains
**130.5/145hull** through seat/access/reboarding. This is component-service proof;
complete craft/hull-service qualification remains open.

All **14 source and10 actual Windows-PCK cases pass** final4ad, each exit0,
exact-one original marker/raw0/all4 source-cache-HEAD-clean guards. All8 actual
Main primaries finish clean_shutdown/clean/lastsession_ended, Main runs alone.
Complete relevant handling/access/role/heat/audio and sibling cases remain:

| Original full case | Source seconds | Actual PCK seconds |
| --- | ---: | ---: |
| New Katana components (120s) | 90.838 | 84.625 |
| Katana Main component service (300s) | 195.006 | 189.931 |
| Katana Main combat (300s) | 206.455 | 197.572 |
| Dynamic Main service (300s) | 175.535 | 164.975 |
| Unchanged default Titan (300s) | 166.992 | 159.584 |

Exact new fixture fails accepted4c783 baseline at the real missing localized
presentation: actualBluntNoseCollision contact, configured five-section model,
presentationnull,20.278s/expected143/marker0/all4guards. No compiler/missingmethod
or synthetic state qualifies this control. Final candidate satisfies the same
fixture. Source/actualPCK each exercise147 focused component assertions.

Three fresh cold standalone views pass **9.318/11.034/11.549s**, each original90s,
actual960×540/FOV52/camera(18,13,20)→(0,1.7,0), eight unique post-draw events,
privateXvfb/x11/OpenGLllvmpipe/Dummy. Root inspected all3actualPNGs: nominalclear,
impairedlocalizedportsparks, failedredwarning/glow. Actual held model states0/1/2,
integrity1/.610333/.220667 and hull145/130.5/116 are preserved; only craft physics
pauses after the completed post-hit snapshot, ordinary Main repair stays live.

The initial nominal9.131s view passes, but impaired fails its state assertion
and is independently aborted/reaped (59.606s including observation/cleanup).
An unchanged-action diagnostic proves the caller issue: actual hit.60/state1,
first repairtick.610333/state1/effect1, second.620667/state0/effect0 crosses the
unchanged.62 threshold. Corrected caller observes one completed post-owner
publication/repair tick, then holds the staged still; no production, rate,
health/hit amount, state assertion, geometry, camera, frame count or cap changes.
Diagnostic6.126s failure, old raw/recipe/nominal and corrected views remain
archived. This proves standalone cues only; Main cold/native GPU/readability
qualification is not inferred.

Clean paired exports27.707/27.107s, strict startup3 **32.413/27.248/27.498s**
(exit0/exact-one STARTUP_MENU_READY_OK/raw0), actual private trustedWindows
preflight, equal1611-entry complete maps, intended Katana-only GDC delta and
82byte-proved typednode_ids-only scene metadata/noUID-class additions, exact
Linux6members/modes/extractedELF, ZIPbytes and existing **audit9** pass independent
review. Eight actual repo-local artifacts: [EXE](builds/windows/MuddsShipyards-4ad278b.exe),
[ZIP](builds/windows/MuddsShipyards-4ad278b-checkpoint.zip),
[notes](builds/windows/MuddsShipyards-4ad278b-notes.txt),
[new impaired cue preview](builds/windows/MuddsShipyards-4ad278b-katana-components-preview.png),
[Linux ELF](builds/linux/MuddsShipyards-4ad278b.x86_64),
[archive](builds/linux/MuddsShipyards-4ad278b-linux-x86_64.tar.gz),
[export result](builds/linux/MuddsShipyards-4ad278b.x86_64.export-result.json) and
[Linux notes](builds/linux/MuddsShipyards-4ad278b-linux-notes.txt).

Window07:25:30→08:55:30UTC90minutes ALL-IN, **68.8038209minutes through verified
archive/cleanup**, plus final docs/push recorded in adjacent closeout. Owner
05:27:05 renewal **0/1 substantive corrections used**; capture-caller maintenance
changes no production behavior. Prior costs/failures remain attached unchanged.

Verified archive `/srv/mudds-work/katana-components-20261118/records.tar.gz`:
**55,468,259bytes/1,684members**, SHA256
`47b2b756f0eaf49d3e4eaa59182ab15a06aa7c1209b4b94f9c6365ac11b0f50c`.
Every member rehashed before owned records/processes/bothworktrees removal.
Only archive+closeout remain; accepted branch exact-tip deleted locally/absent
remotely after pushed integration. Only unaccepted Paradox gunnerc743 remains
retained; Main is the only worktree and still15craft/15occupiedhomes.

Katana lifecycle8, cold continuation9, network10–11, integrated/final craft12–13,
full normalized roles/hull-service/craft/game and all36parents/10phasegates remain
open. NativeWindowsexecution/mandatoryhumanreview retain owner-excluded/NOT_RUN;
applicable GPU/device/listening/readability remain open. CI staysOFF. No next
card selected by this closure; the executed frozen card follows as history.

### Katana card7 — executed frozen component/service card, DONE4ad278b

Existing BUILD-SPLIT-KATANA/card7, adopted damage/service contract. Observable
result: real nose/outrigger/core/engine contacts impair the intended existing
section, shared localized cues follow that state, damaged engine braking worsens,
and ordinary authorized home service restores components/function without seat/
access healing the damaged hull. Cards1–6 are accepted; no lifecycle/save/network
capability is selected here. Main remains15usablecraft/15occupiedhomes.

Base accepted4c7832871/runtime614abb0. First mapping07:25:30UTC is included.
Window **2026-11-18 07:25:30→08:55:30UTC,90minutes ALL-IN**, including mapping,
code/review, negative/import/syntax, every complete source/PCK/cold-cue capture,
clean checkpoint, integration/push, verified archive/owned cleanup and finaldocs.
Freeze before code. Owner05:27:05 reset applies once: **0/1 substantive corrections
used**, approvedlimit1. Routine caller/compiler repairs stay in this same window;
a real failure stops dependent cases until measured cause. Original caps/cases,
route/physics/geometry/health/weapon/role acceptance cannot be relaxed for a pass.

One HIGH implementer owns ONLY scripts/ships/katana_fighter.gd and
 tests/katana_fighter_journey_test.gd. Production uses candidate-local
ShipComponentDamage subclass/anchors and actual paired-engine routing plus
existing install_shared_damage_presentation. Retain one ledger, inherited five
IDs/radii/health/stages/repair/consequence owners. Shared HeroShip, GameFlow,
models, service/visual/audio owners, all17profiles, meshes/colliders/cameras/
weapons/registry/berths and standaloneunarmed/Maincurrentpilot bindings are read-only.
One HIGH independent source/fixture reviewer; root owns engines, isolated renders,
release/docs/integration/cleanup. No nested agents.

| Case | Fixed action and expected endpoint |
| --- | --- |
| Actual solid mapping | Five existing IDs forward_hull/port_wing/starboard_wing/core_systems/engine_bay have exact anchors inside actual BluntNose/PortAftOutrigger/StarboardAftOutrigger/AftCockpitWall/EngineHousing solids. Real physics rays hit named collision owners; actual health damage selects correct region and shared nominal/impaired/failed stages. Inherited bounds/radii remain; no new component/mobility model. |
| Paired engines | Both housing and narrower exhaust route only actual union xabs[2.4,4.4],y[1.4,2.1],z[3.2,5.8] OR xabs[2.5,4.3],y[1.4,2.1],z[5.8,6] to existing engine channel, preserving inherited candidate filter/nearest rule elsewhere. Actual front/exhaust/inner/outer/top contacts on fresh hulls at identity and transformed placement, no bounds expansion/air volume. |
| Consequences and cues | Forward hull impairment adds no mobility effect; weaker wing governs actual pilot cadence/failure refusal; core changes actual emitted convergence; engine nominal/impaired/failed changes actual thrust/turn/brake. Five independently hit hulls retain exact ledger/hull and localized shared stage cues/audio. One initial fixture placement only; current physical reserved/seated Player for armed fixture; no pose/velocity/engine/clock/heat/ledger forcing after setup. Standalone defaultunarmed remains. |
| Matched engine braking | Normal throttle feedback reaches common30m/s±.01; actual existing brake input measures stopping distance/time nominal vsimpaired vsfailed with monotonic degradation. Inherited impairedenginepower.62/manualbrakefactor.753 and failed.35 emergencybrake retained, not values-only proof. Do NOT copy old Dynamic _component_motion pose/velocity writes; reuse normal feedback from accepted Katana card6. |
| Full service journey | --main --component-service retains complete original300s Boot/BeginShift/station/ramp/helm/two2.3s-start/flight/strictownhome/OFFLINE/insideexit/fullportwalks/thirdclaim/reverse-to-spawn/normalQuit. Real airborne damage, refused airborne access preserves ledger/hull; real landedoccupiedhome passive authorized service repairs components/cues and regains function, while hull remains damaged through exit/reboard. Same Player/source1114/480m24/.38 currentpilot and all14oldercraft/leases remain. Actual persisted clean_shutdown/clean/lastsession_ended. |
| Baseline control | Exact committed new --components fixture on accepted4c783 baseline120s fails a specific real missing localized-presentation or wrong physical-anchor/attribution assertion before calling any new API. Print real model/solid/hit operands. No compile/missingmethod failure, synthetic dictionary or direct stage assignment qualifies; all4source/cache/HEAD/clean guards. Preserve control/raw; repeat only for justified finalsource changes. |
| Source14 | newKatana components120 markerKATANA_COMPONENTS_TEST_OK; newfullMainservice300 markerKATANA_COMPONENT_SERVICE_TEST_OK; foundation90; accessidentity/transformed180each; fullKatanaMaincombat300; Dynamiccomponents120/fullDynamicMainservice300; definitions120; registry180; differentiation300; defaultTitan300; audio_binding180; sharedheat120. Every original assertion/marker/cap retained; exit0/marker1/raw0/all4guards; allMain alone with actualcleanprimaries. |
| Actual PCK10 | Exact committed fixtures for Katana components120/Mainservice300/foundation90/access2×180/Maincombat300, Dynamiccomponents120/Mainservice300, defaultTitan300 and audio_binding180. Entry source-isolation guard/necessary immutableTitan test constants only. Actual Windows EXE from source-empty path/cwd; original inputs/caps/markers/guards and cleanMain endpoints, allMain alone. |
| Three cold cue views | New standalone nominal/impaired/failed actual post-hit states, each cold invocation90s,960×540/FOV52/eight renderedframes. Fixed camera(18,13,20) looking(0,1.7,0); actual state/cue snapshot then only craft physics paused for still image. Owned Xvfb/exactx11, Dummy audio, independent suite_process abort/reap/inputrelease. Root inspects actualPNG. No Main cold/render/GPU/fullcraft qualification. |
| Fresh checkpoint | SourceGO then clean paired safe exports300internal/360outer, actualprivate trustedWindows template preflight, strict startupWindows-payload60/Linuxdirect300/extracted300 exit0/exactoneSTARTUP_MENU_READY_OK/raw0. Completeequalmaps/intendedKatana-only productiondelta+typedmetadata, exactLinux6members/modes/extractedELF/ZIPbytes, existingaudit9 and eight repo-local EXE/ZIP/notes/newcuepreview plusLinuxELF/TAR/exportJSON/notes. NoDownloads. |
| Close | Allrequiredcase/view/packageGO then merge/push, eightactualpublishedfiles, independently SHA-verify every ownedraw/source archive member before exacttipbranch/worktree/process cleanup. Preserve failures/cost; retain separateunacceptedParadoxgunnerc743. Katana8–13/fullnormalizedroles/fullcraft/network/fullgame/36parents/10phasegates remainopen. NativeWindowsexecution/mandatoryhumanreview retainownerexcluded/NOT_RUN; applicableGPU/device/listening/readabilityopen. CIstaysOFF. |

<a id="katana-combat-current"></a>

### Katana measured handling and current-pilot combat — card6 DONE,614abb0

Accepted source **614abb06db3f986192e77446c44f118b4c3b1907**, merged and pushed
as **0ad2bd27001fb2e44cd5a9c5a6e87ad023f69f0a**. This completes the existing
BUILD-SPLIT-KATANA/card6 measured handling/actual gunship-function contract.

The actual physical current seated pilot owns one synchronous, single-use
precision emission. Crew/synthetic, foreign, released and stale requests cannot
consume heat/cooldown or damage; reentrant trigger/callback replay cannot duplicate
one real24damage hit. Source1114, center(0,1,-6.2), existing Arrow480m/24/.38 pulse,
.28heat/.50cooling/1slockout/.35recovery, geometry and every sibling remain unchanged.
Actual world obstruction, friendly/self exclusion, empty-space miss, cadence and
recovery pass. The same standard_fighter rig follows start/flight/OFFLINE;
production fire-audio cues match the actual shot source, position and tick.

Five actual canonical controllers attain30m/s within±.001 using normal throttle,
then start ordinary braking on the same completed physics tick. No velocity,
pose, clock or tuning writes establish the result. Source measurements:

| Craft | Stop distance metres | Stop seconds | Actual boost m/s |
| --- | ---: | ---: | ---: |
| Katana | 6.78212 | .48333 | 114 |
| Torrent | 9.12650 | .63333 | 118 |
| Arrow | 10.46469 | .71667 | 132 |
| Cinder Light | 10.99976 | .75000 | 120 |
| Zenith | 8.08492 | .56667 | 126 |

All five also receive the same60actual-tick yaw input: Katana turns1.01229rad
versus1.08210–1.64061rad for the peers. Actual PCK repeats these full comparisons.
Seven existing policy contracts, all17combined profiles,14-axis separation,
non-dominance and existing extrema remain intact; fleet-wide normalized role/
choice and complete craft acceptance remain open.

All **12 source and7 actual Windows-PCK cases pass** on final614, each exit0/
exact-one original marker/raw0/all4 source-cache-HEAD-clean guards. All6 Main
primaries end clean_shutdown/clean/lastsession_ended; Main runs are separate.
Original two-sortie/ramp/helm/strict-home/OFFLINE/physical-exit/thirdclaim/full
reverse-to-spawn/normalQuit routes remain. Full Main seconds (source/PCK):
Katana **207.035/196.654**, Dynamic **174.464/163.927**, default Titan
**166.365/159.711**. Physical access both placements, complete registry/
differentiation/sharedheat/Paradox primary and actual audio re-entry also pass.
Measured Katana lockout60ticks/resumedheat.63 and19shot/19firecue match native
constants. Silent automation establishes these environments, not device/listening.

Exact final fixture on old accepted d95 fails the actual stale-shot refusal:
source1114, shotdelta1, target100→76,78.231s and all4 guards. First cce fixture
also proved this in80.907s and passed full Main204.255s, but its foundation failed
17.789s at the obsolete literal6role-count. Current Registry has7; four canonical
profiles were also missing. The caller-only correction adds those resources and
uses exact7registered/17total without weakening any predicate; Main and production
bodies are byte-identical. Historical failure/raw/control remain preserved.

Clean paired exports pass27.712/25.508s; strict startups30.716/25.947/25.497s
require exit0/exact-one STARTUP_MENU_READY_OK. Actual private trustedWindows
preflight, complete equal1611-entry maps, only Katana+GameFlow script delta,
82typed node_ids-only unrelated scene changes/noUID-class additions, exact
Linux6members/modes/extractedELF identity, ZIPbytes and existing **audit9** pass
independent scoped review. Eight local artifacts: [Windows EXE](builds/windows/MuddsShipyards-614abb0.exe),
[ZIP](builds/windows/MuddsShipyards-614abb0-checkpoint.zip),
[notes](builds/windows/MuddsShipyards-614abb0-notes.txt),
[reference](builds/windows/MuddsShipyards-614abb0-katana-reference-preview.png),
[Linux ELF](builds/linux/MuddsShipyards-614abb0.x86_64),
[archive](builds/linux/MuddsShipyards-614abb0-linux-x86_64.tar.gz),
[export result](builds/linux/MuddsShipyards-614abb0.x86_64.export-result.json) and
[Linux notes](builds/linux/MuddsShipyards-614abb0-linux-notes.txt).
Reference is byte-identical to accepted1a8c084 Main preview, visually checked;
unchanged geometry receives no new render/native qualification.

Window06:20:37→07:50:37UTC90minutes ALL-IN; **61.3220716167minutes through verified
archive/cleanup**, plus final documentation/push cost in adjacent closeout.
Owner05:27:05 renewal **0/1 substantive corrections used**; the measured stale
fixture-count repair changes no production behavior. Earlier Vortex readiness
06:18:04→06:20:37/2.55minutes remains separately recorded; no failed Vortex,
ascending-contact or Salyut acceptance gate is reopened or counted as passed.

Verified archive `/srv/mudds-work/katana-combat-20261118/records.tar.gz`:
**41,934,244bytes/287members**, SHA256
`bad02a128a1ca3e636a15c0eeb70be420204c010c6caf472b76d1de537d9f23f`.
Every member rehashed before owned loose records and both worktrees were removed.
Only archive+closeout remain in task root. Accepted branch deleted locally and
absent remotely after pushed integration; separate unaccepted Paradox gunner
c743f585 remains retained. Main stays15usablecraft/15occupiedhomes.

Katana components/service7, lifecycle8, safe cold continuation9, network10–11,
integrated craft12 and final qualification13 remain open. Actual native Windows
execution/mandatory human review retain their existing owner-excluded/NOT_RUN
status; applicable GPU/device/listening/readability and all36parent/10phase gates
remain open. CI staysOFF. No next task is selected by this closure.

### Katana card6 — executed frozen delivery card, DONE614abb0

Goal: existing BUILD-SPLIT-KATANA/card6 from the adopted Katana design. Full
card6: actual equal-speed braking advantage over Torrent/Arrow/Cinder Light/
Zenith while preserving turning/boost/cadence tradeoffs, and actual single-pilot
480m/24damage/.38s center emitter hit/miss/cadence/heat/self/friendly/world/
foreign/released/stale refusals plus actual state-bound audio. No new weapons,
roles, handling values, geometry or capacity. Current Main stays15craft/15homes.

Base accepted d95fd8e32/runtime29a28e4, dependency cards1–5 accepted. Vortex3
and Salyut3 remain causally gated; this selects an unstarted dependency-ready
existing Katana child, without retrying those parked tasks or counting mapping
as production. Vortex readiness06:18:04→06:20:37 (2.55minutes) is separate;
Katana first actual mapping06:20:37 is included in this all-in window.

Window **2026-11-18 06:20:37→07:50:37UTC,90minutes ALL-IN**: mapping, code,
negative, syntax/import, all source/PCK checks, clean paired checkpoint, reviews,
merge/push, verified source/raw archive and owned cleanup. Definition frozen
before code. Owner05:27:05 renewal applied once: **0/1 substantive corrections
used**, original unstarted task limit1. Routine compiler/caller/assertion repair
stays within this same budget. A real failure stops dependent cases until cause
is measured; no blind repeated test, cap/clock/route waiver or partial delivery.

One HIGH implementer owns ONLY scripts/ships/katana_fighter.gd,
scripts/game/game_flow.gd (Katana-only currentpilot/emission dispatch addition)
and tests/katana_fighter_journey_test.gd. Candidate-local guard may follow the
accepted Dynamic/Paradox pattern. HeroShip, registry/contracts, definitions,
station/berths, ship meshes/colliders/materials, weapons/cues and siblings are
read-only. One HIGH independent source/fixture reviewer. Root owns engines,
release wrappers, docs/integration and cleanup. No nested agents.

| Case | Fixed action and expected endpoint |
| --- | --- |
| Measured handling | Existing standalone foundation90s retains all original tests. Add actual Katana/Torrent/Arrow/CinderLight/Zenith normal-command measurement. One initial separated fixture placement; no velocity/pose/engine/clock writes afterwards. Achieve common30m/s within±.01 through actual throttle feedback, start all braking together, retain measured actual start speed and stopping distance/time; Katana stops sooner than EACH sibling. Equal actual yaw input/time shows slower turn; actual full boost retains lower top speed. Log actual tick/speed/distance. No value-only comparison substitutes for actual controllers. |
| Production behavior | Full original ordinary Boot/BeginShift/station/ramp/helm/two2.3s-start/flight/fire/strict-own-home/OFFLINE/inside release/portexit/thirdclaim/full reverse-to-spawn/normalUIQuit300s retained, with additional --combat actual target/miss/world/self/friendly/reentrant-once-only/foreign/released/crew/stale refusals, physical current pilot, unchanged1114/Arrow480/24/.38 center(0,1,-6.2), inherited.28/.50/1s/.35heat/recovery. Every original tick/body/support/eye/lease/roster predicate remains. Foreign claim only while genuinely supported/released; never force airborne release. |
| Audio | Actual Katana standard_fighter rig bound to same current ship; real start/engine/flight/fire/offline states and cue_requested edges observed through production calls. Dummy output only; no audible/device qualification. |
| Negative | Exact strengthened committed Main --combat fixture on clean acceptedd95 baseline,300s, must fail first real stale-callback refusal before any new method call. Record actual source1114, shot delta1 and real target health100→76. No missing-method/compiler failure is a control. All4source/cache/HEAD/clean guards. No repeated controls until one fails. |
| Source12 | Katana foundation90; accessidentity180 --access; accesstransformed180 --access --transformed; completeKatanacombat300 --main --combat; definitions120; registry180; differentiation300; sharedheat120; Paradoxprimary180; completeDynamiccombat300 --main --combat; unchangeddefaultTitan300; existinghero_fleet_audio_binding180. Original success markers/exit0/raw0/all4source-cache-HEAD-clean guards. All Main cases run alone and finish actualclean_shutdown/clean/lastsession_ended primaries. |
| Actual PCK7 | Exact committed Katanafoundation90/access2×180/Maincombat300, completeDynamiccombat300, unchangedTitan300 and audio_binding180 fixtures plus only source-isolation guard/necessary immutable excluded test constants. Actual new Windows EXE from source-empty path/cwd. Same cases/inputs/assertions/caps/markers/4guards/actualcleanMain primaries, everyMain alone. |
| Checkpoint | SourceGO then clean safe paired exports300internal/360outer; actual private trustedWindows template preflight; strict Windows-payload60/Linuxdirect300/extracted300 startup (exit0/exactoneSTARTUP_MENU_READY_OK/raw0), complete equal maps/intended ONLY Katana+GameFlow scriptdelta and independently reviewed metadata; Linux6member/modes/extractedELF, ZIPbytes and existingaudit9; eightactual repo-local WindowsEXE/ZIP/notes/referencePNG+LinuxELF/TAR/exportJSON/notes. Copied accepted1a8c084 reference, unchangedgeometry/no newrenderclaim. |
| Closure | Scoped source/package GO then merge/push accepted exacttip, eight artifacts published to repo builds, every owned archive member SHA verified before loose files/worktrees/branch removal. Retain separate unaccepted Paradoxgunnerc743 branch and all prior failures/cost. All36parents/10phasegates/nativeWindows/GPU/device/listening/human/fullcraft/network/fullgame remain open/NOT_RUN. CI staysOFF. |

<a id="dynamic-combat-current"></a>

### Dynamic current-pilot combat — card6 DONE,29a28e4

Accepted source **29a28e4663103677745e8fe3a8bcc6df3ace6408**, merged and pushed
as **ec25d6040f0c0b50b435d28f6ee0abb28b6bb927**. This checkpoint completes
the full BUILD-SPLIT-DYNAMIC/card6 contract.

The real seated current pilot can fire the existing center-muzzle source1112
pulse, unchanged at360m/50damage/.30s. One synchronous emission resolves once;
crew/synthetic, foreign, released and stale requests cannot consume heat,
cooldown or damage. Actual target/miss/world/friendly/self cases and inherited
.28heat/.50 cooling/1s lockout/.35 recovery pass. Measured handling retains the
stronger Dynamic launch and lower90/121 cruise/boost than Arrow94/132, with all
existing ship profiles, geometry and roles preserved.

All **14 source and9 actual Windows-PCK cases pass**, each exit0, exact-one
success marker, raw0 and unchanged source/cache/HEAD/clean guards. Main cases
run separately; all8 actual source/PCK primaries finish clean_shutdown/clean/
lastsession_ended. Complete physical routes, two usable sorties, fresh third
claim, component impairment/service and terminal destruction/regeneration/reset/
physical reuse remain intact. Source/PCK full journeys:

| Original300-second case | Source seconds | Actual PCK seconds |
| --- | ---: | ---: |
| Dynamic combat | 170.191 | 164.966 |
| Dynamic component service | 172.337 | 163.203 |
| Dynamic lifecycle | 237.941 | 228.949 |
| Unchanged default Titan | 166.188 | 159.461 |

The prior accepted baseline really accepts a stale callback and damages the
production target100→50 (87.536s, expected failure, all4 guards). The new clock
negative also fails specifically: old131 paired waits consume295 physics ticks
rather than≤139, with raw operands and all4 guards (93.831s). The corrected
source lifecycle's14 gaps take131–132 actual ticks, preserving ordinary process
heat advancement. All15 real hits remain:14×11damage then remaining4 terminal
damage. No physics-rate, weapon, heat, route or cap change was used. An ad-hoc
log query initially assumed the terminal hit also applied11; its parser was
corrected, with no production test/assertion change.

Clean safe Windows/Linux exports pass27.561/25.510s. Strict startup checks pass
30.563/25.799/25.597s with exit0/exact-one STARTUP_MENU_READY_OK. Trusted private
Windows-template preflight, complete equal1611-entry maps, intended two-script
payload delta, typed node_ids-only unrelated scene metadata, exact Linux6-member
archive/modes/extractedELF identity, ZIP EXE/notes identity and existing package
**audit9** all pass independent review. Eight artifacts are published locally:
[Windows EXE](builds/windows/MuddsShipyards-29a28e4.exe),
[ZIP](builds/windows/MuddsShipyards-29a28e4-checkpoint.zip),
[notes](builds/windows/MuddsShipyards-29a28e4-notes.txt),
[reference preview](builds/windows/MuddsShipyards-29a28e4-dynamic-reference-preview.png),
[Linux ELF](builds/linux/MuddsShipyards-29a28e4.x86_64),
[archive](builds/linux/MuddsShipyards-29a28e4-linux-x86_64.tar.gz),
[export result](builds/linux/MuddsShipyards-29a28e4.x86_64.export-result.json) and
[Linux notes](builds/linux/MuddsShipyards-29a28e4-linux-notes.txt).
The preview is copied unchanged from f3cf6bb; no new render qualification.

Window05:19:32→06:34:32UTC75minutes ALL-IN; actual **56.1452179333minutes through
verified archive/cleanup**, plus final documentation/push cost recorded in the
adjacent closeout. Prior failed card6 **71.7881388333minutes** and read-only
readiness **7.25minutes** remain, cumulative **135.1833567667minutes through
cleanup**. Owner05:27:05 renewal ends **0/1 substantive corrections used**;
previous counts/failures are retained, not rewritten as passes.

Verified archive `/srv/mudds-work/dynamic-gunship-combat-clock-20261118/records.tar.gz`:
**39,889,658bytes/269members**, SHA256
`e07ff07d4d8296226008096072eaa634732b60a25a21b7d993c1e6e284820fa3`.
Every archived member was independently rehashed before owned records/worktrees
were removed. Task root retains only archive+closeout. Completed candidate branch
is deleted locally and absent remotely after pushed integration; only the
separate unaccepted Paradox gunner branchc743f585 remains retained.

Main stays15usable pilot craft/15occupied homes. Network/cards10–11, integrated
craft/card12, final qualification/card13 and actual native Windows/GPU/device/
listening/human/full-craft/full-game gates remain open or NOT_RUN. CI stays OFF.
All36 original parent outcomes/10phase gates remain open. No next task selected
by this closure. The executed card and failed prior attempt follow as history.

### Dynamic card6 — executed frozen clock-correction card, delivered29a28e4

Same BUILD-SPLIT-DYNAMIC/card6 and full approved function contract; no new goal,
allowance reset or reduced delivery. Prior unaccepted f180bbae source/raw/archive
and71.7881388333minutes remain preserved. Read-only readiness05:12:17→05:19:32
(7.25minutes) found a concrete count-domain defect before reopening: the first
seated interval grew72.017→194.583 simulated seconds while startup grew only1.825
wall seconds; all15 incoming hits and terminal/recovery outcomes remain. The
cadence caller counts paired physics/process awaits, so131iterations need not be
131physics ticks. CombatResolver heat remains process-delta owned. Concurrency
is not established as the sole trigger; per-hit tick/process/wall/vent operands
were absent from old logs. New correction uses actual physics deadlines and
retains process progression for the real heat owner.

Window **2026-11-18 05:19:32→06:34:32UTC,75minutes ALL-IN**, including restored
source, implementation/review, one negative control, every focused/full source and
PCK gate, fresh checkpoint, integration/push and verified archive/cleanup.
Current allowance: owner **2026-11-18 05:27:05 UTC** renewal, **0/1 used**.
Before this renewal, owner03:44:02-renewal **0/1 used** was carried forward;
that count is historical. Changing folder or restoring a branch grants no
allowance. Prior failures and costs stay historical.
No clock/physics-rate/pose/velocity/weapon/heat/geometry/route/camera/cap override.

Start verified archivef180bbae, base accepted1d920d1f0/runtime7801f6b; latestmain
f3fefef91 contains later documentation only. Restore same candidate branch
work/dynamic-gunship-combat-1118 into owned task worktree. One MEDIUM implementer
owns ONLY tests/dynamic_gunship_journey_test.gd: lifecycle incoming-cadence wait
helper and minimal per-hit tick/process/wall/vent observations. Keep all original
methods, inputs, waypoints, assertions and source/PCK profiles. Root owns engines,
release/docs/integration; one HIGH independent clock/heat reviewer. No nested.

| Case | Fixed action and expected result |
| --- | --- |
| Clock correction | Each of14 incoming gaps waits at least ceil(60/.460829493087558)=131 actual physics ticks, with at most the real engine's single process catch-up boundary; allow ordinary process progression for heat. Log actual before/after tick, process frame, wall time and vent counts. All15 real incoming hits including terminal remaining-hull damage, real health0/destruction/recall/occupied-home refusal/regeneration, physical reboarding/reuse/home/normalQuit remain unchanged. |
| Counter negative | Exact strengthened fixture with only old paired-wait body restored on archived f180 baseline, cap300, fails the explicit actual-physics deadline-overrun assertion. Preserve raw operands/guards; a compile/missing-method failure is not a control. No repeated controls until one passes. |
| Entire Dynamic function | Preserve current physical seated claim, source1112/single-use emission, unchanged360m/50/.30 pulse; actual hit/miss/once-only health, self/friendly/world/foreign/released ownership refusals, native.28/.50/1s/.35 heat/recovery and actual Dynamic/Arrow launch/cruise/boost/yaw/roll/brake/neutral tradeoffs. |
| Complete source14 | foundation90; components120; lifecycle-fixture120; access identity180 and transformed180; definitions120; registry180; differentiation300; sharedheat120; Paradoxprimary180; fullDynamiccombat300, service300, lifecycle300; full unchanged defaultTitan300. Exact original markers/exit0/raw0/all4source-cache-HEAD-clean guards. All Main cases run ALONE. Actual Main primaries clean_shutdown/clean/lastsession_ended. |
| Complete actual PCK9 | Same committed fixtures plus entry source-isolation guard/necessary Titan immutable test constants: foundation90/components120/lifecyclefixture120/accessidentity180/transformed180/fullDynamiccombat300/service300/lifecycle300/defaultTitan300. Source-empty path/cwd, actual Windows EXE PCK, same inputs/cases/markers/guards and Main primary endpoints. Main cases ALONE. |
| Checkpoint and integration | SourceGO then clean paired safe exports300internal/360outer, actual trusted private template preflight, strict startupsWindows60/Linux300/extracted300 (exit0/exactoneSTARTUP_MENU_READY_OK), complete equalWin/Linuxmaps/intended two-script delta, exactLinux6members/modes/extractedELF and ZIPbytes, existing9predicate packageaudit, eight repo-local EXE/ZIP/notes/referencePNG +LinuxELF/TAR/exportJSON/notes. NativeWindows/GPU/device/listening/human/fullcraft/network/fullgame remain open; unchanged reference preview attributed. |

First unexpected real failure stops dependents; retain operands and cause before
any correction. Routine compiler/caller/assertion repair stays in this same
window/cases/caps. No partial source-only merge, positive old-control substitution
or blind warm retry. CI remains OFF. Accepted source must be contained in pushed
main before exact-tip branch deletion; failed unique source/raw must be bundled
and independently verified first. Task-root archive+closeout only at closure.

### Historical Dynamic card6 attempt — PARKED at closure,f180bbae

The following prior closeout is preserved as history. Its failed300s result
remains failed; the accepted29a28e4 delivery above supersedes its queue status.

Candidate **f180bbaeef499a7e2f167d222c1d127e3a0cfae0** remains unaccepted.
Its Dynamic/GameFlow current-physical-pilot and single synchronous emission guards
are archived; Main runtime/latest playable **7801f6b** remain unchanged.

The baseline control actually accepts a stale callback: source1112, one real shot,
target health100→50 in87.536s; the expected rejection assertion fails with all
four source/cache/HEAD/clean guards true. The candidate's full ordinary combat
journey passes **267.492s**, and full component-service journey **278.310s**,
each exit0/marker1/raw0/all four guards and actual clean_shutdown/clean/
session_ended primary. They preserve two physical sorties, third claim and normal
Quit, and exercise actual50damage/once-only resolution, obstruction/friendly/self/
miss/ownership refusal, native cadence/heat/recovery and reuse. Measured controllers
retain Dynamic stronger launch and lower90/121 cruise/boost than Arrow94/132;
original handling profiles, geometry and pulse definition stay unchanged.

**Final full Main lifecycle gate fails its original300s cap:** exit124,
**302.185s including owned-process reap**, marker0, timeout-only diagnostics and
all four guards true. Destruction, occupied-home refusal, timer regeneration and
stale controls pass in the prefix; the timeout occurs on the physical walk back toward the regenerated
Dynamic at station waypoint62. Later physical reboarding/reuse/home/normalQuit is
unperformed for this final run. Current source executes **13 of14 cases:12PASS,
1TIMEOUT**; full Titan is **NOT_RUN** after the first failure. All9 actual-PCK
cases, exports/startups/package audit/checkpoint/integration are **NOT_RUN**.
Earlier11e lifecycle282.722s PASS remains historical and cannot replace this
failed final gate.

The final run used four independent silent functional jobs, including three full
Main profiles, to reduce wall time. Their durations increased; the exact lifecycle
execution-cost cause was not isolated. Concurrency is recorded as test context,
not a uniquely proven cause. Reopening requires a demonstrated execution-cost/
caller correction that preserves the complete original300s lifecycle and all
other14source/9PCK/package gates. No blind retry, cap extension or partial delivery.

Window **2026-11-18 03:59:39→05:14:39UTC,75minutes ALL-IN**. Owner03:44:02
renewal remains **0/1 substantive corrections used**: source behavior stayed fixed
through test-only support/open/reserve/seat/seal, supported foreign-claim placement
and completed-physics heat-observation repairs. The final observer proves exactly
60 lockout ticks and0.63 resumed heat (.35 recovery +.28 shot); original.30/.28/
.50/1s/.35 values remain. Every prior caller/sampling failure is retained.
Cleanup completed after **69.208891minutes**; final documentation/push
cost is recorded in the adjacent closeout. No task allowance or deadline was reset.

Verified archive `/srv/mudds-work/dynamic-gunship-combat-20261118/records.tar.gz`:
**68,703,987bytes/379members**, SHA256
`2ab6d063f32e714c4cdde71d304edb0127c60188e2c877f21d1921c7df588155`.
All members/source bundle verified before exact-tip local branch and worktree
cleanup; remote candidate branch was absent. Owned root contains only archive+
closeout, no engine remains. Protected Paradox gunner local/remote c743 remains.
Fullcraft/network/nativeGPU/device/listening/human/fullgame gates stay open;
GitHub CI stays disabled. No automatic successor selected.

### Station panel shader cold five-view rendering — PARKED, unmerged af5a29888

No production, render or checkpoint delivery. Candidate
**af5a29888f755b8f96bad14b14ac55a79cf3a84d** remains unaccepted;
Main runtime/latest playable **7801f6b** are unchanged.

Original source checks stopped at the triplanar station census: **36.235s**,
exit143 on first diagnostics, success marker0, source/cache/HEAD/clean guards
all true. Focused binding passed **3.861s**, exit0/marker1/raw0/all four guards;
all **26 changed GDScripts** passed syntax checks. The causal correction restored
ordinary dressing merges (Central13/12 and Modern32/20), but **all seven service
couriers remain absent**. Ordinary mapped surfaces are **1529/45/243/1241**
versus independently measured accepted baseline **1564/45/243/1276**: exactly
35 missing courier bindings. Batches remain **231/151** versus required
**214/134**. These gates were retained, not re-frozen to the failed candidate.

The baseline's inherited1543 assertion was independently proven stale by exactly
21 accepted static station additions (20 berth surfaces and one Aft stair
shoulder); only those two global ordinary/0.30 columns were corrected. Baseline
module/courier and batch expectations pass and remain unchanged. Initial candidate
5f11a7d4d failures and baseline raw controls remain archived separately.

Remaining source seam: routing and allocation audits run during synchronous
construction while some late assignments are still native and other renderers
already use proxies. That mixed resource identity can reject module allocation
contracts before final binding. **The exact rejecting module report was not
captured**; this is a source-backed seam, not a claim of a uniquely proven final
cause. Reopening requires that exact report and preservation of construction-time
allocation identities under an authorized correction allowance. No blind replay.

Original window **03:22→04:52 UTC,90 minutes all-in**; latest owner03:44:02
renewal **1/1 used**, earlier01:39:01-renewal1/1 and old1/1 remain historical.
Cleanup completed after **36.4452327 minutes**; prior68.187 minutes retained,
cumulative **104.6322327 minutes at cleanup**. Final documentation/push cost is
recorded in the adjacent closeout. Remaining seven-suite dependents, full Titan,
original five cold views90s, exports/startups, actual PCK gates and checkpoint
are **NOT_RUN**. Original actual1280×720/FOV60 explicit views/default-chase ship
FOV/poses/eight-frame waits/caps remain binding. No native/human qualification.

Verified archive `/srv/mudds-work/station-panel-shader-20261118/records.tar.gz`:
**12,871,392bytes/153members**, SHA256
`1e85712b1a778c3f57fc57f7c3b6dbec0d6d997f4ce29aa830557e59b67901df`.
Source bundle/all members independently verified before exact-tip local branch
and both worktrees were removed; remote candidate branch was absent. Owned root
contains only archive+closeout; no owned engine remains. Protected Paradox gunner
local/remote c743 remains retained. No automatic successor selected; CI stays off.

<a id="zenith-modern-lod-current"></a>

### Zenith modern-airframe LOD integration — DONE,09e0ece

Accepted **09e0ecef06343b59ae0a023f91d0a009636dae07**, merged/pushed as
**cf3c8d7746c28d0f32785865fca58e2782d0c537**. Existing
[CRAFT-ACCEPT-ZENITH/current-craft LOD](docs/ROADMAP_BACKLOG.md#current-craft-lod-contract)
runtime member now registers complete modern near/far roots with the original
48±5 selector. Far>53m/close<43m, exact bounds/dead band/nonfinite holds; both
roots switch before the existing signal. Shared modern canopy, functional
cockpit, navigation/plumes/damage, near geometry and all gameplay authorities
remain. No second selector, collider or authority inside presentation roots.

Actual static modern cost **25,472triangles/38submissions/29meshes close** versus
**9,360/34/25 far** meets the original Zenith strictly-fewer/no-extra-submission
contract. This is geometry-cost reduction, not measured native frame rate.
Every macroform and outer bounds pass. Original current-craft25% initial budget
for the seven other missing representations was not applied or relaxed here.

Complete default source and actual Windows-PCK interceptor fixtures each pass
**234assertions**, source36.084s/PCK29.295s under unchanged300s limits, exact
original marker1/exit0/raw0 and all source-cache-HEAD-clean guards. Packaged fixture
is byte-identical committed test plus entry isolation guard, blank source path.
All old asset/collision/camera/canopy/anchor/weapon/cue/strict component berth/
reset/resource/reentry cases remain. Quiet component/ShipyardWorld occupied-berth
identities and atomic modern roots are exercised; literal fixture has no Player
and records absence. No full GameFlow Main or ordinary pilot result is inferred.

All10 original1920×1080/FOV45/four-frame Forward+/lavapipe/private-Xvfb images
pass in **99.689s/120s**, all inspected independently: forward/aft close-far,
actual controlled camera53/53.1/43/42.9 gives[0,1,1,0], open canopy close-far
retains shared pose/interior. Full modern hull remains visible, no blank/double
root; service/grille detail coarsens in far. Capture script changes only its
output path. Original rendering/camera/settle/silhouette gates stay intact.

Clean safe paired exports, trusted private template preflight, strictstartup3
(each0/oneSTARTUP_MENU_READY_OK/raw0), exact Linux6members/modes/UIDs/extractedELF,
equal1611entry complete maps, reviewed two-script delta+82 node_ids-only scenes/
unchanged UID/class maps, existing audit9 and eight actual files pass independent
source/release review. Preview is actual inspected forward-close. Main retains
15usablecraft/15occupiedhomes. NativeWindows/GPU/device/human/audible, ordinary
flight/Player/Main/fullZenith/fullcraft/fullgame gates remain open; CI disabled;
all36 parent outcomes/ten phase gates stay open.

Original null-index/BoxMesh failures remain historical. Two new fixture errors
are retained:580 assumed12covertriangles;85 inferred108fromHeroShip while missing
Zenith's virtual rounded-box override. Actual cover44triangles was measured;
final test uses independent native face extraction, preserving the ancestor-
visibility regression/all predicates/flag restoration. Neither error changed
production geometry, original cases, budgets or limits. Source/release review
acknowledges the incorrect intermediate inference rather than rewriting it.

Window **2026-11-18 00:54→02:24UTC**,90minutes ALL-IN; owner23:37:41 renewal
**0/1 substantive used**, historical1/1 and15.6837546667minutes retained. Current/
cumulative actual cost in adjacent closeout. Verified archive
`/srv/mudds-work/zenith-modern-lod-20261118/records.tar.gz`:
**14,358,565bytes**,162members,
SHA256 `ee7de8fd84dba4a0e95da1a0cad532be0315e89489c94bd7421cbd465f1f2368`.
Includes prior240member archive, all raw/failures/capture10 and verified complete
source bundle. Eight published artifact hashes verified. Accepted source was
in pushedmain before exact-tip branch deletion. Owned process/worktree/branch/
scratch removed; remote task ref absent; root only archive+closeout. Unaccepted
Paradox gunnerc743 remains protected. No next card selected.

<a id="fleet-audio-reentry-current"></a>

### Shared hero damage-audio re-entry — DONE,7801f6b

Accepted source **7801f6b9fce7afcdf95e9cd4ca5b883b3f288906**, merged/pushed
**445987b17ca928d6173fc6808422e7247f9486bc**. Existing AUDIO-CONTENT[identified shared
transition gap]/parent30, scoped repair complete. One production line restores
_hero_fleet_audio binding through the existing terminal/current-tree-guarded
restore path. After whole-hero re-entry, exactlyone parent damage callback
returns to the same rig. Genuine impaired/failed/repaired component edges drive
existing degradation/alarm and once-only cues; within-band changes add no replay.
Detached production mutation is refused; retired bindings cannot affect the new
current binding. Gameplay/repair authority, cue/profile/mix/voice owners remain.

The exact strengthened existing hero fixture fails OLD6beb0085c production in
6.116s:58assertions reached,16expected callback/cue failures, marker1 but exit143
from first-diagnostic owned abort/reap. It is retained as a failure, not exit1 or
acceptance. Final same fixture passes61assertions in source and actual WindowsPCK.
Existing full Main fixture had stale10craft/9player/13source expectations; strict
current15craft/14literal source identities/18sources replace them. Original six
combat craft/all three whole-Main cycles/component cuts/LOD/audio/replay/terminal
cases stay intact. First census failure36.371s and StringName-order assertion
failure35.112s remain archived; explicit String lexical comparison repairs the
latter without weakening exact identity. No extra substantive allowance used.

| Frozen complete gate | Actual result |
| --- | --- |
| Source6: hero61/rig172/degradation13/component17/semantic27/Main311 | All exit0/marker1/raw0/all4guards,601assertions; Main95.661s |
| Actual WindowsPCK5: identical runtime fixtures except entry isolation guard | All exit0/marker1/raw0/isolation1/all4guards,574assertions; Main87.342s |
| Clean paired safe exports | Windows27.608s/Linux25.600s,exit0/raw0; actual private trusted template preflight |
| Strict startup3 | Windows29.959s/Linux25.550s/extracted25.547s; exit0/exactoneSTARTUP_MENU_READY_OK/raw0 |
| Complete maps/delta/package | Equal1611entries,one intended audioGDC+82typednode_ids-onlyscenes,noUID/class drift; audit9/eightartifacts PASS |

GameFlow semantic fixture's raw-source wiring checks remain SOURCEONLY; it is
not claimed as a PCK case. All six/five complete cases keep original300s caps;
source/cache/HEAD/clean guards pass. Linux archive retains exact sixmembers/modes/
UID0/extractedELF identity. Preview is the accepted09e0ece reference byte-for-byte,
explicitly no new render or listening capture. NativeWindows/GPU/device/audible/
human/fullcraft/fullgame and parent30 AUDIO-MIX remain OPEN/NOT_RUN; hostedCI off.

Window **2026-11-18 01:59→03:14UTC**,75minutes ALL-IN; scoped substantive repair
**1/1 used**, completed within it. Originating Arrow discovery/source/cumulative
79.68100311666666minutes remain with that parked card. This repair grants no
Arrow allowance reset, identity waiver, automatic retry or LOD delivery.

Verified archive `/srv/mudds-work/fleet-audio-reentry-20261118/records.tar.gz`:
**30,123,400bytes/262members**, SHA256
`955615703aa981af569c8255187b278146778668e233708d95accefeccce10a9`.
All members/source bundle/eightpublishedhashes verified. Accepted source was
contained in pushedmain before exact-tip branch/worktree/process/scratch cleanup;
owned root only archive+closeout with actual elapsed cost. ProtectedParadox gunner
c743 remains. [Full delivery record](docs/history/ROADMAP_DELIVERIES.md#shared-hero-damage-audio-reentry-delivered-20261118).

<a id="arrow-whole-lod-renewal-current"></a>

### Arrow complete static LOD — PARKED at no-image capture timeout,8337feec1

No Arrow runtime merge/checkpoint/delivery credit. Main runtime and latest playable
**7801f6b** remain unchanged. Accepted shared audio fixed the lost rig callback;
canonical epoch reconciliation verifies the deliberately replaced boarding-audio
consumer while keeping every other cross-epoch node/mesh/material/child/listener
record exact. All raw within-epoch identities and sameRig callback remain exact.
The old re-entry failure below remains a failed historical run, not a pass.

**All five complete source suites now pass** on8337feec17048bf1f0c6202aa3270e97a68580af:
focused53.713s,fullDEFAULT86.125s,damage-cue48.730s,crown33.495s,core32.555s;
each exit0/exactone marker/raw0/source-cache-HEAD-clean guards, original300s caps.
Actual static geometry **12,374far/50,496close≤25%**, submissions **8≤119**. Both
lifecycle epochs, exact boundaries/nonfinite/current-camera/cockpit, literal
complete membership, resource/authority and real boarding/disembark cases pass.
No geometry/production code changed in this causal resumption.

**First required rendered gate FAILS:** default original two-view crown capture
under privateXvfb/explicitx11/Forward+/Vulkan1.4.305/llvmpipeLLVM19.1.7/Dummy hits
unchanged110s outer limit. Actual112.028s including owned reap,exit124/marker0/
**zero images**, raw onlytimeout; source/HEAD/clean unchanged. No blocked function,
draw/material/thread stack was captured. This establishes a no-image timeout,
not a particular shader cause or native-GPU performance finding. Independent
FINAL_GO/PACKAGE_GO withheld. No warm replay, renderer/material-feature waiver,
image substitution or cap extension. Remaining whole10rendered views/PCK5/paired
exports/startup3/maps/audit9/eight new artifacts are **NOT_RUN**, stopped here.

**SAME original01:40→03:10UTC90minute ALL-IN window**, including intervening audio
dependency delivery/resumption/cleanup; **1/1 substantive remains used**. No
branch/root/task rename or goal continuation reset it. Before-window cumulative
61.08108871666666minutes and earlier partial79.68100311666666 closeout remain
historical; new closeout records continuous original-window wall time, including
dependency work, without adding the partial window twice. Root's dirty-overlap
import was rejected(clean=false); fresh clean import6.486sPASS. Three local type
annotations repair a recorded compiler inference failure. Initial missing case
file admitted no engine and was restored exactly; no cases/caps/predicates cut.

Reopening requires cause evidence and a concrete plan for this fixed required
capture to finish within its original cap under authorized scope/allowance;
identical/warm replay is not justified by source passes. Ordinary/native/device/
human/fullcraft/fullgame gates remain OPEN/NOT_RUN; hostedCI off.
Verified archive `/srv/mudds-work/arrow-whole-lod-epoch-20261118/records.tar.gz`:
**26,074,081bytes/115members**, SHA256
`57971c3fe63d714b70e01fe7324fec4cdddd5efac65e57415b88632b5747a606`.
Every member and complete source bundle verified; full raw source passes/failed
render, invalid import/parser/orchestration history, prior archive and actual
102-file failed render cache preserved. Cache is diagnostic raw, not cause proof.
Owned worktree/branch/processes/scratch removed after fresh remote/ownership/
exact-tip checks; only archive+closeout remain. ProtectedParadoxc743 stays.

### Earlier Arrow shared-audio re-entry stop — failed712259ad4, historical


Same unfinished card; no Arrow runtime merge/checkpoint/delivery credit. At this
failed run, accepted playable remained09e0ece and Main runtime was unchanged;
the shared-audio dependency has since delivered7801f6b as noted below.
Source b79e59426 fixes the measured
blanket AABB-extrema lock using exact directed coordinate constraints. Final
712259ad4 adds failure-only operands; every original predicate remains intact.

**Geometry now passes:** far **12,374** /close **50,496**triangles, **24.505%**,
250below the unchanged12,624maximum; submissions **8≤119**. Actual2,630fewer
triangles than previous15,004. Open-boundary grid, new closed-facet exact bounds/
corners/winding test, complete actual renderer census/membership and epoch0
boundary/nonfinite/quiet-authority/resource checks pass. This is a passing prefix,
not completed LOD acceptance or a smaller delivered subset.

Full focused source stops52.026s at retained Main re-entry; one diagnostic-only
full same-case run52.020s preserves the failure and prints exact operands. Both
exit143/marker0, original300s cap and all four source/cache/HEAD/clean guards pass.
Actual Player/world/berth IDs, occupant/reservation, source1102 and empty host
claim remain correct. No node/mesh/material difference occurs. Two signal changes:
ShipAudioRig **loses** its parent component_damage_changed callback after detach;
ShipBoardingArea intentionally replaces its BoardingSeatAudioBinding identity.
The former is a real shared audio lifecycle defect: exit disconnects, retained
re-entry restores runtime state without reattaching. The latter requires explicit
reconciliation with this card's original all-listener identity contract; it must
not hide the missing damage callback. Independent FINAL_GO/PACKAGE_GO withheld.

Window **2026-11-18 01:40→03:10UTC**,90minutes ALL-IN, closed early at real failure.
Owner01:39:01 renewal **1/1 substantive correction used**; prior61.08108871666666
minutes/all failures/source retained. The eligibility review corrected the
initial opportunity ceiling from1,671vertices to1,430actually entering the reducer;
those estimates never supplied acceptance credit. Remaining four source suites,
all12rendered images, PCK5, exports/startup3/maps/audit9/eight checkpoint artifacts
are **NOT_RUN**. Ordinary/native/human/fullcraft/fullgame gates stay open; CI off.

Shared-audio restoration is now accepted as7801f6b ([delivery](#fleet-audio-reentry-current)).
At this earlier stop Arrow reopening still required explicit listener-contract
reconciliation, subsequently completed without a new production correction; the
latest rendered stop above now governs. All original cases/caps remain, including
original cases/caps/cumulative cost. No automatic geometry tuning, silent signal
filter, partial runtime merge or renamed allowance successor is authorized.
Verified archive `/srv/mudds-work/arrow-whole-lod-renewal-20261118/records.tar.gz`:
**16,710,009bytes /88members**, SHA256
`35d5904062a7e9b9b77ccde4a27daa523e6874d07e0cfd6dbe25e695771441f5`.
All members/source bundle verified; both raw failures/diagnostic/contributor data,
old archive and full source preserved. Owned worktree/branch/processes/scratch
removed after fresh remote/ownership/exact-tip checks; root contains only archive
and closeout with actual cumulative cost. Unaccepted Paradox gunnerc743 remains
protected. [Earlier geometry stop](#arrow-whole-lod-current) remains historical.

<a id="arrow-whole-lod-current"></a>

### Arrow complete static exterior LOD — PARKED,unmerged

Unaccepted **7a33796ad4152bbfbafe77854964a673083dd7f4** is preserved in the
verified archive below. Existing CRAFT-ACCEPT-ARROW/current-craft-LOD member stays
open; Main runtime and accepted checkpoint **2cf0a3f** are unchanged.

The previous typed ancestor-membership failure is corrected, and independent
review corrected a passive denominator error: the original hidden MastStem
contributed160triangles/one submission despite being invisible. Real initial-close
surface/copy census now matches the snapshot exactly, preserving the hidden node
and every original static member. No close geometry or acceptance budget changed.

First actual focused runed62 failed at **29,416far /50,496close triangles**.
One actual initialization traced128original source contributors summing exactly
29,416; evaluated cut/opening skins, nozzles and fallback meshes retained close
resolution. The sole substantive correction adds constrained runtime edge
collapse per evaluated material surface, preserving open boundaries, feature
chains/junctions, endpoint attributes, manifold links, winding and accumulated
surface constraints. Existing cheap recipes, complete source membership, all
close meshes, selector/cameras and gameplay authorities remain unchanged.

**Final focused source fails the original cost gate:** far **15,004** versus close
**50,496**, **29.713%** against the fixed25% maximum **12,624**; excess **2,380**.
Submissions pass8≤119. Plane-grid reduction/exact boundary/orientation, independent
visible census, hidden-mast preservation, actual healthy Main berth, full modern
membership and the first0/100m authority/resource observations pass. Full boundary/
camera/cockpit/lifecycle/suite completion is unproved. Exit143 after first-error
abort, **45.616s including owned reap**, no success marker; source/cache/HEAD/clean
all pass. Independent FINAL_GO/PACKAGE_GO are withheld. This is a real geometry
budget failure, not another fixture/census error. No partial runtime is merged.

The remaining four source cases, all12 original rendered images, PCK5, paired
exports/startup3/maps/audit9/eight checkpoint files are **NOT_RUN**, stopped after
this first required failure. No new visual/native/frame-rate/ordinary traversal
qualification is claimed. Original300s component,90/110s capture and900/960s
ordinary limits stay fixed. No ratio, silhouette, cutout, material, camera,
geometry-error or deadline relaxation and no second geometry-tuning attempt.

Selection **2026-11-18 00:20→01:50UTC**,90minutes ALL-IN, closed early at the
final failure. Latest owner23:37:41 renewal **1/1 substantive correction used**;
historical1/1 and26.8626971minutes retained. Root's initial mechanical typed-API
charge was explicitly reclassified under the routine-repair policy, preserving
both records; this was no new allowance reset. Current/cumulative actual cost
is in adjacent closeout. Reopening requires fresh owner-authorized substantive
allowance and a concrete plan removing at least2,380more far triangles while
retaining all original geometry/topology/visual/runtime/package/cap requirements.
An identical replay or another label cannot reopen this card.

Verified archive `/srv/mudds-work/arrow-whole-lod-20261118/records.tar.gz`:
**12,262,232bytes**,88members,
SHA256 `801c458a5ccc17364e324c665f0552c930efbda0417a1eeffb261f4aa099afee`.
All failed source/raw, original archive, contributor probe, accounting history
and verified complete source bundle remain. Owned processes/worktree/branch/
scratch removed; remote branch absent; owned root only archive+closeout. Separate
unaccepted Paradox gunnerc743f585d remains protected. Native/human/fullcraft/
fullgame gates stay open, hosted CI off. No next card selected.

<a id="cinder-loadmaster-receipt-current"></a>

### Cinder accepted Loadmaster receipt captions — DONE,2cf0a3f

Accepted source **2cf0a3fb8b232ca13bea921abd1b3a7b2dbbf8e6**, merged/pushed
as **d1f0b7b0f9aecdeb05d2b224b3a724283e8fcdb0**. Existing
[COMFORT-CAPTIONS receipt member](docs/ROADMAP_BACKLOG.md#cinder-loadmaster-caption-receipt-contract)
now publishes seat ID from the authoritative admitted assignment. Actual
Loadmaster submit reaches both existing seat-occupied/manifest-ready cues through
the production adapter/router/Director/GameFlow/HUD/one caption service. Both
fresh captions retain exact text/HIGH/!/90; duplicate receipt adds none, normal
release emits once. Client seat spoof still refuses; cargo/reward/movement/helm/
navigator and network admission authorities are unchanged. Later Light/Dynamic
content remains included. This closes the runtime component member only.

All five complete source suites and the same five actual Windows-PCK fixtures
pass under unchanged300s caps: producer17/router32/realMain48/networkbridge12/
physicalcabin37 assertions,146each environment. Every actual exit0/original
marker1/raw0/source-cache-HEAD-clean guard passes. Packaged fixtures are byte-
verified exact committed tests plus entry source-isolation guard, run from blank
source directories. No synthetic positive accepted receipt replaces real submit.

Trusted4.7.1 Windows template was hash-verified at the actual private XDG path
before export, resolving the October failure. Clean paired exports, strict
startup3(exit0/exactoneSTARTUP_MENU_READY_OK/raw0), exact Linux6members/modes/
extractedELF identity, equal1611-entry complete maps, reviewed one Cinder gdc
change plus82 byte-proved node_ids-only scene changes/no UID-class changes,
existing audit9 and eight actual checkpoint files pass independent source/release
review. Preview is a byte-identical labelled6e15126 reference, not new caption
render evidence. Ordinary native FIRE/full crew/network/world/COMFORT and
nativeWindows/GPU/device/human/audible/fullgame gates remain open/NOT_RUN;
hosted CI remains disabled. All36 original parents/ten phase gates stay open.

Window **2026-11-18 00:00→01:00 UTC**,60minutes ALL-IN; latest owner23:37:41
renewal **0/1 used**, prior1089seconds/18.15minutes and historical1/1 retained.
Actual current/cumulative cost is in adjacent closeout. October typing/export
failures and source are preserved, not rewritten as passes. Verified archive
`/srv/mudds-work/cinder-loadmaster-receipt-20261118/records.tar.gz`:
**12,617,693bytes**,130members,
SHA256 `6582e7783acb57e41f02b86189f5c9ad5ebc3789913a9bcd6da8d4d0768838cc`.
Source bundle and eight published artifact hashes verified. Accepted source was
in pushedmain before exact-tip local branch deletion. Owned worktree/processes/
branch/scratch removed; remote task branch absent; root contains only archive
and closeout. Unaccepted Paradox gunnerc743f585d remains the protected branch
exception. No next card selected.

<a id="dynamic-cold-recovery-current"></a>

### Dynamic card 9 cold recovery — DONE, f3cf6bb

Accepted source **f3cf6bb06fa5f0920830afd7308440ac6d3db011**, integrated/pushed to main with fresh paired checkpoint.
Dynamic saves an on-foot home preference; a fresh process retains supported
station spawn/camera/control without restoring helm authority. The preference
resolver accepts a sealed craft only when healthy, unpiloted, stationary and
supported at its exact occupied home with live enabled unreserved access.
Actual physical boarding still requires normal open access. Other craft,
shared storage, four-field format, geometry and flight values are unchanged.

Six fresh source regressions pass, including the full ordinary Main journey
**175.447/300s** and lifecycle **308.593/360s**, with actual clean shutdowns.
The eight real-file source cases prove committed/restarted walking/reboarding,
legacy pilot/on-foot compatibility, actual directory refusal and retry, and an
owned process killed after flushing 32 invalid temporary bytes. Its exact last
committed primary survives; a separate reader recovers and retries normally.
Unrelated FOV 87, actual tutorial progress and four Titan parcels remain intact.
Actual final PCK repeats all eight cases and both complete original gameplay
journeys in isolated empty source directories. Paired exports, three strict
menu-ready startups, exact Linux archive/modes/extracted ELF identity, complete
equal package maps, reviewed GameFlow-only production delta, all nine existing
package predicates and eight actual artifacts pass independent review.

Three existing safe-start negative-case warnings and one deliberate invalid-
partial JSON parser error are narrowly reviewed and retained as expected;
no unexpected diagnostic is accepted. The original source wrapper stopped on
that expected parse diagnostic after all underlying cases passed. Independent
completion verifies all 11,759 source files byte-exact, unchanged HEAD/clean tree,
and all 323 cache entries/directories predating the actual baseline. The PCK
runner records its cache hash before/after directly. No failed result is erased.

Original **21:28:48 → 22:43:48 UTC, 75-minute all-in window** retained; correction
**1/1 used** under owner 21:35:22 renewal. Actual failures/operands are retained:
first fixture missed real Titan initialization; caller fixes address explicit
bool typing and strict JSON float dictionary values. The first committed
writer passed but reader exposed the real closed-access resolver gap. Closed
access already blocked generic autoboarding; the sole production correction
preserves the home preference and honest offer for a sealed craft without granting entry.
No original route/assertion/cap is reduced. Native Windows/GPU/human/network,
broader save/full-craft/full-game gates stay open; all 36 parents / 10 phases remain open.

Owned worktree/process/branch cleanup complete; current remote task branch is
absent. Unaccepted Paradox gunner branch remains protected. Source and all raw
attempts are verified in
`/srv/mudds-work/dynamic-cold-recovery-20261117/records.tar.gz`
(**23,925,647 bytes**, **408 members**,
SHA256 `77e170947bdc353fc6784da68ef541b92d36ef35d6fc2fa38e10fc3053a93076`). Adjacent `closeout.json` records actual all-in
elapsed time, final pushed commits, artifact hashes and cleanup accounting.

<a id="cinder-light-choice-current"></a>

### Cinder Light role-choice card — DONE, 6e15126

Accepted source **6e15126b2f07df22934c22e7a680829bf35916f4**, merged/pushed with a fresh paired checkpoint.
Only Light approach/available gains the exact registry reading
**FAST RESPONSE // HIGH DRAG WHEN COASTING**. Full craft identity and original
instruction clauses remain across title/body; the complete literal rated-facts
line remains, and the exact observed shape/state sits beside the final
instruction. Titles measure 320/244px within 365–366; body 54/63px at normal 16/11px
fonts inside the unchanged 396×112 card. Other craft/states and actual boarding,
profile, weapon and save authorities remain unchanged. The original six global
signatures/non-dominance/minimum 14 of 16 remain; Light's seventh speed signature
has explicit small-band scope.

All four full source suites and all four actual exported-PCK suites pass under
the original 300s limits, with original markers, zero diagnostics and stable
source/cache/HEAD/clean guards. Both Light states fit all six original viewport/
scale cells with unchanged 1px body tolerance. The same opt-in HUD run executes
every default case before producing the two required 1280/1920 available-card
PNGs at UI 1; both were actually inspected, and final-commit images are byte-
identical. This is the production HUD component setup, not ordinary world/native
qualification. Legacy capture paths/registered sets stay unchanged.

The first source run exposed the differentiation fixture's stale nine-craft
census. It now requires all fifteen exact accepted identities and applies all
original handling/separation/trade-off/signature checks to all fifteen, while
retaining original-five colour/seating/interior cases. No production repair or
case removal was needed. The exact test-only colour helper is inlined with
byte-reconstructed identity solely for the PCK external fixture; every original
assertion and duration remains. The registry fixture's isolation guard uses its
actual `_initialize` entry point.

Clean paired exports, three strict menu-ready startups, exact Linux archive/
modes/extracted ELF identity, equal complete 1,611-entry package maps, reviewed
four-script delta, all nine existing package predicates and eight actual files
pass independent release review. Native Windows/GPU/human/Main cold-render,
full normalized role budgets, other Cinder/full-craft/flight/art/network and
final-game gates remain open; all 36 parents / 10 phase gates stay open.

Owner 21:35:22 renewal supplied 0/1; the sole known-failure packing repair uses 1/1.
Original **22:38:00 → 23:23:00 UTC, 45-minute all-in window** retained. Prior cumulative
**50.5055364 minutes** stays historical; actual new and cumulative cost are in
adjacent `closeout.json`. Source, all prior failed attempts and the actual stale-
census failure remain in verified archive
`/srv/mudds-work/cinder-light-choice-packing-20261117/records.tar.gz`
(**21,962,945 bytes**, **146 members**,
SHA256 `d8a299333ac9aac7d8ce968fd23ad40940f1c2ff69e3b6d0717fdaca8837bd49`). Owned process/worktree/branch/scratch cleanup
is complete; remote task branch absent. Unaccepted Paradox gunner work remains
protected. No partial registry/UI acceptance or font/card/content/case waiver.

### Previous Cinder Light title/body attempt — historical, unmerged

Candidate **1ef02d4a0f0f786bdc4ce581b392bc6a1b2b28b9** is unaccepted.
At that stop Main runtime/latest playable checkpoint **ec8cfda** were unchanged. Full required
HUD execution exits1 in**27.667/300s**, marker0, raw18FAIL diagnostics;
source/cache/HEAD/clean-worktree guards remain stable. Dependent suites stopped.

The exact trade-off in the retained normal16px title needs**369px**, while the
actual label has**365–366px** across both viewports/all three scales. Production
title clipping/ellipsis is enabled, so this is a real full-text fit failure.
Available-body height fits after the move; Light approach still needs**73px**
inside**63px** in every case. Complete approach instruction/facts/shape/state
were retained and the unchangedbody1px tolerance fails. No font, card geometry,
text/state content, viewport or scale case was reduced to accept it.

One owner18:58:40-renewed correction**1/1 used** moved the old50134b4 extra
trade-off line into the existing title for Light approach/available only.
The original six-case available matrix and all other craft/states remain;
current validation also checks complete approach title/body in each same cell.
The first measured title-packing attempt fails; no alternative implementation,
subset registry/choice delivery or automatic successor/reset is accepted.
Remaining3source suites, two1280/1920 screenshots, PCK4, exports/startup3/
maps/audit9/eightartifacts and integration are **NOT_RUN**. Full craft/normalized
role budgets, other Cinder roles, native/human/whole-Main and finalgame gates stay
open; CI remains disabled.

Original renewed all-in window**20:58:50→21:43:50UTC2026-11-17 (45minutes)**,
original300s suite/capture caps and prior**30.095minutes** remain preserved.
Reopening needs an authorized bounded packing proposal that demonstrates the
complete title/instruction/facts/exacttrade-off/state at normal16/11px fonts
inside the same card under all six size/scale cells, then every original gate.
No implicit allowance renewal or font/card/tolerance/case waiver.

Verified archive `/srv/mudds-work/cinder-light-choice-renewal-20261117/records.tar.gz`:
**7,851,217bytes**, SHA256 `589b73edf0e582dfe4fc132e2bd01570cbbf7ca6958ef7d073e358fba0cc487a`,
**99members individually reread/hash-verified**, including exact verified source
bundle, prior history/source, frozen contract, actual failed HUD raw/guards and
root/implementer stop review. Adjacent closeout records actual/cumulative cost,
pushed docs and exact owned branch/worktree/process/scratch cleanup. Unaccepted
Paradox gunner backup remains retained. No code was merged merely for cleanup.

<a id="dynamic-lifecycle-current"></a>

### Dynamic destruction and reuse — card8 DONE, ec8cfda

Accepted source **ec8cfdaf2e315ba89df1ceabab47c5a021517209**, merged as
**da778c5c6d36660490abb96fae71b80fc7f6d1c1** and pushed. The actual solid shell
retires under the shared destruction serial and returns on accepted reuse.
Main permits healthy reuse only empty, supported, safely clear and OFFLINE at
its exact occupied home, and dead reuse only through the matured existing
regeneration transaction. Pending terminal collision retirement refuses before
mutation. Healthy reset preserves the exact occupied home token before public
signals; ordinary next departure releases it and landing acquires a fresh lease.
No shared HeroShip changes, geometry/numeric-definition/weapon changes,
duplicate craft, ledger or lease framework were introduced.

Full source11 and actual source-isolated Windows-PCK7 pass unchanged cases/caps,
exact markers, raw diagnostics0 and source/cache/HEAD/clean-worktree guards.
Dynamic full Main lifecycle passes**295.544/360s source,265.443/360s PCK**:
actual registered-opponent destruction, same-Player supported recall, competing
lease delay, normal timed same-instance regeneration, recovered flight/home/
exit, atomic healthy reset, third complete physical flight/home/exit and normal
UI Quit. Exact occupied token stays valid during both callbacks with no berth
release/reacquire events; nested reset refuses unchanged. All14other craft and
home leases remain intact. Source/PCK service and Titan lifecycle regressions
pass; every full Main primary persists clean_shutdown/clean/session_ended.

Cold fixed nominal/dead/regenerated captures pass**12.980/90s**, full960×540,
same camera/eight frames/privateXvfb+x11+Dummy. Fresh paired clean exports,
strict menu startup3, exact Linux6-member archive/modes/extracted ELF identity,
all1611 equal Windows/Linux payload entries, reviewed baseline delta and all9
existing package predicates pass. Eight actual artifacts are published in
repository builds/windows and builds/linux, including EXE/ZIP/notes/preview.
Independent source/runtime/capture and final artifact reviews grant FINAL_GO
and PACKAGE_GO. Windows PCK checks here use pinned Linux Godot; native Windows,
GPU, audio, human readability and Main cold-render gates stay NOT_RUN/unresolved.
This closes card8 only; durable fresh-process recovery/card9, save, multiplayer,
full craft qualification and the original36parents/10phase gates remain open.

Owner18:58:40 renewal**1/1 used** for the measured atomic healthy-home lease
correction. Fresh all-in window**18:59:18→20:14:18UTC2026-11-17 (75minutes)**
retained. Prior55.36456625minutes, failures, source and historical allowance remain
preserved. Build-note wording maintenance correctly distinguishes source runs
from source-isolated PCK runs; no runtime/check/threshold waiver.
Verified archive `/srv/mudds-work/dynamic-lifecycle-renewal-20261117/records.tar.gz`:
**34,953,965bytes**, SHA256 `5dcd19e83eb90f9a67e171f37761f20af8664b10d33f23fe034138c9f6a742d8`,
**396members individually reread/verified**, including source bundle and
all original parked source/raw records. Adjacent closeout records actual all-in
and cumulative time, pushed Main and exact owned branch/worktree/process/scratch
cleanup. Separate unaccepted work/paradox-gunner-1116 remains retained.

Previous parked attempt (historical; superseded by accepted delivery above):



Candidate **5ff419f615cc3b03199a4cec50123b55ef6ed80d** remains unaccepted.
Main runtime and latest playable checkpoint **8b91aae** are unchanged. The
candidate fixes separate-shell destruction visibility and occupied reset
preflight, but fails the complete healthy ordinary-return reset requirement.

Actual final diagnostic: reset commits, all17 health/body/camera/collider flags
pass and component generation advances2→3. The actual home berth nevertheless
becomes unreserved/unoccupied, with an empty current token while Main retains
its old cached token. HeroShip reset cleanup calls
`_end_landing_for_lifecycle(reset_for_reuse)` and releases the completed landing's
retained occupied lease. A healthy physical craft without its exact owned home
lease cannot satisfy this card. FINAL_GO/PACKAGE_GO are withheld.

The focused lifecycle fixture passed19.474/120s on124c16d75, including immediate
reset refusal during queued collision retirement, later reset before the old
hide timer and all25 colliders enabled afterward. Full Main passed the actual
registered-opponent destruction, supported same-Player recall, competing-lease
delay, normal timed same-instance regeneration and physical next flight/home/
exit prefix. It failed at healthy return reset; final reboarding/reuse/normalQuit,
remaining source regressions, allPCK7, captures, exports/startups/maps/audit/new
checkpoint remain unperformed. Prefix successes do not close the card.

Original18:00:29→19:15:29UTC2026-11-17 all-in75minute window and every original
case/cap remain. Sole substantive correction**1/1 used** fixed the measured
queued-disable race; camera setup, bounded recovery-fall classification and
compiler/diagnostic maintenance remain recorded separately. Reopening needs an
authorized bounded atomic healthy-home lease-preservation correction plus the
full unchanged acceptance matrix. No automatic reset or renamed successor.

Source/raw/diagnostics and independently reviewed failure are preserved in
`/srv/mudds-work/dynamic-lifecycle-20261117/records.tar.gz`:
**11,188,546bytes**, SHA256 `b6b360fd797214bd3b18ed6196e6077b81c92f6a07ebb90da323dda9aa62bebd`,
**164members individually reread/verified**, including a verified
exact source bundle. Adjacent closeout records actual all-in time, pushed docs
and exact task branch/worktree/process/scratch cleanup. No candidate runtime was
merged or checkpoint published; only separate unaccepted Paradox gunner backup
remains retained. Native/human/Main cold-render/full-craft gates stay open; CI off.

<a id="dynamic-components-current"></a>

### Dynamic five-component damage and service — card7 DONE

Accepted source **8b91aaec5a2ce2ec0c9c280f043bc5c581a12a95**, checkpoint **8b91aae**. Real physical hits now
select actual nose armor, both shoulder assemblies, central systems wall and
both aft engine pods, with existing shared localized impaired/failed cues.
Five existing ledger IDs/radii/health/stages/repair and adopted hull/handling/
weapon settings remain. A candidate-only geometric routing guard maps either
engine pod to the existing common engine channel; other attribution is inherited.

Source11 and actual exported Windows-PCK5 pass: original access profiles,
foundation, five-component controller/cue proof plus ten transformed engine-face
contacts, full Dynamic two-sortie/third-board Main and full additional normal
spawn/damage/airborne-refusal/own-home/passive-service/two-sortie/third-board journey,
Titan component/Main and Paradox primary/definition/registry regressions.
Every complete Main case ends by normal UI Quit with actual persisted
clean_shutdown/clean/session_ended. Ordinary home service restores components,
clears cues and regains fire while retaining damaged hull through exit/reboard.
All original cases/caps and source/cache/HEAD guards remain.

Clean paired exports/strictstartup3/exactLinux6/equal complete payload maps/
reviewed delta/audit9/eight artifacts pass independent scoped FINAL_GO/PACKAGE_GO.
Cold standalone nominal/impaired/failed images retain fixed960×540/FOV52/eight
rendering frames; they hold actual post-hit snapshots with only staged craft
physics paused. Automatic Main repair remains separately exercised. Main cold
first-frame, native/human/readability/full-craft gates stay open/NOT_RUN; CI off.

Original17:03:10→18:18:10UTC2026-11-17 all-in window remains. Actual failed
473200271 left-engine→port-wing attribution and subsequent mechanical placement
error remain archived; sole substantive correction1/1 used under owner16:53:33
renewal. No deadline, geometry, radius, controller or acceptance relaxation.
Verified archive `/srv/mudds-work/dynamic-components-20261117/records.tar.gz`:
**35,865,519bytes**, SHA256 `054fd5e52885587a3f567e13f2b10c7e7d9988e6bfa9595294f6a6577b4194b1`,
**300members reread/verified**. Adjacent closeout records final
all-in time, pushed Main and exact task branch/worktree/process/scratch cleanup.
Only separate unaccepted Paradox gunner backup remains retained. Dynamic card6
full target/comparative-handling and later lifecycle/save/network/fullcraft remain
open. No next task is selected by this closure.

<a id="grounded-floor-contact-parked"></a>

### Grounded slope contact — PARKED, unmerged

Candidate **79c4d82211b6c342c1e9ada71ea327b8ffd3300c** is not accepted. Source10, PCK6,
three strict startups and the existing nine-predicate package audit passed;
all five complete Main journeys persisted clean_shutdown/clean/session_ended.
The proposed shared Player runtime change is still unmerged and no new build
was published. At that closeout, playable checkpoint1816be5 and Main15craft/15occupiedhomes
remained unchanged; the separate Vortex berth stays parked.

Two unresolved acceptance limits prevent publication:

- The frozen unchanged Main threshold preview failed its cold90s limit. A
  read-only diagnostic measured a deferred display override; the narrow caller
  correction then enforced actual960×540/content960×540, exact camera
  (43,3,18)→(43,1,24.8),FOV52 before drawing. That correct-view run also timed
  out without an image. Actual software-renderer failure remains unresolved;
  no camera, material, quality or time-limit workaround was accepted.
- Exact new Main-route and full PlayerStep controls also PASS the old accepted
  1816be5 executable. Therefore these cases do not deterministically exercise
  the recorded ascending-contact failure, and their green results cannot prove
  that this candidate removes it. Both positive old controls are preserved.
  A deterministic old-fail/new-pass compound threshold transition is required
  before the change can be called a qualified fix. Existing recorded contact
  operands remain valid evidence of the earlier failure, not proof of repair.

A seven-artifact physics-only review draft was independently checked, with
preview failure explicit, but its scope question was withdrawn when the
old-package controls exposed the additional regression-sensitivity gap. No
owner preview waiver can replace proof of the runtime repair. FINAL_GO and
PACKAGE_GO remain withheld. The draft and its binaries are archived, not
published. No source, runtime or renderer goal receives completion credit.

The original window was **2026-11-17 15:09:03→16:39:03UTC**,90minutes ALL-IN.
Definition15:15:18 preceded15:24:03. Fixture compiler/gravity-baseline failures
and all corrections remain retained. The sole charged correction1/1 changed
only the new observation window to50–60 real ticks while preserving physical
4m/1.3m endpoints and the original fullsuite300; runtime/tuning stayed unchanged.
The task exceeded its deadline during archive/closure. Owned cleanup completed
at16:43:37UTC, already94.57minutes; final push and full elapsed/overrun are
recorded in `closeout.json`. Prior related berth cost30.1438699minutes remains
attached, not reset away. No automatic renewal, renamed successor or blind retry.

Verified source bundle, all raw/caller controls and candidate binaries:
`/srv/mudds-work/ascending-floor-support-20261117/records.tar.gz`,
**493467248bytes / 3046 independently reread/hash-verified members**,
SHA256 **eb868791752ed7df5a4788ef9cad7001e14e5b8c6ba1d3dc78e07b315017088a**.
Source was preserved before exact-tip deletion of its unmerged branch. Task
worktree/processes/loose files are removed; the folder contains only the archive
and `closeout.json`. Main is the only worktree. The unaccepted Paradox gunner
local/remote branch atc743f585d0a70beb0e6100b34a47147d16280e08 remains explicitly
retained. All36parent/ten phase gates and native/GPU/device/audio/human/readability/
fullcraft/network/travelling-occupant gates remain open/NOT_RUN; CI stays disabled.
No next task is selected.

<a id="vortex-home-berth-parked"></a>

### Vortex home berth — card3 PARKED, unmerged

The candidate is **not accepted**. Production candidate
**40c57f89208c69e7c1c2a4a14950888ac86997ba** and read-only diagnostic successor
**e6b51e070391a86120dea0bc531b95bbe6983dc6** retain the proposed empty home at
(180,.38,-30), signed14×28m deck,2.8m dogleg and conditional Utopia rail portal.
New module/registry fields, exact old15 home snapshots, leases, closed whole-hull
fit and complete departure/approach/chase-camera prechecks passed. The required
full station walk failed before reaching the new geometry, so none of this
candidate or its source-only prechecks is merged or counted as a delivered berth.
Main remains **15 usable pilot craft / 15 occupied physical homes**, with current
accepted checkpoint1816be5. Vortex still awaits its home and Main integration.

Actual failure: on the unchanged Operations Pod threshold at
**(42.98533,-.016553,21.79902)**, the actual radius.38/height1.94 Player capsule,
queried with margin0/current mask7/self exclusion, intersects the threshold by
**.0001095626576m**. Its scene/server/shape transforms agree. Completed frame860
rises.001776m from the previous foot position at unchanged5.8m/s, on-floor,
step_up empty; separate head query is clear and flat support below remains.
The Player server pose is from the preceding frame, but substituting it would
hide the current completed capsule contact against synchronized static geometry.
One unchanged full-case diagnostic replay reproduced the exact contact and
independent review confirmed **PARK_REQUIRED**. Original failed raw data remains.

Existing Utopia tests use a query-only .005radius/.01height contact skin while
preserving the actual body. This card explicitly froze an unchanged full-shape
query, so adopting that skin, moving the observer, changing the route or raising
an epsilon after failure would waive its requirement. A shared ascending-floor
contact repair or alteration of the old threshold is outside the frozen ownership;
Player and old station geometry changes are excluded. The one substantive
production correction remains **0/1 unused**, not a permission to expand scope.
No automatic renewal, renamed successor, subset acceptance or blind replay.

Two earlier fixture-only errors are retained: explicit bool typing and a copied
Katana-only receiver lookup. Their minimal corrections changed no production,
route, body, fit, sweep or time-limit requirement. The full new-berth case reran
from each clean successor and stopped at the first unexpected failure. No
remaining source matrix, PCK, export, startup or rendered package gate was run;
no new checkpoint was published. Definition was frozen14:44:46 before14:53:06;
original window **2026-11-17 14:38:06→16:08:06UTC**,90minutes all-in, remains the
accounting boundary. All prior accepted runtime remains unchanged.

Closure: exact unique production/diagnostic source and all failed raw/caller
controls are preserved in `/srv/mudds-work/vortex-berth-20261117/records.tar.gz`:
**17741467 bytes / 119 independently reread/hash-verified members**,
SHA256 **4acd6bafc35aabe8eb56c6ded822c41267c003201fda4bc90f38cd24cf79c03d**.
The source bundle was independently verified before deleting the unmerged owned
branch by its exact expected tip. Task worktree/processes/loose files are removed;
the folder contains only this archive and `closeout.json`. Fresh remote tips
and worktree ownership were checked before and after cleanup. Main is the only
worktree; only the explicitly retained unaccepted Paradox gunner local/remote
branch remains. Final push/time/cleanup proof is retained in `closeout.json`;
no new playable artifact or roadmap completion credit is claimed.

Reopening requires the actual shared ascending-contact gap to be resolved in an
authorized bounded runtime task, then the entire original berth contract with
its full routes, full-shape oracle and original caps. All36 parent outcomes,
ten phase gates, native/GPU/device/audio/human/readability/full-craft/network
and travelling-occupant gates remain open/NOT_RUN; CI stays disabled.
No next task is selected.

<a id="vortex-access-delivered"></a>

### Vortex physical stern access and descending capsule recovery — card2 DONE

Accepted source **1816be59e164d5f3862bb3c812ba4f83b2e028e2**, merged via **757b8bb852d43529fad6c63f3f2914e17183e706**, checkpoint **1816be5**.
Same actual Player completes the full supported apron→physical side control→
stern ramp→vestibule→aisle→helm approach→full return→seal/reopen route twice,
separately at identity and translated(30,.38,-20)/yaw35. Source 38.772/38.991s
and actual Windows PCK 37.698/37.627s, each within original180s caps.
Every completed walking tick retains actual full-capsule/head clearance, support,
continuity and interior registration/retirement. Closed/unsupported/active-engine
refusals remain; the fixture's engine-state checks use existing direct setup and
do not establish an ordinary seated pilot journey. No new pilot claim/release,
passenger, berth, Main or travelling-occupant qualification is claimed.

Measured original failure: descending helper early-accepted a correction length
.00193043 and contact depth .000387543 below safe_margin .002 while the unchanged
capsule still intersected SternRampFirstCollision. Scene/server geometry agreed;
no envelope or clearance waiver was justified. Shared Player recovery now tests
its unchanged full shape at the recovered transform with margin0/current mask/
self and actual exception exclusion before success; if contact remains it uses
the existing positive-up projected correction. Existing four attempts, maximum
lift/descent, tangent, normal, headroom, wrapper and remote-support guards remain.
No capsule shrink, tolerance inflation, gravity/mask/reach or route/cap change.
Vortex closed/deployed/intermediate collision/render geometry remains inside the
original envelope and deployedz≤12.0001; all16 approved tuning fields preserved.

Source9/PCK6 pass exact committed fixtures, all original cases/caps,
exit0/one marker/raw0/source-cache-HEAD guards. Full existing Player step suite
retains shallow/jump/headroom/thin-pad/remote/cache/wrong-frame cases and adds
real convex1:4 full-capsule-clear descent in both frames. Complete source Titan,
Katana and Utopia Main journeys and complete packed Titan/Katana Main journeys
all persist actual clean_shutdown/clean/session_ended. Source fixture adapters
add only source isolation and exact excluded literal data, without runtime edits.

Clean paired exports, strictstartup3, exact Linux6members/types/modes/ELFidentity,
complete equal Windows/Linux maps, actual accepted1a8c084 baseline delta and all9
package predicates pass. Three original cold fixed960x640/FOV52/eight-frame views
pass in 10.191s/90total, privateXvfb/x11/GLES/Dummy; root/reviewer inspect actual
images. Independently reviewed eight artifacts are in repository builds, not
Downloads. All15Maincraft/homes remain. NativeWindows/GPU/device/audio/human/UI/
fullcraft/network/travelling occupants remain NOT_RUN/open; full Main rendered
shader coverage remains open. CI remains disabled.
All36parents/10phasegates remain open. Previous failures and cumulative cost are
retained; owner renewal supplied one substantive correction, now1/1 used.

Closure: source/runtime/test changes are contained in pushed Main **13516a0e60fcf1c80f4f4bf5bccb4a1878d0595b**.
Verified source bundle and all raw results/caller controls are retained in
`/srv/mudds-work/vortex-access-20261117/records.tar.gz`:
**37127429bytes / 488 independently reread/hash-verified members**,
SHA256 **9eafdc0771c549d31bd4d3e5d0b9bfdcbd482a5acd9d1e0bfc2ff2fa7970aebc**.
Owned source branch/worktree/processes and loose task files are removed; the
folder contains only this archive and `closeout.json`. Fresh remote tips and
registered ownership were checked before exact-tip deletion. Main is the only
worktree; the unaccepted Paradox gunner local/remote branch
`work/paradox-gunner-1116` atc743f585d0a70beb0e6100b34a47147d16280e08 is explicitly
retained. Final push/time/cleanup/artifact proof is recorded in `closeout.json`,
including the original13:47:48→15:17:48UTC window and prior49.296159minutes;
no historical cost or failed case was reset away.

No next task is selected. Remaining Vortex work begins with its actual reachable
home berth; Salyut berth/Main and other named incomplete runtime cards remain open.

<a id="katana-main-pilot-delivered"></a>

### Katana fifteenth Main pilot craft — cards4/5 DONE

Accepted source **1a8c08427e2c7e501f23f567a235e71ed655d1eb**, merged via **477b744b4743b7d42d4109af98fc36ee3be2b18e**, checkpoint **1a8c084**.
Actual Main Katana owns its delivered exact home(72,-.02,-30), giving15craft and
15occupiedhomes. The same ordinary Player completes Boot/Begin Shift/fullstation/
portcanopy/ramp/helm, two usable flight/approved pulse/strict home/OFFLINE/inside
release/full port walks, third normalclaim/release/exit and the full original
station reverse to spawn/normalUIQuit. Source190.61s/300 and actualWindowsPCK183.438s/300,
claims3/releases3; every Main run persists clean_shutdown/clean/session_ended.
No body/pose/velocity/mask/gravity/clock forcing substitutes for ordinary play.
All14oldcraft/sourceIDs/settings/poses/currenthomeowners/tokens remain intact.

Main-only pilot_weapon_fitted enables unchanged approved Arrow hitscan480m/24/
.38s, unique1114, onecentre muzzle(0,1,-6.2); original standalone default stays
unarmed. Actual approved firing is usable, not target-damage/combat qualification.
Rigid authored shell stays aligned with physical collision through turns; separate
cosmetic presentation ownership retains all original vertices/materials/paths and
16trial fields. Physical approach/exit requires exact current home/lease/actor/
area/seat/body/support/OFFLINE and pre/postopening revalidation. No travelling
cabin, crew fittings or cargo authority is added; network qualification stays open. Eye query uses the same authoritative physics snapshot as collision,
unchanged.1m sphere/no exclusions, MainWORLD|SHIP/standaloneSHIP; no pose writes.
Console actual15rows+header glyphbounds1.0912×1.408m fit3.76×1.46m screen at the
unchangedfont40/pixel.0016, without shrinking text or changing authority.

All source18/PCK6 frozen cases pass exact committed fixtures, original caps,
exit0/one marker/raw0/source-cache-HEAD guards. Source includes original foundation/
both full access/actual occupied Katana berth, definitions/boarding/complete station
registry/feedback/console/allfiveoldermodernhomes and complete Katana/Utopia/Dynamic/
Titan Main profiles alone. PCK repeats full Katana Main/foundation/access2/berth/
Titan; adapters add only raw-source guards and exact excluded data inlining.
Clean paired exports/strictstartup3, exactLinux6members/modes/extractedELFidentity,
complete equal package maps and accepted7a8f012 reviewed delta, original three
cold fixed960x540/eightframe actual Main views(78.956s/90 total), audit9/eight
published artifacts pass independentFINAL_GO/PACKAGE_GO. Captures retain the same
camera poses/FOV and actual Main ship; only unrelated presentation cards cleared,
baseHUD/objective/radar retained. Images do not qualify ordinary play/UI readability.

Selected12:46:24→14:16:24UTC90minutes ALL-IN from first mapping through final
owned cleanup; definition12:58:28 before13:01:24. Production correction0/1.
Comparative handling/actual target damage/service/destruction/save/recovery/network/
fullcraft/nativeWindows/GPU/device/audio/human/UIreadability/fullMainshader gates
remain open/NOT_RUN. All36parents/10phasegates stay open; CI remains disabled.
Final archive, actual all-in cost and branch/process cleanup are recorded below.

Verified task archive `/srv/mudds-work/katana-main-20261117/records.tar.gz`:
**44433454bytes**, SHA256
`0262fb82d0f4f4a552b1bddf6708f9db3b5ebb031988e77e50bf9d52fdb2476a`;
**906members** read/hash-verified, including exact source bundle, all18source/
6PCK results and actual primary stores, original cold views, complete package maps,
reviews/audit9/eightartifact hashes and publication proof. Archive/owned cleanup
completed2026-11-17T13:46:11.131019+00:00 at59.786minutes from12:46:24UTC;
final documentation/push/verification time is included in closeout.json's final
confirmation. SourceC is contained in pushedMain and identical to its runtime/tests.
Task worktree removed clean, local branch deleted by exact-CAS, remote task branch
freshly confirmed absent; owned Godot/Xvfb/supervisor processes gone. Scratch folder
retains only archive+closeout. Only Main worktree and the unaccepted retained
Paradox gunner c743f585d0a70beb0e6100b34a47147d16280e08 local/remote branch remain.
No next task branch opened here. Production repair0/1; no failed gameplay attempt
or extra evidence version was substituted for this delivery.

<a id="katana-home-berth-delivered"></a>

### Katana reachable empty home berth — card3 DONE

Accepted source **7a8f01284f2f1d00becf7ed4ae16364e08c30711**, merged via **8b22418c745c5be5bc9c066bd9e985f3bc9a09e5**, checkpoint **7a8f012**.
Same retained adopted module now integrates with all newer Dynamic/Utopia work.
Signed18m deck at(72,-.02,-30),2.8m connected dogleg spur, supported port apron
and reachable physical control endpoint are present in actual Main. The normal
Main-spawn Player walks the entire unchanged station/spur/Habitat-detour route
and fully reverses it without body/pose/mask/gravity/clock forcing. Katana remains
standalone/not spawned or selectable in Main; Mainpilot is card4, not credited.
All14occupiedhomes/craft/poses/owners/tokens and routes remain. Result15physical
homes/14occupied/14Maincraft; graph13modules/slots/hubends and69route markers.

Fullnewberth source97.747s/240 and actualWindowsPCK91.153s/240 prove the complete
ordinary route plus independent actual Katana closed/deployed receiver fit,
exclusive leases/strict-miss/wrongtag/foreign/stale refusal, unchanged complete
4mlift/18mforward/assist hull/camera/neighbour sweeps and actual support. Added
Dynamic floor/rails remain below that exact tested lane; no historical empty
queryvolume is claimed. Full source13 andPCK5 pass same committed fixtures,
original cases/caps and clean source/cache/HEAD guards, raw0/exactonemarker/exit0.
FullTitanMain alone source164.836s/300 and actualPCK158.223s/300 both persist actual
clean_shutdown/clean/session_ended. Source includes every existing modern-home
case, definitions, full route registry/authority mutation and feedback-world;
PCK includes fullnewberth/foundation/bothfullaccess/Titan. No subset acceptance.

Cleanpairedexports/strictstartup3, exactLinux6members/modes/extractedELFidentity,
complete equalWindows/Linux maps and current45ae175 baseline reviewed delta,
original three cold fixed960x540/eightframe Main views(78.501s/90 total), package
audit9/eightpublished artifacts independently accepted. Geometry-staged Katana
preview is separate from ordinary Player proof. NativeWindows/GPU/device/audio/
human/fullcraft remain NOT_RUN/open; CI stays disabled. All36parents/10phasegates
remain open. Existing Salyut shader and unaccepted Paradoxgunner gates stay open.

Owner05:12:56 reset supplied fresh0/1 for the earlier02:22:39deadline stop.
Original92.3885483minutes, every caller/capture failure and source archive remain
historical; this delivery uses the fresh11:42:40→13:12:40UTC90minute ALL-IN card.
No production correction was needed. A pre-engine runner setup error and the initial UI-obscured captures are retained.
Existing tutorial-dismiss/help-close actions clear only those overlays for the
same cold cameras/FOV/eightframe/90s view contract; baseHUD/objective/radar remain.
Final exact archive/cumulative cost/branch/process cleanup is recorded below.

Katana card3 archive and cleanup completed **2026-11-17T12:44:00.203054+00:00**:
new window **61.337minutes** through owned cleanup; previous attempt
**92.388548minutes**, cumulative through cleanup
**153.725minutes**, all retained rather than reset away. Final
publication/confirmation cost is included in the closeout's final timestamp.
Verified archive `/srv/mudds-work/katana-berth-renewal-20261117/records.tar.gz`,
**77591670bytes**, SHA256
`cbf06a8041d4988ffdf2f52cc16b59302a3a19e0029d205d2725f467a14343ad`,
**3745members** read/hash-verified, including accepted source bundle,
all runtime/export/visual/package inputs and rejected caller attempts. All eight
published artifact hashes match; accepted source is contained in pushedMain.
Clean task worktree removed and local branch exact-CAS deleted after archive
verification; remote task branch absent, owned processes gone. Root scratch
retains only archive+closeout.json. Only retained branch exception is unaccepted
Paradox gunner c743f585d0a70beb0e6100b34a47147d16280e08 (no worktree).
No next task branch has been opened.

### Utopia physical terminal return — card7 PARKED, unmerged

Selected **2026-11-17 23:10:00 → 2026-11-18 00:40:00 UTC**,90minutes all-in;
closed early after the first required final-source timeout. Unaccepted candidate
**5011845e8fcbc6e599d5210019bc2a7f2ecc4980** is recoverable in the verified
archive below. Main runtime and latest accepted checkpoint **6e15126** are unchanged.

The actual native cause was an upper stair-edge contact blocking the original
.35m floor snap: UP-normal.633686 was below the original50degree walkable limit,
while the lower tread was.14077m beneath the unchanged full capsule. Candidate
six visible/collision nosings preserved original tread centres/tops, body owners,
support points and the repaired platform. Exact production geometry accounting
and both real test consumers were migrated explicitly before the definition
cutoff; original controller, body, masks, gravity and per-tick safety checks stayed.
No geometry or gameplay from this candidate is accepted or merged.

Actual source5011845 reached the terminal, refused absent custody without stock/
payment mutation, walked the full reverse route, reboarded, flew/fired home,
landed strictly at its own berth, shut OFFLINE and physically exited. Measured
support-shape evidence proves ascent/descent on all six nosings. Ordinary motion
stayed below.2m, with honest0/0 large-step/down-snap exceptions. The fixture's
artificial nonzero-exception summary was explicitly replaced by exact six-stair
traversal coverage; all original per-tick safety/exception validators remained.
Normal hover/brake prepared the same home endpoint after actual84degree tilt
exceeded its unchanged70degree limit; no pose forcing or admission relaxation.

**Final required MainSupply failed:** exit124,301.989seconds including owned
process cleanup, no success marker, sole diagnostic `suite exceeded timeout`.
The binding300s cap stopped the final station walk after waypoint109, at
(68.49406,.381669,37.99847). Remaining station return/spawn/normal UI Quit and clean
primary are unproven. Source/cache/HEAD/clean guards all passed. Earlier type,
home-attitude and summary failures remain archived. The remaining eight source
checks, PCK3, cold geometry3/90s, paired exports/startup3/maps/audit9/eight artifacts
and integration were **NOT_RUN**, stopped after this first required failure.
Independent FINAL_GO/PACKAGE_GO were withheld; there is no partial geometry merge.

Latest owner **23:37:41 renewal remains0/1 used**; the previous21:35:22 stair
repair1/1 is historical. Prior127.4669150167minutes are retained; actual current
and cumulative elapsed costs are in adjacent `closeout.json`. Reopening requires
a demonstrated execution-cost reduction preserving the entire route, original
checks and300s cap, or an explicit owner acceptance-cap decision. Unused allowance
alone does not justify a blind replay, route cut or clock change.

Verified archive `/srv/mudds-work/utopia-supply-return-20261117/records.tar.gz`:
**26,653,722bytes**,138members,
SHA256 `817f04e855525fa9a9c06a88331bf3da4beedfa3b6e78b7d90304a7adf036117`.
Includes all failed raw results, previous history and verified source bundle.
Owned engines/worktree/branch/scratch are removed; remote task branch absent;
owned root retains only archive and closeout. Unaccepted Paradox gunner
c743f585d remains the protected branch exception. Native/human/full-craft,
custody/network/full-game gates stay open; CI remains disabled. No next card selected.

### Utopia physical Cinder supply destination — card7 PARKED, unmerged

Latest candidate **127cc2b26a97b6496159d03f939e04331cf78778** is unaccepted.
At that stop Main runtime and playable checkpoint **ec8cfda** remained unchanged. The original
complete route stops on reverse terminal stairs after a real forward visit;
FINAL_GO/PACKAGE_GO are withheld. No subset is merged or checkpoint published.

Actual source MainSupply127 exits1 in**186.876/300s**, exact source/cache/HEAD/
clean-worktree guards pass. It reaches every original forward waypoint,
including previously blocked408 and exact terminal409; the same supported Player
uses real terminal E and receives absent-Utopia-custody refusal with original
stock/payment unchanged. On the reverse walk at
**(58.92194,-65.55945,-684.1812)** the original per-tick grounded condition fails.
Capsule/head clearance is valid and the unchanged centre ray finds actual
TerminalApproachStep2 with UP normal atY-65.7, about**0.14055m below** the feet;
`is_on_floor()` is false. Full reverse/reboard/second flight/home/station return/
normal Quit remain unproven. This does not establish missing floor or a usable
return. Existing canonical Cinder may tolerate brief stair air time, but no
support/airborne condition is waived or marked passed here.

The one renewed production correction**1/1 used** repairs a measured collider
blocker: the old square terminal platform obscured the third tread, creating
**0.3481m rise** above the unchanged0.30m step limit. Same-pose actual collider
queries identify TerminalApproachPlatform. The approach-aligned platform now
retains its exact centre/top4.65 and width2.4 with depth1.2; render/collision
geometry match. Same-pose raised path clears, actual full-capsule footprint and
all original route support points remain supported, and the real forward walk
now reaches the terminal. The staged native step result at the old slide-derived
pose remains{} honestly; it grants no ordinary journey credit.

Earlier predicate failures are preserved: actual fullcapsule Step3contact proves
an empty centre ray was a tread-edge sampling mismatch. The minimal final oracle
keeps original valid rays and uses current live-Cinder fullbody zero-motion
walkable contact only when the ray is empty. Unnecessary global zero-overlap/
recovery-norm guards were removed after measured counterexamples; the original
body/head/continuity/route/caps remain. A separate staged actual-muzzle rigidpose
has forwardworld error0 but inverse-local error0.000122698>.0001; final source
uses physically equivalent world-forward comparison at the SAME.0001 plus exact
muzzle fitting/authority/profile checks. This proves the inverse criterion can
fail; it does **not** classify the earlier232 aggregate whose request operands
were absent. No Player/HeroShip, body shape/mask/gravity, pulse tuning, cargo
custody, stock or payment authority change is accepted.

All remaining7source profiles, PCK3, fixed cold views, exports/startup3/maps/
audit9/eightartifacts and integration are **NOT_RUN**. The conditional pipeline
stopped at its first required Main failure. Existing native/human/fullcraft/
cargo/save/network gates stay open; CI remains disabled.
Original renewed all-in window**19:49:18→21:19:18UTC2026-11-17 (90minutes)**,
original acceptance cases/caps, prior58.742748minutes and historical failures
remain retained. Owner18:58:40 renewal is used once for this unfinished card;
no automatic successor/reset/retry is selected. Reopening requires actual
reverse-stair contact/settlement proof and causal reconciliation of the original
supported-walk condition without body/route/clearance/cap shortcuts, then every
original gate. The exhausted renewed production allowance is not replenished.

Verified archive `/srv/mudds-work/utopia-supply-renewal-20261117/records.tar.gz`:
**20,170,013bytes**, SHA256 `fd02797483c34e5a2f006981b5cea280b7185f9e7927467a0df3074603b51a2c`,
**322members individually read/hash-verified**, including exact verified source
bundle, prior archived source/raw, all current failed/diagnostic operands,
frozen contract and independent final-stop review. Adjacent closeout records
actual/cumulative cost, pushed docs and owned branch/worktree/process/scratch
cleanup. Only unrelated unaccepted Paradox gunner backup remains retained.
Main stays15 usable pilot craft/15 occupied homes; all36parents/10phase gates open.

Previous parked attempt (historical):



Baseline **d74eb350aa6b88f3a398773d87dac271254e2fac**, branch
`work/utopia-supply-access-1117`, worktree
`/srv/mudds-work/utopia-supply-access-20261117/worktree`.
Window **2026-11-17 10:43:37→11:58:37UTC**,75minutes ALL-IN includingmapping,
implementation, focused/ordinary source+actualPCK checks, safeexports/startup3,
captures/audit/review, merge/push/archive and exactownedcleanup. Definition frozen
10:53 before10:58:37limit. Production repair0/1; no automatic successor/renewal.
HIGH implementer owns exactaccess/dockselector/narrowGameFlowexit/actorhandoff and
nearestfixture; HIGH reviewer; root engines/release/integration/docs/cleanup.

Physicalroot Accesslocal(-29,2.9,0),yaw0, unchangedexistingdeck. Full Utopia deployed
boundsx[-33.5,-24.5]/z[-8.5,12.5], alloriginalsupport rays, sternapron13.3→existing
connector(-24.3,13.75)→actualterminal/fullreverse. Exact Utopia-owner verticalstaging
and4mdeparturelift only; oldJovian/Haulerposes/leases/captures/lifts remain unchanged.
Normal approach above exactroot stays within unowned/leasedcapture overlap; realL
reserves candidatepose, no previewowner redesign. Both pre/post physicalexit gates
allow ONLY exactcurrentlive CinderAccesssharedberth/strictUtopialease/instances/parent.
After actual disembark completes, register PHYSICAL actor in access; binding STILL
refuses cargo_source_unavailable with unchanged manifest/stock/payment. No card8
custody grant, new stock store, schema or validator. Chairs remain HOME-only.

Distinct existingfixture --main --supply300 starts realBoot/Player/fullstation/
helm; realoutboundpulse/normalCinderL/OFFLINE/fullsternwalk+seal/actualterminalE
refusalnocustody/reversewalk/reboard/secondrealflightpulse/stricthome/OFFLINE/
fullphysicalexit/fullstationreturn/normalQuit, claims2/releases2. Source and actual
WindowsPCK same300; defaultoriginalcompleteMain300 remains unchanged. No actor/
craft pose/velocity/mask/gravity/clock forcing or directpositiveclaim qualification.
Everycompleted unseatedtick requires actualcapsule/head/support/continuity. Original
wholeCinderAccess source1200 remains required. Frozen source8: newMainSupply300
first, then CinderAccess1200/streamedbinding300/nearbyactivity300/material300/
worldgeometry300 in isolated pairs, then completeoriginalMain300 and localCrew300
alone. ActualWindowsPCK3: same committed newSupply300/originalMain300/localCrew300,
each alone with source-isolation guard. Existing input-only CinderAccess uses its
canonical privateXvfb/x11/dummy-renderer invocation. Release: pairedcleanexports,
strictstartup3, equalcompletepackage maps + reviewed baseline delta, Linuxexact6
members/modes/ELFidentity, packageaudit9/eightartifacts and independentFINAL_GO/
PACKAGE_GO. Three supplygeometry views retain full authoredcluster+actualterminal,
960x540/8frames/privateXvfb/x11/GLES/Dummy,90stotal; geometry-only staging gives no
ordinaryflight credit. Native/human/fullcraft and cargo/supply remain open.

Retained attempts before any correction:829d75d parser fails six inferred fixture
types; explicit type-only6ba10a6 compiles then fails cockpit eye clearance during
actual outbound flight. Diagnostic-only5fa3d3d confirms requiredlocaleye unchanged
and only owning BowWindshield hit at~38m/s;0b57163 records exact PhysicsServer vs
scene transforms before classifying cause. No tolerance/mask/route/geometry change
or production repair has been spent. Original failed raw, inputs and source remain
under the task root; no accepted supply-port result is credited yet.

Actual0b57163 proves physics body snapshot lags scene translation exactlyvelocity/60;
8d84057 fixture-only query alignment keeps exact .1m sphere/masks/no exclusions.
Actual full flight/strict Cinder landing/inside release/deployed geometry pass,
then literal universal<.2m walking assertion fails at connector stairs. da8c832
records exact same-frame real controller step: rise.29975/advance.4/distance.499866,
unchanged body/shape/masks/gravity. Independently reviewed b938569 keeps ordinary
<.2m and admits only exact same-frame identified/live-bounded controller steps or
negative≤unchangedfloor_snap supported snaps on actual canonical Cinder floors;
full capsule/head/support/adjacency checks remain, both directions required.
These are explicit fixture contract corrections, not a passing claim for the
failed literal assertion. Entire unchanged route/source8/PCK3/release remains
required on b938569; production repair0/1 and original11:58:37 deadline unchanged.

**PARKED, unmerged — b93856964b5a8dbf9ca41dd7d0c56e4e337d84c7.** Full actual
source flight/strict Cinder landing/inside release/deployed geometry pass, but
walking stops at the third connector stair: point(35.68452,-66.1997,-684.6524),
actual capsule overlaps=[] and central support ray={}. Actual capsule contact
versus a centre-ray miss just before the tread edge remains UNRESOLVED; no full
terminal visit/return, source8/PCK3 or release acceptance. No checkpoint was made,
no production source merged and no roadmap delivery credited. Production repair
0/1 remains unspent. The remaining original window cannot fit a causally repaired
fresh full delivery; no automatic successor or renewed window is selected.

Verified archive `/srv/mudds-work/utopia-supply-access-20261117/records.tar.gz`,
**30427277bytes**,SHA256
`0dec660c651e5e8664244c30b6883187b3daa256dfce2ea38b4293a8d48e7e91`,
**169members** read/hash-verified, retains exact committed source bundle,
every failed attempt/actual operands and frozen checks. Clean task worktree removed;
local source ref deleted by exact-CAS after archive verification, remote task ref
confirmed absent; owned engine/supervisor processes gone. Root folder retains only
archive+closeout.json. Archive/cleanup took57.540minutes from10:43:37UTC;
final documentation/push cost is included in the closeout's final timestamp.
Unaccepted Paradox gunner c743f585d remains the sole retained task-branch exception.
Reopening requires actual full-capsule walkable contact/normal versus missing
support at that exact unchanged stair, a causal correction without shrinking the
body or waiving support, then the entire original route and source8/PCK3/release
inside a freshly selected bounded window. Do not replay only the passed flight.
Main remains14usablepilotcraft/14occupiedhomes; all36parents/10phasegates open.

### Utopia local physical passenger chairs — card6 DONE

Accepted source **45ae17504f4fa8ee8351886f3fbf41236393c4c2**, merged via **cdea89ae805ff89cd4840e25f72c18b712253e34**,
checkpoint **45ae175**. Two fixed real passenger chairs are fitted only in Main;
default standalone foundation/access remain unchanged. Ordinary full crew journey
passes source182.965s/300 and actualWindowsPCK176.443s/300:
each chair twice, full station/ramp/aisle traversal, actual animated suit/backpack
29332vertices/cycle, cushion gap~.01029m, head/camera clearance, blocked stand and
closure/start/drive/fire refusals, exact body/claim/frame/containment restoration,
full return and normalpauseExit. Actual primary clean_shutdown/clean/session_ended.
Utopia pilot journeys282.234source/274.422PCK and
Titan165.402source/159.146PCK pass alone/original300s.
All13 relevant focused source cases and4 actualPCK focused cases pass, for16source/
7PCK gameplay gates. Strictstartup3/Linux6member+modes+ELFequality, completeequal
1607-entry Win/Linuxmaps, 3 intended production payloads,
80 unrelated typednode_ids-only scenes and audit9 pass. No new UID/class mapping.
Cold fixed3views74.131s/90 at960×540/eightframes independently inspected;
normal fullMain firstframe retained, then existing UI actions reveal chair geometry.
Anchor eye probes are scoped geometry; actual seated body/camera proof is ordinary.
SOURCE_GO/FINAL_GO/PACKAGE_GO and8published artifact hashes independently verified.
All earlier failed compiler/assertion/handoff/diagnostic attempts remain retained.
Soleproductionrepair1/1 is the measured1e-5 logical floor-contact margin; physical
geometry, roof/XZ, capsule, aisle/rack/hatch requirements remain unchanged. No second
production repair or test cap change. Local ledger negatives grant no concurrency;
travelling/remote/cargo/supply/pressure/save/fullcraft/native/human gates remain open.
Source archive and exact owned cleanup closeout follow; no next card selected.

Closeout: all source/failure/raw/diagnostic records are retained in
`/srv/mudds-work/utopia-chairs-20261117/records.tar.gz`:64,269,818bytes,
SHA256 `182e8b9695419d89228580fbe93e4d424cda0e76bef5bbc49c0bb6fb18e930a3`,
910 members individually re-read and verified. Exact source is contained in pushed
Main; taskbranch deleted by exact tip, remotetaskbranch confirmedabsent, owned
worktree/processes removed and scratch reduced to archive+closeout.json at
10:42:44UTC before10:44:13deadline. Retained exception: unacceptedParadoxgunner
c743f585d0a70beb0e6100b34a47147d16280e08 local/remote with no worktree.
All36 parent outcomes/ten phase gates remainopen. No next card selected.

Baseline **f7bd79d7bce3f10b9f68fa88092474167491f544**, branch
`work/utopia-chairs-1117`, worktree `/srv/mudds-work/utopia-chairs-20261117/worktree`.
Visible outcome: two adopted real passenger chairs support normal Main walking,
sit/stand/reseat twice each, with duplicate/stale/third guest claims refused;
full supported exit/station return and normal pause Exit. Cargo/supply, network,
concurrency/endurance and full travelling-cabin qualification remain later work.

Window **2026-11-17 09:29:13→10:44:13UTC**,75minutes ALL-IN including mapping,
implementation, focused source/actualPCK tests, isolated captures, pairedclean
exports/startup3/audit, independentreview, merge/push/archive and ownedcleanup.
Definition freezes before09:44:13. Production corrections0/1. HIGH implementer
owns candidate and narrow necessary existing seat/owner integration plus existing
journey fixture; HIGH independent reviewer; root all engines/release/integration.
No production edits before exact dependency/geometry/ownership/proof freeze.
Preserve1.6m full aisle, hatch motion, racks, pilot anchors/tuning/source1113 and
all fourteen old craft/home state. Only future guest-chair reservations may be
consumed by exact real fixed-chair fitting with body/stand/eye clearance proof.
No nestedagents/hostedCI/audible or active-desktop checks. Original test/journey
caps remain; retain all failures/cost, no automatic renewal.

Frozen09:34UTC; clean reviewed candidate **aba209b9c5fddd4bc5473518f1cfce57efd1414c**.
Main-only flag fits two actual passenger chairs at feetanchors±2,.8,-3.6 and
stands±.7,.8,-3.6. Measured actual authored sitting-rig convention selects cushion
topfeet+.68; actual animated suit/backpack clearance/cushion support/eye sphere
must pass, with full unchanged standing capsule/masks restored after each stand.
Manual frame has no automatic volume sensor. Cabin support is only exact ownhome,
landedOFFLINE/fullopen/no motion; an occupied guest prevents access closure/start.
No HeroShip/ShipCrewSeat edits: candidate, Main flag, narrow GameFlowlocal hooks
and existing journey fixture only. Blocked stand retains exact live claim/body/
containment; actual release retires area/role/frame/_cabin_ship. No remote whitelist
or safe-save policy extension. Default standalonefoundation/access stay untouched.

Required source16: new ordinarycrew300 first,13focused (threefoundations90,
access2×180, Utopiaberth240, definitions/boarding120, registry/feedback180,
existing seat-role/gameplay authorities120, Paradoxcrewcarry180), then fullordinary
Utopia/Titan300 eachalone. ActualWindowsPCK7: newcrew/Utopiapilot/Titan300 plus
foundation90/access2×180/berth240 with exact committed adapters/sourceisolation.
Maincases require normalpauseExit/actual clean_shutdown/clean/session_ended.
Existingfour other berth-walk loops and DynamicMain are not repeated: no external
geometry or old pilot path change; actualUtopiaberth and old-state snapshots plus
Titan/Paradox cases protect the changed physical/seat seams. No pass inferred.
Pairedcleanexports/strictstartup3/Linux6members+modes+ELFequality, completeequalmaps/
revieweddelta/audit9/8artifacts and independentSOURCE_GO/FINAL_GO/PACKAGE_GO remain.
ColdprivateXvfb/x11/GLES/Dummy90total, actual960×540/eightframes: fitted-chair
interior and both passenger-eye views. First normal fullMain frame stays intact;
then dismiss tutorial/help through their existing UI actions for chair inspection,
without material/light/shader/feature reduction. Scopedgeometry only, no posed
ordinaryclaim or native/human/readability qualification. Allin10:44:13 unchanged.

Current candidate **45ae17504f4fa8ee8351886f3fbf41236393c4c2**, production repair
**1/1 used**. Initialaba testindentation,27cb dynamicbool compilation and438 exact
F32 chair-side assertion failures are retained separately. f002 ordinarywalk reaches
actualchair but its handoff refuses;09ff actualoperands show safe_cabin empty before
any claim. A separate35.363s diagnostic (not ordinaryproof) measures ownfloor ray
localY0.799999952316 below cabinmin0.800000011921 by5.9605e-8. Soleproductionrepair
adds1e-5 logical solecontact margin while retaining roof4.6/XZ and all realgeometry/
bodychecks; missing-meta diagnosticreads are guarded. All failedsource/raw/status
records remain under the task root. Freshfullsource/PCK matrix required; no PASS
or Mainintegration inferred. Independent focused checks may run inpairs with own
profiles; all ordinaryMain cases and coldcapture run alone. Same10:44:13 deadline;
no second productionrepair or automatic successor.

### Utopia ordinary Main pilot journey — card4 DONE; early pilot package card5 DONE

Accepted source **4b1b84475699fcbf57f05540f0dc6da16db6dd26**, merged via
**a30fd9979b121f04d99a75a3557a6c18c7b8cc00**, checkpoint **4b1b844**.
The same early pilot package fulfills card5 once; no duplicate release task.
Actual normal Utopia journey passes source276.756s/300 and WindowsPCK265.574s/300:
two full sorties, three claims/releases, full station return and normal pause
Exit. Actual primary records clean_shutdown/clean/session_ended; source10390 and
PCK10355 completed supported/capsule-clear walking ticks. All13 old craft/home
state sets remain exact. Titan full journeys165.037source/158.302PCK and Dynamic
source156.748 pass alone at original300s, with actual clean saved shutdowns.
All14 focused source cases pass unchanged limits. ActualPCK Utopia berth139.525,
foundation23.846, accessidentity68.810/transformed68.549 pass their original caps
with exact committed adapters/source isolation. All17 source and6 PCK gameplay
cases, strictstartup3, Linux exact6member/mode/ELF proof, cold three fixed Main
views87.334s/90 at960×540, equal complete1607entrymaps and existing audit9 pass.
Delta: zero added/removed payloads, exactly4 owned production payload changes,
80 unrelated typed node_ids-only scenes, no UID/class mapping changes.
Independent SOURCE_GO/FINAL_GO/PACKAGE_GO and8 artifact sizes/hashes are verified.
Production corrections0/1; no failed runtime retry. Before execution, the inherited
one-off package-delta helper's obsolete metadata-wrapper lookup was corrected
against the independently rehashed accepted baseline; full-map equality retained.
Normal HUD/tutorial overlays remain visible in captures; scoped geometry/camera
review only. No new pilot-chair model, cargo/crew/supply or native/human grant.
Source bundle/archive and exact owned cleanup closeout follow. Frozen scope below
is retained; no next card selected here.

Closeout: source bundle and all retained records are archived in
`/srv/mudds-work/utopia-main-20261117/records.tar.gz`:42,645,249bytes,
SHA256 `e4dd483f9ba6951a57c5dc2056552423581c80e2ecad3cbc706bb9aa360737f0`,
916 members re-read and individually verified. Accepted source is contained in
pushed Main; exact-tip local branch deleted, remote task branch confirmed absent,
worktree removed and owned processes reaped. Scratch reduced to archive plus
closeout.json at09:27:56UTC, before09:49deadline. Retained branch exception:
unaccepted Paradox gunner c743f585d0a70beb0e6100b34a47147d16280e08,
local/remote, no worktree. No next card selected; remaining Utopia role/crew/cargo
cards and all36 original parent outcomes/ten phase gates remain open.

Baseline **d20dfcd5cc953e8e5dc5d53a6ec922a3167f22fb**, branch
`work/utopia-main-1117`, worktree `/srv/mudds-work/utopia-main-20261117/worktree`.
Visible outcome: Utopia becomes the fourteenth usable Main pilot craft at its
accepted own home berth. Real station walk/open/ramp/helm claim, sealed start,
flight/strict home/neutral OFFLINE, supported physical exit/return, second sortie
and fresh reboard; existing thirteen craft and homes remain intact. Cargo/supply,
passenger chairs, travelling cabin and remote access remain later cards.

Window **2026-11-17 08:34:00→09:49:00UTC**,75minutes ALL-IN including mapping,
implementation, focused source/actual-PCK journeys, isolated views, clean exports,
startup3/audit, independent review, merge/push/archive and exact owned cleanup.
Definition freezes before08:49; **0/1** substantive corrections. Original journey/
test caps stay fixed; retain failures and cumulative cost. HIGH implementer owns
candidate/necessary fleet integrations and existing journey fixture; HIGH reviewer
owns independent source/actual-result review; root owns engines/release/integration.
No production edits until route/claim/exit/combat ownership and acceptance freeze.
No nested agents, hosted CI or audible/active-desktop tests. No automatic renewal.
Scope frozen08:40UTC: source/actualPCK Main300s, access180s/profile, berth240s,
three cold fixed Main views90s total at960×540. Two complete flight/home/OFFLINE/
physical-exit sorties, third helm claim/release, full station return/normal Quit.
Existing helm anchor/stand/display gains pilot claim; no new chair solids, fixed
anchor/eye changes or aisle reduction. Seated safe opening revalidates exact home/
claim before landed release. Unique source1113 uses unchanged650m/70/.62 pulse.
Every unseated completed Player tick checks actual support/capsule/head/continuity;
no pose/mask/gravity/clock forcing. All thirteen old craft/source/settings/home
leases/tokens/audits stay exact. Exterior/foreign/duplicate/stale/airborne misuse
refuses. Original14focused source cases, full Utopia/Titan/Dynamic Main source,
actualPCK Utopia/Titan Main plus Utopia foundation/access2/berth, complete paired
package maps/delta/audit9/eight artifacts and independent review remain required.
Fitted pilot-chair geometry and full-craft acceptance remain open.

### Utopia physical home berth — card3 DONE

Accepted source **b69e91fad8d1cd4fe486471787690be194995d45**, merged via
**3fe0f1cb3d22fceac1e06eae7d2255d60b46f19f**, checkpoint **b69e91f**.
All14 fresh source cases pass, including19789 berth checks/6427 completed walking
ticks in146.394s/240. Actual Windows PCK berth140.814s/240, foundation23.828s/90
and both access profiles60.596/60.642s/180 pass. Full ordinary Titan source174.311s
and PCK158.494s/300 run alone and end through normal Quit with actual
clean_shutdown/clean/session_ended. Cold three fixed Main views pass87.484s/90
at actual960×540; normal HUD remains visible, so this is scoped geometry review,
not human/readability qualification. Complete Windows/Linux maps match1607entries:
four new owned entries, three intended changed production payloads and79 unrelated
typed node_ids-only scene changes. Strictstartup3, Linux six-member/mode/ELF proof,
audit9, independent FINAL_GO/PACKAGE_GO and all eight artifact hashes pass.
First86f2725 registry run failed two stale fixture census expectations; three
fixture-only lines were corrected, the failure retained, and all14 cases rerun
fresh on b69e91f. Production corrections remain0/1. No acceptance or cap weakened.
Frozen contract follows. Archive and exact cleanup recorded below at closure.
Card4 Main pilot integration remains open; no next assignment selected here.

Closeout: source bundle and every raw/failed-attempt member are preserved in
`/srv/mudds-work/utopia-berth-20261117/records.tar.gz`:44,500,708bytes,
SHA256 `5563434df1bb87dad4328de9437cf3280c42266e6663e30378e9a2d8d52baca7`,
900 members independently re-read and verified. Accepted source is contained in
pushed Main; exact-tip local branch deleted, remote task branch confirmed absent,
worktree removed and owned processes reaped. Scratch reduced to archive plus
closeout.json at08:33:00UTC, before08:43:55deadline. Only retained branch exception
is unaccepted Paradox gunner c743f585d0a70beb0e6100b34a47147d16280e08,
local/remote with no worktree. No next card is selected. Card4 Main pilot
integration remains open; all36 parent outcomes/ten phase gates remain open.
The following frozen contract is retained as delivered scope.

Visible result: signed13×30m deck at identity **(144,.38,-30)**,2.5m stern apron
and guarded2.8m station approach through a new supported Titan north portal.
One normal Main Player walks the entire existing Titan station prefix, reaches
and operates the Utopia control, then reverses fully to actual spawn. Infrastructure
only:14berths/13flyables; Utopia stays outside Main until card4.

Baseline70a456530; branch `work/utopia-berth-1117`, worktree
`/srv/mudds-work/utopia-berth-20261117/worktree`. HIGH implementer owns new Utopia
module/scene/fixture/UID, narrow ShipyardWorld integration and six necessary old
fixture census/seam consumers; HIGH independent reviewer. Root owns tests/release/
docs/integration/cleanup. Sole existing-geometry adaptation: Titan default-false
`utopia_spur_open`, productiontrue, splits ConnectorSidePort into two1.6m segments
at localz16.8/21.2, opening exactworldx133.6..136.4. Preserve default north guard,
existing Paradox south opening and all13old home poses/leases/audits/craft. Budget
9+flags bodies/shapes and75+2newflag mesh ceiling (actual74). No Main/GameFlow/
ship/definition/authority change. Katana72,-30 and Salyut-80,-30 sites preserved.

Original directeast proposal intersected the rotated Habitat; a2m alternative was
rejected against adopted2.4m minimum before accepted production edits. Frozen
three disjoint floors: deckx137.5..150.5/z-45..-15; northspinex133.6..136.4/
z-17.8..36.6; linkx136.4..137.5/z-17.8..-15, topY.38. Exterior outline
(133.6,36.6),(133.6,-17.8),(137.5,-17.8),(137.5,-45),(150.5,-45),
(150.5,-15),(136.4,-15),(136.4,36.6), openstationmouth. Exact10bodies/12shapes/
110meshes/1physicallymounted sign onSafetyEdge05. Hub(135,.38,37.6), approach
(135,.38,36.1) give actual1.5m connected edge;12modules/66markers/12slots.

Route is the entire unchanged Titan fixture prefix through(135,.38,38), then
(135,.38,-16.4)→(140.6,.38,-16.4)→controloperator(140.6,.38,-19.9), fullreverse.
Every completed Player tick requires support/capsule/head clearance and continuity
<.2m with original body/masks/gravity; queryskinonly.005radius/.01height. No pose/
velocity/clock forcing. Actualnew2.4m standingclearance boxes protect the approach.
Exact adopted strictcenter0/half(5.5,6,14),utopia_supply,capture(0,8,-20)/half
(18,14,32),speed28/tilt70/lift4/landing10.5. Actualclosed/deployedfullconvex and
chasecamera casts cover lift4/forward20/staging8/alignment/descent andallreverse
legs; strictrootinsideoverhang and independent speed refusals remain. Real empty/
reserve/occupy/wrongtag/foreign/stale/reuse leases preserve every old home state.

Required fresh source14: new+four existing berth fixtures240each, threefoundations
90each, bothUtopiaaccess180each, definitions/boarding120each, registry/feedback180.
Full ordinary Titan Main300source andactualWindowsPCK300ALONE require normalQuit/
actual clean_shutdown/clean/session_ended. Exactcommitted actualPCK berth240,
Utopiafoundation90 andbothaccess180 retain all cases/source isolation. Pairedclean
exports/strictstartup3(exactoneSTARTUP_MENU_READY_OK/exit0/raw0), Linuxexact6members/
modes/ELFequality, completeequalWinLinuxmaps/delta/audit9/eightartifacts,
independentFINAL_GO/PACKAGE_GO, merge/push/archive/exactownedcleanup beforePASS.
Cold3Mainviews90total/fixed960×540/eightframes: camera(126,11,-15)look(144,2,-30),
open(153,7,-11)look(144,1.5,-22.5),FOV52;actualUtopiaeye/FOV/near/far. PrivateXvfb
960×540/x11/GLES/Dummy, explicitintendedWindow/contentdimensions before/afterfirst
processframe; no material/light/feature cutback. Separate west-camera graphics
and Salyut berth gates stay parked; native/human/fullrelease gates open, CI off.

Window **2026-11-17 07:28:55→08:43:55UTC**,75minutes ALL-IN; definition frozen
07:42:16 before07:43:55limit. Productionrepair0/1. Stopdependentchecksatfirst
failure/retainactualoperands; same-clockcompiler/caller/assertionmaintenance
retainsallcases/caps. Harddeadline/unresolvedproductfailure parkswholecard;
no automaticrenewal. Raw/frozen `/srv/mudds-work/utopia-berth-20261117/`.

### Utopia continuous physical stern access — card2 DONE

Accepted source **f17268bf12354233ebaac05092856264551669c7**, merged via
**5ca1818d91442e485ca99a4a43268df5304c88e5**, checkpoint **f17268b**.
The seven same-source focused cases pass: both complete access profiles61.672/
61.635s, Utopia/Dynamic/Salyut foundations24.547/21.562/22.900s, definitions2.431s
and boarding8.098s. Full ordinary Titan source164.434s and PCK157.355s pass normal
Quit with actual clean_shutdown/clean/session_ended. ActualPCK Utopia foundation
23.872s and access60.547/60.559s pass at original caps with exact committed
fixtures/source isolation. Both complete walking cycles/101fraction geometry and
every completed Player tick are proved without pose/mask/clock forcing.
Cold3fixedviews9.304s/90, strictstartup3, equal1603-entry complete Windows/Linux
maps, Utopia-only production delta plus80 typed node_ids-only scene changes,
existing package audit9 and independent FINAL_GO/PACKAGE_GO pass. Eight artifacts
are published with verified hashes. Production repair0/1; no failed runtime retry.
The Main test's ten-completed-physics-tick FIRE observer retains every original
weapon/receipt/cadence/full-journey requirement. Frozen contract below is retained;
archive and exact owned cleanup closeout follow. No next card is selected here.

Result: one real Player reaches Utopia's stern control, opens, walks the supported
ramp/bridge/aisle to the fixed helm stand and the entire reverse route/seals,
twice at identity and elevated35degree yaw. Adopted Utopia card2 only; Main stays
13craft/13berths. No pilot-seat, passenger, cargo, supply or travelling-frame grant.
Baseline478019a1e; branch `work/utopia-access-1117`, worktree
`/srv/mudds-work/utopia-access-20261117/worktree`. HIGH implementer owns only
Utopia script and one new journey fixture/UID; HIGH independent review. Root owns
release/docs/integration and the already-reviewed Main cannon fixture ten-completed-
physics-tick maintenance, retaining every original shot/damage/replay/cadence gate.
No shared HeroShip/GameFlow/Main/othercraft/definition changes.

Frozen closed9×17×4.8m and deployedsternonlytoz12.5. CargoDeckrear8 replaces8.5
so rampz8..12.5/top.8→0 meets actual floor/bridge without overlap. Hatch2halves
width1.2 first aft+.3 over0..08 then outward±1.2 over.08..16. Three rigid1.5m
leaves,width2.4,top.8*(12.5-z)/4.5,underside.72*(12.5-z)/4.5; stowtheta
-PI/2-atan(.8/4.5),hingeY.8/Z7.65,7.8,7.95. Outer.16..44,middle.44..72,
inner.72..1; each localfraction lift.04/slide.08/lower.04/rotate.08/settle.04.
Raise.15, slide uprightY.95 to targetZ, lowerYtarget+.15, rotate with exact
endZ-max(rotatedvertexZ) clamp, settle-.15. Exact reverse; hatchminimum1.2s.
All actual mesh vertices/convex/rootposes/normals/SAT101fractions and real motion
ticks must retain bounds/no positive overlap and the1.6m aisle/eight future rack/
two chair reservations. Preserve16fields,3.45startup,650m/70/.62 pulse and exact
muzzle/pilot/eye/stand/identity receiver.

Physical control bracketx[-3.55,-3.25],y[2.2,2.4],z[8,8.3] meets port housingtop;
interaction(-3.4,2.4,8.3),operator(-3.4,0,10.1), normal2.5m reach. InitialPlayer
(0,0,14.5), closedcrossingrefusal/walkback. Route operator→(-3.4,0,13.3)→
(0,0,13.3)→(0,.8,8)→(0,.8,7.5)→(0,.8,0)→fixedstand(.8,.8,-5.8), full
reverse/seal twice perprofile. Secondfixtureyaw35/origin(23,7,-19), oneactual
actor/setup. Everycompletedtick support/capsule/head/continuity<.2m, unchanged
body/masks/gravity; queryskinonly.005radius/.01height. No pose/velocity/clockforcing.
Controller-only public injectedcommands prove moving/open start/throttle/turn/FIRE
neutralization (unchanged shots/heat/timer), positive closed ONLINE pulse, real
closed startup/flight/brake/neutral idle and airborneOFFLINE opening refusal.

Required source: Utopia/Dynamic/Salyut foundations90each, both full access180each,
definitions/boarding120each; complete Titan Main300ALONE/normalQuit/actual clean
terminal primary. ActualWindowsPCK exactcommittedUtopiafoundation90/access180x2
andfullTitan300ALONE with source isolation. Paired clean exports/strictstartup3
(exit0/exactoneSTARTUP_MENU_READY_OK/raw0), exact Linux6members/modes/ELFequality,
complete equal Win/Linux maps/reviewed delta/audit9/eightartifacts and independent
FINAL_GO/PACKAGE_GO before merge/push/verifiedarchive/exactcleanup.
Standalone cold3views90total,960×540/eightframes,matching visible/physical32×40m
probe deck: closedcamera(14,9,21)look(0,2,1), opencamera(9,7,19)look(0,1.5,7.5),
FOV52; exactactualcockpiteye/FOV/near/far. PrivateXvfb/x11/GLES/Dummy only. Known
Main software first-frame gate and native/human/full-craft gates remain open;
this standalone card does not waive or retry them. CI stays disabled.

All-in window **2026-11-17 06:51:12→08:06:12UTC**,75minutes including definition,
checks/build/review/integration/archivecleanup; definitiondeadline07:06:12.
Productionrepair0/1 under owner17Nov05:12:56 reset. Retain firstunexpectedfailure
and stop dependentchecks; same-clock compiler/caller/assertion maintenance keeps
all cases/caps. Unresolved production failure or harddeadline parks the wholecard.
No automaticreset/successor. Complete frozen/raw/source bundle and scoped passes
are retained in `/srv/mudds-work/utopia-access-20261117/records.tar.gz`:
**22,972,785 bytes**, SHA256
`a09c8f339fd3b01e3df6f258dadf0c9eb787a9a1e37a1accf6c57332bcf194f5`,
**390 members individually verified**. Eight published artifact hashes remain
verified; accepted source tip is contained in pushed Main. Exact completed task
branch, worktree, owned processes and scratch removed; remote task branch absent.
Only separate unaccepted Paradox gunner backup `work/paradox-gunner-1116` remains
locally/remotely at c743f585d0a70beb0e6100b34a47147d16280e08. Adjacent
`closeout.json` records final all-in closure and pushed Main; parked Salyut berth
and cold Main graphics gates remain unchanged/open.

### Main cold first-frame blocker — direct consumers mapped, no renderer acceptance

Bounded03:18 causal result on acceptedmain567233084/runtime7801f6b: one original
Operations90s instrumentedcoldGLcapture exits124/marker0/images0 in91.953s with
ownedreap. Source/HEAD/clean unchanged; actual960×540/FOV52/fullworld/eightframe
recipe/privateXvfb/x11/GLES/Dummy preserved. This is not renderer completion.
New bridge captures actualnative texture handles/active samplers/worldtransform/
materialUBO3 bytes and geometrycounts, not another shader-family survey.
OneacceptedEGLcontext/oneGLthread/203freshprograms;6196drawbegins/6195ends.
Programs535/538/544 uniquely match AftUpperFloor, OperationsFloor andCombTrunk,
each with active texture IDs/world/count and16decoded canonical scalars.
Finalunfinished583 matches OperationsRoom/ServiceWall/CabinetStatus uniquely by
transform/324vertices/14materialscalars; independentreview confirms that surface,
but rawparser retains candidate qualification because its textures are renderer
defaults. Instanced draws remain candidates. No claim that one material alone
caused90s failure; timingsinstrumented, not nativeperformance. No productionfix
selected, allowance0/1unused; old costs/source/failures remain attached. Next
productionchoice needs mathematically equivalent optimization at these actual
producers and full unchanged cold-view proof, not another blind/warmcapture.
Selected window02:59→03:19UTC20min included archive/cleanup. Cleanup took
20.026311minutes, narrowly overrunning it; finaldocs/push/verification also remain
charged in closeout. The timebox did not pass; only actual causal findings are
retained, with no production/renderer completion credit. Verified archive
`/srv/mudds-work/main-render-owner-20261118/records.tar.gz`:
9075106bytes/656members, SHA256`6fe0702a04f66c6759dbc26d3c57c0ef8431970f18f3cce790ba075b593c0d1b`.
Allmembersverified; sourceacceptedalreadyreachableinpushedmain. Detachedowned
worktree/process/profile/helpers cleaned; rootonlyarchive+closeout. No localbranch
created; protectedParadoxc743 remains. Main/checkpoint780 unchanged; CI off,
all native/listening/human/fullgame gates open. No Arrow/Vulkan cause inferred.

### Earlier Main cold first-frame definition — stopped, historical


**2026-11-17 causal trace update:** accepted Main ee1b48e68, unchanged
Operations camera(43,3,18)→(43,1,24.8), FOV52, actual physical/content960×540,
full world and original90s cap reproduces exit124/no image. Read-only EGL/GL
interception captured attached sources and timed calls; a live gdb sample again
shows LLVM SelectionDAG compilation. The trace contains192programs/384sources:
completed draw calls40.641857s, shader compile2.100041s, link7.529282s.
This is cumulative first-draw compilation across material variants, not evidence
of a single permanently hung shader. Timings are diagnostic/instrumented, not
native performance acceptance.

The dominant identical material-body family accounts for23.728147s completed
draws across22programs: world-triplanar albedo/metal/roughness/normal/clearcoat/AO,
owned by StationSurfaceKit.apply_panel_triplanar/apply_panel_orm and station
material factories. Final unmatched program586 instead uses plain UV emission
and clearcoat. Several production factories generate the same body; the exact
draw node/material instance remains **unproven**. A packed ORMMaterial3D swap
would discard existing scalar metalness/roughness/specular, so it is rejected as
an equivalent optimization. The earlier failed custom-panel binding is not
repeated. No justified bounded production correction was established; no source,
checkpoint, renderer completion or native qualification credit. Owner16:53:33
renewal remains0/1 used; all earlier failures/costs remain attached.

Finite investigation selected16:50:33UTC, evidence and cleanup completed before
its17:05:33 definition deadline. Diagnostic source/raw/GLSL/material census and
live stacks are preserved in
`/srv/mudds-work/main-gl-owner-20261117/records.tar.gz`:
**6,664,077bytes**, SHA256
`b256dde3ec6f527343aff2298bd8283d56e127602820e74f22dffd737615d06b`,
**412members reread/verified**. No production source changed; clean owned worktree,
exact local branch and all owned processes/scratch removed; remote task branch
absent. Only the separate unaccepted Paradox gunner branch remains retained.
Adjacent closeout records final all-in time and pushed documentation commit.
Next repair needs an equivalent optimization addressing the measured families
and their actual consumer/update contract, plus unchanged full cold-view proof;
no blind render retry, warmed-cache result or reduced visual gate is authorized.

Earlier bounded definition (historical):

Accepted Main243a6e518 (13craft/13berths) reproduces the west-camera first-draw
software-renderer delay without the parked Salyut candidate. Direct-Main capture
reaches process_frame; native samples show LLVMInstSimplify then SelectionDAG /
MCJIT finalization through stock Mesa25 libgallium before physics_frame/HUD start.
This establishes active renderer compilation work, not the exact shader/material
owner. The earlier station-shader archive does not establish that owner either.

A separate harness defect is measured: production RuntimeSettings synchronously
fits its requested1280window and schedules another fit on process_frame, undoing
before-Main capture sizing. A private960×540 display plus after-Main content setup
holds actual Window/content960×540 before and after process_frame. That corrected
cold probe still exits124 at90.288s; viewport repair does not resolve the required
90s gate. No material, geometry, light, frame count, driver or deadline was relaxed.
No production code, checkpoint or parked task was retried/integrated here.

Finite definition ran2026-11-17 **06:33:02→06:46:14UTC**, ending before06:48:02
limit. A production repair assignment was not started: exact active GL program /
attached vertex+fragment shader and actual material/texture/feature owner remain
missing. Another candidate edit or render retry requires that measured causal
link; do not repeat viewport or archived shader attempts. All prior station shader
68.187minutes and Salyut berth72.591minutes/failures remain retained. This record
adds no feature-completion credit; the underlying graphics/capture gate stays open.

Verified archive `/srv/mudds-work/main-cold-render-20261117/records.tar.gz`:
**29,291,296 bytes**, SHA256
`2b0dec397611ad64861689719556071450d37c1f7747a2cbd7758e87fe6695e4`,
**2,253 members individually verified**, including all native stacks, failed
causal probes, isolated profiles and reviewed historical comparisons. Diagnostic
branch/worktree/process/scratch cleaned; remote branch absent. Adjacent
`closeout.json` records actual all-in closure/pushed docs. Separate unaccepted
Paradox gunner local/remote backup remains. Main and latest accepted checkpoint
**1637b51 remain unchanged**; native/human/full-release gates stay open, CI off.

### Salyut physical home berth — card3 PARKED (cold render gate)

**Unmerged candidate723561c54b0e6e1fc855f4649eeb1f5c4266bc56 is PARKED.**
All14 focused source cases pass under their actual4ef17e6 IDs with reviewed
byte-equivalence; full current source Titan165.266s and PCK Titan158.201s pass
normal Quit/actual clean_shutdown/clean/session_ended. ActualPCK berth91.177s,
foundation21.865s and access50.426/50.485s, pairedexports and strictstartup3 pass.
These are retained results, not delivery: all three cold Main captures exceeded
original90s before producing an image (90.254/90.288/90.255s). Milestones isolate
FIRST_FRAMES before HUD start. Moving complete960×540 setup before Main load did
not resolve it. The first-frame stall's cause is unresolved; do not retry without
new measured causal evidence. Cold views, payload delta, final audit9, publication
and integration are not passed. Independent FINAL_GO/PACKAGE_GO were withheld.
**Main stays13usablecraft/13occupiedberths; latest accepted checkpoint1637b51.**
Candidate source, four exported candidate artifacts, every failed attempt and
actual scoped passes are preserved in the verified archive recorded below.
Salyut card4 remains gated on an accepted berth. No new task or retry is selected.
Archive `/srv/mudds-work/salyut-berth-20261117/records.tar.gz` is
**388,461,934 bytes**, SHA256
`2111f741a64ad371e2aa77562ce8b1ef62580ab466e2c01d22cb710c58740643`;
**2,675 members individually verified**, including exact source/history bundle,
four candidate exports and every failed attempt/current scoped result. Unique
unmerged changes are accounted for in that verified archive. Candidate branch
and worktree, owned processes and scratch are removed; remote task branch absent.
No candidate artifact was published or code merged. Only separate unfinished
Paradox gunner backup `work/paradox-gunner-1116` remains locally/remotely at
c743f585d0a70beb0e6100b34a47147d16280e08. Adjacent `closeout.json` records final
all-in cost and pushed documentation; all prior costs/caps/failures remain.

Frozen intended result (not delivered): a signed, collision-backed12×26m home deck at identity
**(-80,-.02,-30)**, connected to the real PortBerthNode by a supported2.8m spur.
The same normal Main Player walks from spawn to the stern control/apron and the
entire reverse route. This adds infrastructure only: **14berths/13flyables**;
Salyut stays outside Main until card4. Existing13home leases/craft/geometry and
the reserved parked Katana positive-x site remain unchanged.

Baselineb2cb888ff; branch `work/salyut-berth-1117`, worktree
`/srv/mudds-work/salyut-berth-20261117/worktree`. One HIGH implementer owns only
new Salyut module/script/scene/UID and focused berth fixture, narrow ShipyardWorld
berth/route/census wiring and necessary census-only existing assertions. One HIGH
independent reviewer; root owns tests/release/docs/integration/cleanup. No Main,
GameFlow, ship geometry/controller or shared berth authority changes.

Frozen four disjoint floor rectangles: deckx[-86,-74]/z[-43,-17]; entry
x[-45.4,-42.6]/z[-13.4,7]; westx[-74,-45.4]/z[-13.4,-10.6]; northjoin
x[-76.8,-74]/z[-17,-10.6]. Matching visible/collision floor tops-.02, physical
exterior rails with open station mouth and a physically mounted sign;13bodies,
15matching collision shapes,114meshes,1label/no process loops.
Exact route after normal spawn: (8,11)→(8,13.5)→(-35.5,13.5)→(-35.5,8.5)→
(-44,8.5)→(-44,7)→(-44,-12)→(-75.4,-12)→(-75.4,-18.4)→(-80,-18.4)→
(-82.3,-18.4)→control(-82.3,-21.4), then full reverse; new floorY-.02.
Each completed real Player tick must retain support/capsule/head clearance,
continuity<.2m and original body/masks/gravity. Query skin only.005radius/.01height;
no Player pose/velocity/clock forcing or jump/rescue. Approach marker(-44,-.02,5.5)
meets hub(-44,-.02,7) with actual1.5m edge; registry12modules/66markers/12slots.

Exact adopted strictcenter0/half(5,5,11), salyut_transport tag, capturecenter
(0,7,-16)/half(17,12,26), speed26/tilt65/lift4/landing12.5. One independent actual
Salyut at exact dock proves full closed/deployed strictfit and root-inside-overhang
refusal; every hull convex and actual chase camera casts complete4m lift/16m
forward/7m staging/arrival/descent and all reverse legs against real neighbours.
Actual empty/reserve/occupy/wrong-tag/foreign/stale/release/reuse leases preserve
all13old complete tokens/occupants/audits and craft poses.

Required: complete new berth240s and unchanged Dynamic berth240s; Salyut/Dynamic/
Utopia foundations90each; both full Salyut access profiles180each; definitions and
boarding120each. Complete affected Titan/Predator/Paradox berth240each, route
registry180 and feedback-world180 regressions preserve all original cases. Full
ordinary Titan source300ALONE and actualWindowsPCK300ALONE
must end normal Quit/actual clean_shutdown/clean/session_ended. ActualWindowsPCK
new berth240, Salyut foundation90 and both full access180 use exact committed
fixtures with source isolation. Paired clean exports/strictstartup3(exit0,one
STARTUP_MENU_READY_OK,raw0), exact Linux six-member archive/modes/ELFequality,
complete equal Windows/Linux maps and reviewed delta; existing audit9/eight
artifacts, independent FINAL_GO/PACKAGE_GO, merge/push/verified archive/exact cleanup.
Cold three fixed960×540/eight-frame Main views90s total under privateXvfb/x11/Dummy:
closedoverview camera(-98,10,-17)look(-80,2,-30); openstern camera(-87,6,-15)
look(-80,1.6,-25); actual Salyut cockpit eye. Main13flyables/14berths with temporary
standalone capture/probe hull only; no production Salyut spawn/seat claim.

All-in window **2026-11-17 05:19:38→06:34:38UTC**,75minutes including definition,
release/review/integration/cleanup; definition deadline05:34:38. Production repair
**0/1** under owner reset17Nov05:12:56. Stop dependent checks at first unexpected
failure; retain raw operands/cost. Same-clock compiler/assertion maintenance keeps
all cases/caps; unresolved product failure or hard deadline parks whole card.
No automatic renewal. Native Windows/GPU/human/full-craft gates stay NOT_RUN/open;
hosted CI disabled. Frozen/raw records `/srv/mudds-work/salyut-berth-20261117/`.
First candidate8e1b1d0 stopped35.060s into the new berth fixture, before walking:
the2m-wide turn box atz=-18 touched SafetyEdge02's exactz=-17 endpoint. Original
raw/import/status/source remain in `attempt-8e1-route-tangency`. Independent review
confirmed routine fixture route placement; d1c1cd0 moves only three intermediate
turn targets toz=-18.4, adding clearance/distance on the same deck. Fixed control,
full reverse,2m box, all assertions/caps and production bytes remain unchanged.
Production correction0/1 and hard06:34:38deadline remain binding. All affected
checks rerun fresh on the new clean commit; no mixed-commit results retained.
The d1c1cd0 run passed twelve full cases, then registry37.719s failed because its
manual `_module_nodes` caller still omitted Salyut, supplying11modules to12hub
endpoints. Complete raw/source/reports remain in `attempt-d1c-registry-caller`.
Independent review confirms fixture-only maintenance: 4ef17e6 adds the new node
without changing any old entry, assertion, red/deepcopy case, cap or production
byte. All fourteen cases and later Main/package gates rerun fresh on4ef17e6;
production0/1 and original06:34:38deadline remain binding.
The4ef17e6 fourteen focused cases all passed. Full Titan Main then stopped135.620s
at the first-shot cannon assertions: ten render-coupled waits covered60physics
ticks. An exact fixture plus one operand print diagnostic passed165.282s when the
same waits covered12ticks, recording one70damage shot85→15. Both raw runs remain
preserved; the diagnostic is not substituted for acceptance. Candidate723561c
changes only Main's initial FIRE observer to ten completed actual ship physics
ticks, with exact10assertion and concise operands. All original one-shot/damage/
replay/38–39tick cadence predicates, other waits and full300s journey remain.
Independent SOURCE_GO/RETENTION_GO verifies the entire repository byte-identical
except that Main fixture, including all14 focused fixtures/dependencies. Their
actual4ef17e6 reports remain labelled4ef with explicit byte-equivalence proof;
full affected Main source/PCK and every export/view/delta/audit gate run fresh
on723561c. Production repair0/1 and the same absolute deadline remain unchanged.

### Salyut continuous physical stern access — card2 DONE

Accepted source **1637b51cb974069f5f7546663bdc96f3a915c3b9**, merged via
**55c1018ac242b621a6636db6befba412a3bceebc**, checkpoint **1637b51**.
All seven focused source cases and both full ordinary Titan regressions pass;
source Titan164.744s and packaged Titan157.361s each end through normal Quit with
actual clean_shutdown/clean/session_ended. Actual Windows PCK Salyut foundation
and both full access profiles pass; strict startup3, equal1603-entry Windows/Linux
maps, reviewed Salyut-only production delta plus80 node_ids-only scene metadata,
cold3views9.668s/90, independent FINAL_GO/PACKAGE_GO and package audit9 pass.
Eight artifacts are published with verified hashes. One retained fixture parser
error was repaired by an explicit bool type; production corrections **0/1**.
Frozen assignment and original checks below are retained. Archive/cleanup closeout
is recorded at the end of this card; no successor is selected here.

Result: the real Player starts on a supported outside apron, operates the reachable
stern hatch, walks the ramp/vestibule/aisle to the fixed helm stand and walks the
entire reverse route to seal, twice, at identity and elevated35degree yaw. Adopted
Salyut card2; accepted foundation04a0de1. No Main integration, pilot-seat claim,
passenger/travelling-frame/cargo/specialist fitting. Main remains13craft/13berths.

Baseline4bf5bf91a; WT `/srv/mudds-work/salyut-access-20261117/worktree`, branch
work/salyut-access-1117. One HIGH implementer owns only Salyut script and one new
journey fixture/UID; HIGH independent physics/source/release review. Root owns
release/docs/integration/cleanup. Shared HeroShip/GameFlow, other craft and existing
foundation assertions stay unchanged. Preserve all16fields, real2.9s startup,
pilot/eye/stand/receiver and trulyUNARMED/direct/status/no-emitter/no-heat behavior.

Definition frozen before production edits after actual source/shear review and
offline101fraction full-convex-SAT precheck (proposal only, not engine evidence).
Closedx±4,z±7,y0..4.5; deployed stern only toz10, same width/height. Cabin floor.9,
clearx±2/z±5.6/ceiling≥3.4; opening≥2×2.4, continuous aisle≥1.4. The real vestibule
x±1.1/z6.4..7/y.82..9 meets actual KeelFloorrear6.4 without overlap/hidden floor.
Two exact1.1wide sheared closure halves first translate-.2Z over0..15%, then
±1.1X over15..30%; openx[-2.2,-1.1]/[1.1,2.2] stays outside aisle. Door original
Y/shear remains; sheath/header/roof do not move.

Ramp: two rigid1.5m leaves,totalwidth2.2,z7..10,top.9→0/underside.82→.41→0.
Vertical stow theta=-PI/2-atan(.3): innerhingez7-.08abs(sin theta), outerhingez
6.82-.04abs(sin theta),bothY.9/tips2.46605. Outer sidesteps+2.2X0..15%, shifts
aft/lowershingetoz8.5/Y.6 at15..30%, recenters30..40%, rotates40..60% raised.15Y
with hingeZ=min(8.5,10-max(rotatedvertexZ)), lowers60..65%. Inner holdsuntil65%,
raises.15/advancestoz7 over65..75%, rotates75..95% raised with hingeZ=min(7,
8.5-max(rotatedvertexZ)), lowers95..100%. Exact reverse on seal. Strict actual
ARRAY_VERTEX/convex/poses/outwardnormals/separation at101fractions and every actual
motion tick; no tolerance/bounds expansion.

Control(-2,1.6,6.72),portoperator(-2.3,0,8.6). Actual sheared bracket
x[-2.15,-1.85],z[6.4,6.65],y[1.5,1.7] meets jamb rear; operator is inside original
2.5m reach and clear of starboard ramp sidestep. InitialPlayer(0,0,12), closed
crossing/refusal and normal walkback. Positive route: operator→(-2.3,0,10.8)→
(0,0,10.8)→(0,.9,7)→(0,.9,5.6)→(0,.9,0)→fixedstand(-.75,.9,-3.3), then
all points reversed/controlseal/returninitialapron, twice. Transformed fixture
origin(23,7,-19),yaw35; same actual actor/body/inputs after one initial setup.

| Case | Initial state/action | Expected | Actual |
| --- | --- | --- | --- |
| Physical identity/transformed | Sealed crossing refusal/walkback; real Interact open; entire route+reverse/seal twice at each pose | Every completed Player tick supported/actual capsule+head clear/continuity<.2m; normal masks/gravity unchanged; queryskin.005radius/.01height only | PASS source51.265s/PCK50.330s; transformed51.384s/PCK50.237s, two cycles each |
| Motion/safety | Actual101fractions+real tween geometry; non-vacuous injected-controller moving/open throttle/start, active/unsupported refusal | Exact matching solids/meshes/bounds/no overlap; supported/OFFLINE-only opening and no open/moving propulsion | PASS strict101fractions/every actual motion tick; actual supported/active/airborne refusals |
| Existing controller/fleet | Complete Salyut/Dynamic/Utopia foundations90each, definitions120, boarding120 | Original17profiles/16fields/real controller/geometry preserved; Salyut trulyUNARMED/noBoardingArea/frame/seat grants | PASS all seven focused suites, unchanged original assertions |
| Main regression | Complete unchanged Titan source300 and actualWindowsPCK300 ALONE/normal HUD Quit | Same full journey, actual primary clean_shutdown/clean/session_ended | PASS source164.744s/PCK157.361s, both actual clean terminal states |
| Actual package | Same Salyutfoundation90/bothfullaccess180 from actualWindowsPCK, pairedexports/startup3/maps/delta/audit9/eightartifacts | Exact committed fixture/source isolation/originalcaps; strict menu-ready exit0/marker1/raw0, inspected current checkpoint | PASS source-isolated actual fixtures, startup3/maps/delta/views/audit9/eight artifacts |

Controller-only negative probes use public set_remote_piloted with injected real
commands: no Player seating, camera/input takeover or actual networking claim.
After physical cycles, actual closed2.9s startup/flight/brake/idle establish active
and airborneOFFLINE opening refusals; no hull/player pose or clock forcing. The
positive product proof remains ordinary on-foot access, not pilot flight.

Fixed views: closedstern(12,8,17)look(0,2,1), openstern(7,6,15)look(0,1.6,5), both
FOV52; actual cockpit-eye transform/FOV/near/far. Cold3views90s total, actual960×540,
eightframes/privateXvfb/x11/GLES/Dummy on standalone ship and supported probe deck.
Every Godot Dummy/headless or isolated; independent abort/released inputs. Native/
GPU/human/fullcraft gates NOT_RUN/open; CI disabled. Same complete profiles/caps
in source and PCK; no evidence-only/versioned-validator work.

Window2026-11-17 **04:40:44→05:55:44UTC**,75minutes ALL-IN from first source read;
definitiondeadline04:55:44. Productioncorrection0/1. Retain firstunexpectedfailure
and stop dependentchecks; same-clock compiler/caller/assertion repairs retain full
original cases/thresholds/caps. Exhaustion/unresolvedproductionfailure/deadline
parks whole card. Actual build/review/merge/push/archive/exact branch/worktree/
process/scratch cleanup are required before PASS. No automatic successor/reset.
Raw/frozen contract, failed parser attempt, complete current reports and verified
source bundle are retained in `/srv/mudds-work/salyut-access-20261117/records.tar.gz`:
**31,333,985 bytes**, SHA256
`b88a62840da1492c302d9d6153dbd356d8054a59643ad23e0538caa82e783b9b`,
**441 members individually verified**. Accepted source is contained in pushed Main.
Completed task branch, worktree, owned processes and scratch are removed; the
remote task branch was absent. Eight published artifact hashes remain verified.
Separate unaccepted Paradox gunner backup `work/paradox-gunner-1116` is retained
locally/remotely at c743f585d0a70beb0e6100b34a47147d16280e08; no other task worktree
remains. Final all-in completion and pushed Main are recorded in adjacent
`closeout.json`; native/human/full-craft gates remain open.

<a id="dynamic-main-delivered"></a>

### Dynamic ordinary Main pilot loop — card4 DONE; early card5 pilot package delivered

Accepted source **aae5aa880e1f435d5297ac5e41afccf0e0724138**, merged via
**2664d52aa4e034762878e9ff13ee325452ff7d1e**, checkpoint **aae5aa8**; eight artifacts published with verified hashes.
Main now has **13 usable craft and 13 occupied physical home berths**. From normal
Boot/Begin Shift, the same Player walks the full station/spur/port ramp to Dynamic,
claims/seals, completes real 2.1 s startup and 3.5 m lift, flies, uses normal own-home
capture/strict landing, idles OFFLINE, opens the supported ramp while still seated,
revalidates current ownership and physically releases/walks outside/seals. Both
sorties and a fresh third boarding pass, including the real >7 m corridor walk.

Complete Dynamic Main source **154.068 s** and actual Windows-PCK **147.203 s**
pass at the same source, with three physical claims, two releases, four actual
centre-muzzle pilot pulse events and normal HUD Quit. Actual approved Bulwark
pilot profile is bound only to unique source1112 (50damage/360m/.30s); no generic
Torrent/crew-lance fallback or guest/cabin grant. All twelve older craft/home
poses, source IDs, leases/owners/tokens and settings remain preserved. Geometry,
all16fields and exact pilot/eye/stand/home contracts are unchanged.

All11focused source cases pass; complete legacy Titan164.846s, Predator171.175s
and Paradox197.403s source Main journeys run ALONE and pass normal Quit. Actual
PCK occupiedberth106.700s, foundation20.835s, both full access58.335/58.235s and
full Titan157.606s pass with source isolation. All six actual Main primaries end
clean_shutdown/clean/session_ended. Pairedexports/strictstartup3, cold3fixed
actual-Main views72.703s at960×540, equal1603-entrymaps, exactlyMain.scn/
GameFlow.gdc/Dynamic.gdc intended changes plus79strictnode_ids-only scenes,
audit9/eightartifacts pass independent review. No runtime/source repair or retry;
production correction0/1. This current playable pilot package also fulfils the
early card5 checkpoint outcome; no duplicate package-only task remains.

Full target-damage/comparative-handling, component service/recovery/save/network,
whole-craft and full-game gates remain open. Normal HUD overlays limit capture
readability inspection; native/GPU/human/readability qualification remains
NOT_RUN/open, CI disabled. Original frozen assignment follows as historical scope.
Verified archive: `/srv/mudds-work/dynamic-main-20261117/records.tar.gz`,
37,296,856 bytes, SHA256
`26eb958543ce2680a1b940158b78383a905c3a286f6062ac47fdbb32ee947f49`.
All 788 members verified, including the source bundle, complete actual source/
packaged/legacy journeys, primary payloads, captures, export/audit/review records
and eight published-artifact hashes. Owned cleanup completed 2026-11-17T04:39:32.462902+00:00:
exact task branch retired after pushed Main containment; worktree/process/
scratch removed. Only archive and closeout remain in its scratch directory.
The separate unfinished Paradox gunner backup remains retained. Final all-in
elapsed cost and final pushed head are in adjacent `closeout.json`.
No next task is selected by this closure.


Result: Dynamic becomes the thirteenth usable Main craft at its already accepted
home berth. Actual Boot/Begin Shift → normal Player spawn → full supported
station/port-ramp/helm walk → Interact claim/seal → real2.1second start/launch/
flight → own strict home landing/neutral OFFLINE → normal inside release and
physical walkout/seal, twice, then fresh physical reboard and normal HUD Quit.
Card2f3cb99a/card3b328418 accepted. Keep all12 oldcraft poses/source IDs/leases/
settings and existing routes; no extra Player, guest, crew or moving-cabin grant.

Baselinee7637618b; WT `/srv/mudds-work/dynamic-main-20261117/worktree`, branch
work/dynamic-main-1117. One HIGH implementer owns GameFlow, Dynamic script,
Main scene and existing Dynamic journey fixture(--main; default access retained).
HIGH independent review. Root owns old exact13fleet-count consumers, existing
Dynamic berth-fixture migration, source/PCK/export/capture/release/integration/
cleanup. No shared HeroShip changes, resource retuning, new framework or
registered-six role-policy expansion.

Definition frozen before code: scene instance DynamicGunship/home dynamic_home_berth;
source ID1112 is unused. Proper unique pilot binding uses only unchanged Bulwark
pilot pulse (50damage/360m/.30s, original policy/cyan/audio), not generic Torrent
or crew-lance paths. Full actual target-damage/comparative-handling qualification
stays card6. Dynamic-only physical approach uses exact stand(-.9,.55,.4), real
normal capsule/head support and unchanged access geometry/16fields/pilot/eye.
The outside control is4.33m from the inside stand, beyond existing2.5m reach:
safe supported home/OFFLINE release opens ramp fully WHILE the current pilot
remains seated, then revalidates actor/area/current generation/strict occupied
home lease/token/phase/stand before normal disembark. Existing Predator/Paradox
sealed inside exit stays unchanged. No direct cabin or unsupported exit grant.

Initial full station route: (8,11),(8,13.5),(35,13.5),(35,15.5),(43,15.5),
(43,7),(43,-12),(55,-12),(55,-44),(99.6,-44),(99.6,-30),(101,-30),
(102.1,-32.4), on accepted support; then candidate-local operator(-5.9,0,-2.4),
(-5.9,0,0), fixedstand(-.9,.55,.4). Flight uses ordinary controls toward local
(0,8,-20), actual airborne/OFFLINE exit refusal, normal wake/brake and L landing.
After each exit, walk ramp→(-8.4,0,0)→(-8.4,0,-2.4)→operator before sealing;
this real accepted-spur walk clears the unchanged>7m reboard guard. No block
mutation, actor pose/velocity/clock forcing, direct positive boarding/landing
calls or travel-to-staging bypass may supply the journey.

| Case | Actual initial state/action | Expected | Actual |
| --- | --- | --- | --- |
| Main Dynamic | Ordinary Boot/Begin Shift; full route/two real sorties/home/OFFLINE/physical exits/seal/fresh third reboard/normal HUD Quit | Same Player, correct HUD/console/unique source+profile, exact home leases and safe current claims; actual clean terminal primary | PASS154.068source/147.203actualPCK; two sorties/thirdclaim/cleanprimary |
| Negative ownership/access | Outside/throughwall/duplicate/foreign/stale claims, open/moving launch, airborne OFFLINE exit | Atomic refusal with current actor/lease/generation preserved; no crew/cabin grant | PASS all original negative actor/lease/generation/airborne cases |
| Existing berth/standalone | Occupied actualMain Dynamic berth route240; same full independent exact-production-component empty-ledger cycles plus live occupied refusal/state conservation; Dynamicfoundation90/bothaccess180 | All original fit/cast/lease/walk cases retained; all12oldstates unchanged,13/13fleet; standalone scope remains standalone | PASS occupiedberth113.292source/106.700PCK plus all original ledger/cast/route cases; foundation/access complete |
| Existing world | Definitions120, registry180, feedback180, fullTitan/Predator/Paradoxhome240each | Same original physical routes/negative cases;13berths/13craft, graph11/63; sixfeedback/twelvematerials stable | PASS definitions/registry/feedback/all3oldhomes with original cases/caps |
| Existing Main | Full unchanged Titan/Predator/Paradox Main300each ALONE | Same full journeys and normal clean Quit; original fixtures only exact13-roster maintenance | PASS164.846Titan/171.175Predator/197.403Paradox, actualcleanprimaries |
| Actual package/release | Full DynamicMain300/berth240/foundation90/bothaccess180 and fullTitan300 ALONE against actual WindowsPCK; pairedexports/startup3/maps/delta/audit9/eightartifacts | Source isolation/exact same full committed fixtures/caps/clean terminal primaries; inspected current checkpoint | PASS exactPCKfullcases/Titan157.606; startup3/maps/delta/audit9/eightartifacts |

Fixed actualMain views: closedoverview(90,10,-17)look(108,2,-30), openport(92,7,-28)
look(105,1,-30), bothFOV52; actual cockpit-eye transform/FOV/near/far. Cold
three-view90s at actual960×540/eightframes/privateXvfb/x11/GLES/Dummy; use the
actual Main Dynamic, no extra staged duplicate. Every Godot Dummy/headless or
isolated, independent abort and released inputs. Native/GPU/human/fullcraft
qualification stays NOT_RUN/open; CI stays disabled.

Window2026-11-17 **03:44:50→04:59:50UTC**,75minutes ALL-IN from first mapping;
definition deadline03:59:50. Production corrections0/1. Stop dependent checks on
first unexpected failure and retain actual operands; routine compiler/caller/
assertion maintenance keeps original clock/caps/full gates. Exhaustion, unresolved
production failure or hard deadline parks whole card. Merge/push/checkpoint and
verified archive/exact branch/worktree/process/scratch cleanup are completion.
Raw/frozen contract `/srv/mudds-work/dynamic-main-20261117/`.

<a id="dynamic-berth-delivered"></a>

### Dynamic own reachable home berth — card3 DONE, infrastructure only

Accepted source **b3284183d3945041b53187f04835f69c41f361f1**, merged via
**65de367d15b12f83ec84112ca027e88ccfb35e4e**, checkpoint **b328418**; eight artifacts published with verified hashes.
The normal Main-spawn Player walks the full station prefix and five-plate spur to
Dynamic's port apron/control, then every endpoint in reverse to the original
spawn. Source113.406s and actual Windows-PCK107.029s both pass, with4710 adjacent
completed walking-tick support/capsule/head/continuity audits. All twelve old
berth poses/centres/leases/owners/tokens/occupants and craft poses stay intact.

The signed14×14m deck at identity(108,-.02,-30) has fifteen outside-edge rails and
an actual1.5m connected graph edge. Exact adopted centreZERO/half(6.2,5.8,6),
assist/speed/tilt/lift3.5/landing16.5 stay fixed. Actual closed/deployed fit,
strict misses, exclusive/foreign/stale lease refusal, complete500 body-shape
casts, ten SpringArm casts and twenty camera casts pass in source/PCK. Module
has21body/shapes,177meshes,1label,0lights/loops. Katana's reserved deck/spur remains
unconsumed. Main now has13physical berths and12flyables; Dynamic is not spawned or
selectable until card4. This staged fit/preview is not its Main pilot journey.

All ten focused source cases and complete ordinary Titan source164.200s pass;
actual PCK foundation20.672s, both full access50.440/50.235s and full Titan157.178s
pass at the same source commit. Both actual Main primaries finish clean_shutdown/
clean/session_ended. Paired exports/strictstartup3, cold fixed3views73.121s at
actual960×540, complete equal1603-entry maps,4new module paths/2intended World
changes plus78strict node_ids-only scene differences, one newUID/class, audit9
and8artifacts pass independent review. Normal HUD overlays limit presentation/
readability inspection; native/GPU/human/fullcraft gates remain NOT_RUN/open.
Sole production correction1/1 completes exact initial10/final13 audit cache
rosters; the original99a401d25 review finding/partial source are retained. No
acceptance case, threshold, original cap or route endpoint was dropped.

Verified archive: `/srv/mudds-work/dynamic-berth-20261117/records.tar.gz`,
36,896,719 bytes, SHA256
`9be91f04d347e65851ad773344cadf6ec5a47f9ef1fe3eab66d0263cb8648b1b`.
All 771 members verified, including source bundle/partial review finding,
actual inventory, source/PCK/capture/build/audit/review records and eight
published-artifact hashes. Owned cleanup completed 2026-11-17T03:43:47.306888+00:00:
exact task branch retired after pushed Main containment; worktree/process/
scratch removed. Only archive and closeout remain in its scratch directory.
The separate unfinished Paradox gunner backup remains retained. Final all-in
elapsed cost and final pushed head are in adjacent `closeout.json`.
Original frozen assignment follows as historical scope; no next task selected
by this closure.


Result: one signed14×14m physical Dynamic deck and supported≥2.8m spur reached
by the normal Main-spawn Player, with compatible `dynamic_home_berth`. Card2
f3cb99a accepted. Main stays12flyables while physical berths become13; no Dynamic
spawn/selection/pilot journey until card4. Preserve all12 olddock poses/centres,
leases/owners/tokens/occupants,12craftposes and existing routes. Do not consume
existing berths or the parked Katana deck/spur reservation.

Baseline08c57d894; branchwork/dynamic-berth-1117; WT
`/srv/mudds-work/dynamic-berth-20261117/worktree`. One HIGH implementer owns only
new Dynamic berth script/UID, module scene and one focused berth test/UID. HIGH
reviewer independently checks site/geometry/fit/route/authority and final scope.
Root owns ShipyardWorld script/scene, exact old roster consumers and full release/
integration/cleanup. No shared HeroShip/Player/GameFlow or candidate edits.

Actual baseline inventory:1404live WORLD|SHIP shapes, all12occupiedberths;
headless Dummy, exit0/raw0/source-cache-HEAD-clean. Independent inventory filtering
finds no existing above-feet obstructions in the proposed support/flight regions.
Definition frozen before production edits: identity dock(108,-.02,-30), deckworld
x101..115,z-37..-23/top-.02/thickness.4. Five disjoint spur tiles, all2.8mwide:
Entryx41.6..44.4,z-13.4..7; Turnx44.4..56.4,z-13.4..-10.6;
Southx53.6..56.4,z-45.4..-13.4; Eastx56.4..101,z-45.4..-42.6;
Northx98.2..101,z-42.6..-28.6. Floors meet boundaries only. Fifteen outer-edge
rails trace the exact union outline (recorded in task-start.json), leaving old
mouthz7 open and no transverse turn/deck-join rails. Rails.16thick/1.24high,
centres.12outside floor; endposts inset.06. Module caps21bodies/shapes,320meshes,
1label,0lights/loops. Old NodeFloorx37..49,z7..24/top-.01999998 butts newEntry atz7.
Hub(43,-.02,7) to approach(43,-.02,5.5) is a supported1.5m graph edge.

Exact receiverZEROidentity; strictcentreZERO/half(6.2,5.8,6), assistcentre(0,8,-18)
/half(18,12,26), speed27/tilt68/lift3.5; landing16.5 unchanged. Full deployed
Dynamicx[-5.2,4.5],z±5,y0..5.3 and fixed pilot/eye/stand/operator remain unchanged.
Routeslocalapproach(-65,0,35.5), port-apron(-7,0,0), hatch-control(-5.9,0,-2.4).
Full ordinary Player route, beginning actual unposed Main spawn: (8,0,11),
(8,0,13.5),(35,0,13.5),(35,0,15.5),(43,0,15.5),(43,0,7),(43,0,-12),
(55,0,-12),(55,0,-44),(99.6,0,-44),(99.6,0,-30),(101,0,-30),
(102.1,0,-32.4), then every endpoint reversed to the same actual spawn.

Independent source review found the first production composition omission in
99a401d25 before a combined candidate ran: World initial caches now contain10
berths, but the existing audit initial roster still named9 while final roster
named13. Sole production correction1/1 appends Dynamic to the exact initial
roster, preserving both exact initial10/final13 states and all rejection checks.
Original partial commit remains in source history; this was a review finding,
not an invented runtime failure. Every full gate remains required.

| Case | Initial state/action | Expected endpoint | Actual |
| --- | --- | --- | --- |
| Normal access/return | Main ordinary spawn, whole route above, port-apron/control then full reverse | Supported every adjacent completed Player tick, actual capsule/head clearance, continuity<.2m; masks/gravity unchanged, no actor pose bypass | PASS113.406source/107.029actualPCK; full4710tickroute+return |
| Own fit/authority | Stage actual standalone candidate only at exact dock, closed/deployed fit, strict miss/wrongtag/foreign/occupied/stale lease attempts | Compatible full-envelope fit; refusals atomic; all12old dock/craft/lease state conserved | PASS actualsource/PCKfit/refusals; all12oldstatesintact |
| Departure/camera | Every actual hull/access shape through full3.5m lift/18mforward/staging/approach/descent and inherited SpringArm+camera queries | No station/neighbour/rail intersections; no marker-only substitute | PASS500bodycasts/10SpringArm/20camera plusinitial/endclearance |
| Existing world/source | Full newberth240, Dynamicfoundation90, bothaccess180each, definitions120, registry180, feedback180, oldTitan/Predator/Paradoxhome240each | All old cases retained; graph11modules/11slots/11hubends/63markers,13berths/12craft; existing sixfeedback/twelvematerials unchanged | PASS all10fullsourcecases at same b328commit/guards |
| Ordinary Main | Complete unchanged Titan source300 and actualWindowsPCK300 ALONE, normal Quit | Actual primary clean_shutdown/clean/session_ended, no concurrent engine | PASS164.200source/157.178actualPCK; cleanterminalprimaryboth |
| Package/views | ActualWindowsPCK same complete newberth240/foundation90/bothaccess180; pairedexports/startup3/maps/delta/audit9/eightartifacts; original3views | Source isolation/full same cases, menu-ready exit0/marker1/raw0; fixed real960×540 captures inspected | PASS actualPCKfullcases; startup3/maps/delta/audit9/eightartifacts/fixedviews |

Fixed views: closedoverview(90,10,-17)look(108,2,-30), openport(92,7,-28)
look(105,1,-30), bothFOV52; actual cockpit-eye transform/FOV/near/far. All3 at
actual960×540/eightframes each/cold privateXvfb/x11/GLES/Dummy90s total. Every
Godot invocation Dummy/headless or isolated; CI disabled; native/human/fullcraft
NOT_RUN. Query-only capsule skin.005radius/.01height never changes the actor.
Existing stale roster literals are updated exactly for this13/12world; no cases,
comparisons, thresholds, journeys or caps may be removed.

Window2026-11-17 **02:59:27→04:14:27UTC**,75minutes ALL-IN from first mapping,
including definition, implementation, every release gate, merge/push/archive/
cleanup. Definition deadline03:14:27. Substantive correction1/1. Firstunexpected
failure retains actualoperands and stops dependentchecks; same-clock routine
compiler/caller/assertion maintenance requires full affected gates. Exhaustion/
unresolvedproductionfailure/deadline parks whole card; no automatic reset or
successor. Raw/frozen contract `/srv/mudds-work/dynamic-berth-20261117/`.

<a id="dynamic-access-delivered"></a>

### Dynamic physical port access and pilot claim — card2 DONE, standalone

Accepted source **f3cb99a1ff87adb6a29af053fa5d07faf32c93c9**, merged via
**1e227e89bdbef29e24423f644fed969fce7f7cae**, checkpoint **f3cb99a**; all eight artifacts published with verified hashes.
The same actual Player completes both full identity and elevated35degree profiles:
normal Interact/open, supported ramp/recess walk, exclusive pilot claim/seal,
real2.1second startup/neutral OFFLINE, supported release/walkout/seal, twice,
then real-command airborne OFFLINE refusal. All original negative cases and
adjacent completed-Player support/capsule/head/continuity audits pass.

Seven focused source cases pass; complete ordinary Titan source164.119s and
actual Windows-PCK157.152s finish with actual clean_shutdown/clean/session_ended.
Actual PCK Dynamic foundation20.512s, both access50.379/50.314s pass with raw-source
isolation. Both full source access51.371/51.309s retain the same committed fixture.
Paired exports/strictstartup3, cold fixed3views8.904s at actual960×540,
complete equal1599-entrymaps, one intended Dynamic.gdc change plus79 strict
node_ids-only scene differences, audit9 and8artifacts pass independent review.
One production correction1/1 raises sidepanel.7m before hinging above the shoulder;
original b494collision and routine root inventory-shape failure remain preserved.
All16fields and closed/deployed bounds/anchors stay fixed. Main remains12/17 and
12physical berths; Dynamic berth/Main/combat/service/recovery/network/fullcraft
remain open. Native/hardware/human gates remain NOT_RUN; CI remains disabled.

Verified archive: `/srv/mudds-work/dynamic-access-20261117/records.tar.gz`,
31,271,391 bytes, SHA256
`a192b5b4227e882081cef24c0af60a86cca8c62b89c89a10202cc7b95821e1ee`.
All 440 members verified, including the source bundle, both retained failed
attempts and actual source/PCK/capture/release/review records. Eight published
artifacts remain in this repository's builds directories. Owned cleanup completed
2026-11-17T02:58:00.002275+00:00: exact branch retired after pushed Main containment;
worktree/process/scratch removed. Only archive and closeout remain in its scratch
directory. The separate unfinished Paradox gunner backup remains retained.
Final all-in elapsed cost and final pushed head are in adjacent `closeout.json`.
Original frozen assignment and failure history follow; no next task selected by
this closure.


Contract: adopted [Dynamic card2](docs/design/DYNAMIC_IMPLEMENTATION_PROPOSAL.md),
foundation04a0de1 accepted. Real Player walks port ramp/recess, claims one helm,
seals, starts for the unchanged2.1seconds, returns neutral OFFLINE, releases
inside, walks out, seals and repeats. Standalone only; Main stays12craft/12berths.
Baselinebb6dabf33; branchwork/dynamic-access-1117 and
`/srv/mudds-work/dynamic-access-20261117/worktree`. One HIGH implementer owns
only Dynamic script and one focused journey fixture/UID; HIGH independent review.
Root owns existing foundation's exact conditional boarding assertion, all engine
checks, release, integration and cleanup. No shared HeroShip/Player edits.

Definition frozen before production changes after analytic independent GO:
closed9×10×3.6m; deployedx[-5.2,4.5],z±5,y[0,5.3]. Exact2m-wide rampx-5.2..-1.5
rises0..55cm; recessx±1.5,z±2/floor.55, aperture2×2.3m, beside-chair≥1.2m.
CentralFloor port edge trims to-1.5; port sill drops.5m in first60% motion.
Port glass rotates90degrees clockwise aboutZ at(-1.6,3.4,0). Roofx±1.5 hinges
about aftedge(0,3.4,2.12), with front/top bound
3.4+4.24sin(angle)+.2cos(angle)≤5.3. Two equal1.85m ramp leaves meet at-3.35;
outer stows offset(+.7,+.5), extends first60%, lowers80..100%; inner stows-.15m
and extends60..80%. Actual matching mesh ARRAY_VERTEX/convex shapes, outward
normals and no positive-volume overlap throughout. Closed/deployed extrema,
all16 approved fields, exact pilot(0,.50,-.8)/eye(0,2.26,-1.05)/stand(-.9,.55,.4)
and identity receiver retained. Hatch(-4.2,1.6,-2.4) on visible bracket
x[-4.3,-1.6],z[-2.5,-2.3],y[1.5,1.7]; safe operator(-5.9,0,-2.4).

**Measured first failure and sole production repair:** b494f8960 passes all
three foundation cases, but access trajectory fails5.571s atfraction.01:
PortSealedAccess sweeps its.85m lower edge into PortShoulder (z1.2..2/top1.5).
First raw attempts are retained unchanged. Independent repair GO raises the side
panel.7m vertically during0..60%, then hinges90degrees about(-1.6,4.1,0) during
60..100%; hinge minimumy1.54804 clears shoulder1.5. This revises intermediate
motion/open-side height only; fixed closed/deployed bounds, ramp/aperture,
operator/stand/pilot/eye, every case/cap and03:40:47deadline remain unchanged.
One production correction1/1; complete fresh source/PCK matrix still required.

| Case | Initial state and action | Expected | Actual |
| --- | --- | --- | --- |
| Physical identity | Real Player initially(-7,0,0), closed crossing attempt and walk back; operator→open Interact→(-5.9,0,0)→fixed stand; normal claim/seal/start/OFFLINE/release; reverse route/seal, twice | Exclusive existing reservation/seating APIs, adjacent completed walking-tick support/capsule/head audit, continuity<.2m, restored masks/gravity; no pose/clock bypass | PASS51.371s; exactsourcef3cb99a, raw0/marker1/guards4 |
| Physical transformed | Same complete route/cases with fixture35degree yaw and origin(23,7,-19) | Same supported two-cycle result | PASS51.309s; samecompletefixture/guards |
| Refusals/motion | Foreign/duplicate/stale claims, closed crossing, open/moving launch, active/unsupported opening and final real-command airborne OFFLINE exit; actual intermediate geometry/collision | Atomic refusal, no free cabin; all original bounds/clearance checks | PASS101fractions plusactualmotion/walkticks; allrefusals |
| Foundation regression | Existing full Dynamic/Utopia/Salyut foundation fixtures90s each, definitions120, boarding120 | Same17 profiles/16fields/real controllers/weapon state/full geometry and old policies; only Dynamic now has boarding area | PASS21.689/24.573/22.745s; definitions2.519/boarding8.125 |
| Ordinary integration | Complete unchanged Titan Main source300s and actual Windows-PCK300s ALONE, normal HUD Quit | Actual primary clean_shutdown/clean/session_ended; no other engines concurrent | PASS164.119/157.152s; actualbothprimarycleanterminal |
| Package/captures | Actual Windows-PCK Dynamic foundation90s/both full access180s; paired exports/strictstartup3, complete payload delta/maps/audit9/eight artifacts | Source isolation, same assertions/caps; exports menu-ready; no unexpected payload change | PASS actualPCK20.512/50.379/50.314; startup3/maps/audit9/eightartifacts |

Fixed views: closedcamera(10,7,12)look(0,1,0), openport(-10,6,-1)look(-.5,1,0),
bothFOV52; actual cockpit-eye transform/FOV/near/far. All3 at actual960×540,
eight frames each, cold private Xvfb/x11/GLES/Dummy90s total. No capture
resizing/quality/camera workaround. Every Godot Dummy/headless or isolated;
CI disabled, native/hardware/human/fullcraft gates remain NOT_RUN.

Budget02:25:47→03:40:47UTC2026-11-17,75minutes ALL-IN, including definition,
checks/build/review/merge/push/archive/cleanup. Definition deadline02:35:47.
Substantive correction1/1; first unexpected failure retains operands and stops
dependent checks. Routine caller/assertion/compiler repairs retain same clock
and all full gates. Unresolved production failure/exhaustion/deadline parks whole
card; no silent successor/reset. Proof/raw/task-start in
`/srv/mudds-work/dynamic-access-20261117/`. Close with actual source/package
commits, measured cumulative cost and exact-tip cleanup.

### Historical stop: earlier Katana home-berth attempt (2026-11-17)

**2026-11-17 deadline stop; not integrated or published.** The fixed
00:52:39→02:22:39UTC all-in window expired before final review, package audit9,
eight-artifact publication and integration/cleanup were complete. Source
`7e8c177cad339932da67cc290b77833198360f7b` and runtime/export
`8db7ea0c47e43830c633415e035532eb164716c7` are unaccepted candidates.
Ten focused source cases passed at their actual recorded commits (the final
change only updates Predator's excluded graph-count fixture); full ordinary
Titan source165.208s and Windows-PCK157.202s both ended with actual clean
terminal saves. Four focused actual PCK cases, paired exports/strict startup3,
complete pair/payload delta and corrected original960×540 three-view
capture74.246s passed. These do not substitute for the missing final gates.
Production corrections remain0/1; every prior caller/roster/capture failure is
preserved. No runtime changes were merged; latest accepted checkpoint remains
5ae5879, Main12craft/12physical berths. Cleanup after the deadline is recorded
as overrun, not excluded from cost. No successor/retry or extended clock is
selected. Candidate source, unpublished build inputs, logs and frozen contract
are preserved in the verified archive at
`/srv/mudds-work/katana-berth-20261117/records.tar.gz`.
Archive372175575bytes, SHA256
`4ad49d12d37dcb1d33b6d4269cd36acd1adeda65cd7d9627e3da78a2dcdc52f1`;
all1499members verified, including a verified candidate source bundle and
unpublished EXE/ELF/Linux archive.
Owned cleanup completed2026-11-17 02:25:02.312898UTC: actual all-in
92.388548minutes (2.388548minutes overrun). Both clean worktrees and the exact
local task branch were removed after archive verification; remote task branch
was absent. Only archive/closeout remain in its scratch directory. The separate
unaccepted Paradox gunner backup remains retained.

Original frozen assignment (historical, not currently running):

Result: a signed physical Katana deck/spur and compatible `katana_home_berth`
are reachable by the normal Main-spawn Player and usable by the actual standalone
candidate. Keep all twelve existing dock transforms/leases/routes/craft; Main
stays12flyable craft while the physical berth registry becomes13. Katana spawn,
selection and Main pilot journey remain card4. Card2 dependency5ae5879 is accepted.

Baselineb403e0749; WT `/srv/mudds-work/katana-berth-20261117/worktree`, branch
work/katana-berth-1117. One HIGH implementer first maps current occupied geometry
and proposes one measured site/route, then owns only new Katana berth module
script/UID/scene and its focused runtime berth test/UID after root freezes pose.
HIGH reviewer checks geometry/fit/support/authority independently. Root owns
ShipyardWorld script/authored scene, route registry expectations, necessary exact
old-berth-count test updates, all engine commands/release/integration/cleanup.
No shared ship/player/GameFlow/authority edits, nested agents or agent engines.

Fixed adopted contract: root-local identity DockingReceiver; strict final centre
ZERO/half-extents(7,6.5,7), exact candidate root dock. Clear physical deck≥16×16m,
port ramp x-6..-1.5/z±1.1/y0..0.6, supported apron tolocalx-8, approach≥2.2m.
Deployed complete hullx[-6,5.5],z±6,y[0,5.8]; assistlocalcentre(0,8,-18),
half-extents(20,14,30), speed28/tilt70°, lift4; final landing-speed15 unchanged.
Do not consume an existing/deferred berth or change the approved craft geometry.
Exact world dock pose, supported route endpoints, old-neighbour sweep/camera
checks and fixed views MUST be frozen here before production edits. First15m
mapping ends at those concrete fields or a named absent safe site; no rolling
research. Its time is included in the same all-in window below.

Cases: normal Main-spawn actor walks whole unchanged station prefix/new spur to
port-control/apron and returns with completed-tick floor/capsule/head/continuity
checks, no actor pose/clock/mask/gravity bypass. Actual standalone Katana at the
exact candidate dock satisfies deployed/stowed strict bounds and support; broad
assist cannot accept a strict final miss, wrongtag/foreign/occupied/stale leases
refuse atomically, old12 dock poses/occupants/leases stay exact. Query full4m
lift/forward departure/approach/camera geometry against actual station/neighbours;
inspect original fixed-source geometry views. No hidden floating floor/gap/rail
across a live route. New module is a real connected registry/graph endpoint,
without ship ownership or gameplay authority beyond its ShipBerth.

Acceptance includes new full-world berth test240s, same Katana foundation90s and
both full access180s profiles, definition/berth120s, full existing route-registry
and Titan/Predator/Paradox home cases at their recorded caps, full unchanged Titan
Main300s ALONE/actual clean terminal primary. Freeze literal existing home/route
caps during definition, before tests/code. Clean paired exports/startup3, actual
WindowsPCK new full berth/foundation/bothaccess/fullTitan with identical caps and
source isolation, complete pair/payload delta/audit9, eight checkpoint artifacts,
independent review, merge/push/archive/exact-tip branch/worktree/process cleanup.
Every Godot Dummy; headless/private Xvfb x11/GLES; original whole routes/caps and
source/cache/head guards retained. CI disabled; native/human/fullcraft NOT_RUN.

Window2026-11-17 **00:52:39→02:22:39UTC**,90minutes ALL-IN from first mapping;
definition deadline**01:07:39UTC**. Substantive corrections0/1; no clock reset.
Stop dependent checks at first unexpected failure, retain exact operands and
measure cause before correction; exhausted repair/deadline parks the full card.
Raw/task-start `/srv/mudds-work/katana-berth-20261117/`.

**Definition frozen after actual baseline inventory and independent placement GO.**
Identity dock(72,-.02,-30); deckworldx63..81,z-39..-21,top-.02; slabs A
x45.6..48.4,z-9.4..7; B x48.4..65.4,z-9.4..-6.6; C x62.6..65.4,z-21..-9.4,
allwidth2.8/top-.02 andphysicaledgejoins. Hub(47,-.02,8.5) onexisting
StarboardBerthNode, moduleapproach(47,-.02,7), one1.5m graphconnection.
Actual oldnodefloorx37..49,z7..24/top-.01999998 is the only exit-region collider;
no oldrail/prop needs removal. Actual deck and complete assist/departure regions
contain zero oldcolliders; all65 neighbouring spurcollider AABBs clear proposed
slabs/railmargins, nearest Garden separation.590m. Do not change any oldmodule.

Frozen ordinary route from unchanged Main spawn(-8.5,.18,11): (8,0,11),
(8,0,13.5),(35,0,13.5),(35,0,15.5),(39,0,15.5),(47,0,15.5),(47,0,8.5),
(47,0,7),(47,0,-8),(64,0,-8),(64,0,-22),(64,0,-30)apron,(65.4,0,-28.4)control,
then same supported reverse return. The first actual caller hit the legacy
Habitat rail atworldz12.87/x45..48.8. Routine caller263a63b inserts(39,0,15.5),
(39,0,8.5) after the retained(47,0,15.5), before retained(47,0,8.5), and includes
the same detour in reverse. Every frozen endpoint/order, full240s cap and every
actor/support/clearance predicate stay intact; no old geometry is altered. First
failure/raw operands remain preserved; production corrections remain0/1. Registry2cf1922 also completes the
existing probe helper and both exact authority dictionaries for the frozen11
modules/4 berth owners; all original deepcopy/red-mutation/reentry predicates
remain. Its earlier failed run is retained; no production repair is consumed. Keep safe rail openings at both L turns and
deck entry; actorcapsule .38 must remain supported/clear. One independent
candidate initial fixture at exact dock proves actual receiver/deployed fit,
strict miss/wrongtag/foreign/occupied/stale lease refusal and query sweeps;
it does not register Katana in Main or replace the normal Player route.

Freeze source caps: newberth240, Katanafoundation90, bothfullaccess180each,
definitions120, route-registry180, Titan/Predator/Paradoxberths240each,
fullTitanMain300ALONE. Existing feedback-world180 also protects the changed
canonical cache roster, retaining all six displays/twelve material IDs. Actual PCK repeats newberth240/foundation90/bothaccess180/
fullTitan300ALONE with raw-source guards and exact excluded constants inlined.
New full berth checks preserve all12actualdock/transforms/occupants/leaseowners;
registry13berths/12flyable, graph11modules/11slots/11hubends/63route markers,
newroutesapproach/port-apron/hatch-control. Source registration/count caller
updates preserve every legacy case/threshold and explicit old IDs.

Freeze views: closedoverviewcamera(54,10,-15)look(72,2,-30), openport(56,7,-28)
look(69,1,-30), bothFOV52; third actual candidate cockpit-eye transform/FOV/near/far.
Project960×540 viewport, eight frames each, fullthreeview90s cold private
Xvfb/x11/GLES/Dummy; no camera/quality/cap workaround. Staged probe for geometry
captures is not Main registration. Actual4m lift then18m forward and staged
assist(72,7.98,-48) approach hull/camera queries use original collision shapes;
no enlarged volume or hidden floor. Newmodule caps≤20bodies/shapes,≤200meshes,
1label,0lights/process/physicsloops. Production edits may now start under the
same02:22:39UTC absolute deadline and0/1 substantive correction budget.

<a id="katana-access-delivered"></a>

### Katana physical port access and pilot claim — card2 DONE, standalone

Accepted source **5ae5879d9d27f4090788e15daeae93d7565a95a7**, merged/pushed via
**80cf73e1eff5974edda230077e7482fae8f30f45**, checkpoint**5ae5879**. Same real Player
walks apron/control/port ramp/recess, claims the exclusive pilot through existing
APIs, completes sealed2.3s startup/neutral OFFLINE, safely releases, walks out and
seals, twice at identity and separately elevated35degree yaw. Original foreign/
duplicate/stale, closed crossing, unsafe propulsion/opening and airborne-exit
refusals pass. No actor pose/clock/mask/gravity bypass replaces normal controls.

Actual retracted ramp clears the sill; staged sill/inner/outer motion preserves
approved hull/deployed bounds, exact open ramp/recess/eye/anchor and all16 fields.
The sill travels an additional.1m as the measured geometry repair; intermediate
poses intentionally change. Renewed production correction**1/1**. The original
moving-vertex test wrongly read rounded derived get_faces triangles; same-instance
ARRAY_VERTEX and collision agree at distance0. Its routine API correction retains
original comparisons/bounds/skin/cases/caps. All earlier failed raw runs remain.

Five focused source cases and full Titan164.321s pass; actual Windows-PCK
foundation19.236s, both complete access profiles50.406/50.540s and full Titan
157.178s pass from blank source-isolated directories. Both actual Main primaries
end clean_shutdown/clean/session_ended. Three fixed source views, clean paired
exports, three strict startups, complete equal1599-entry Win/Linux maps, reviewed
one intended Katana script change plus79 typed node_ids-only scene differences,
existing audit9 and all eight published artifacts pass independent source/package
review. Native/human/fullcraft/network/comparative handling stay open/NOT_RUN;
Katana is not in Main, which remains12/17. Card3 berth work is now dependency-ready
for bounded selection; it has not been implemented by this card.

Verified archive `/srv/mudds-work/katana-access-renewal-20261117/records.tar.gz`,
33,039,942bytes, SHA2564fb9cceb50fab433e4d58adfd7f6deae164d5e6fe53130f94093b8178cdf6d22,
440members, all member hashes verified. Exact source bundle, original failed
archive and all current failure/source/PCK/build/review records are retained.
Final cost, pushed head and owned cleanup are recorded in adjacent closeout.json;
original37.844minutes are preserved in addition to the renewal's actual cost.
Owned task branch/worktree/processes are retired after verified archive and pushed
Main containment; the separate unfinished gunner backup remains retained. Hosted
CI stays disabled. Original renewal contract follows as historical scope:


Goal/result: approved Katana card2, same real Player walks apron→portcontrol→
ramp/recess→helm, Interact reserves/seats one pilot, sealed2.3s startup/neutral
OFFLINE, safe normal release, supported walkout/seal; repeat twice, separately
identity and elevated35degree fixture. Full original Katana card below supplies
all unchanged cases, coordinates, guards and thresholds. Main stays12/17;
Katana berth/Main/remote/free-cabin remain separate and gated.

Current baseline35a4b5696 plus restored unacceptedbf5834b22 only in unchanged
Katana script/journey test. Prior37.844minutes and both failures stay attached.
Measured cause: closed PortSill/PortRamp0 overlap area.21999645233154m², witness
(-1.55,.78,0). Fix actual stowed/moving geometry; do not relax non-overlap or
change approved resource values, hull/aperture/ramp/recess/eye/anchor/reach.

HIGH implementer owns only Katana script/scene and existing journey test/UID;
HIGH independent reviewer checks actual moving geometry and claim/exit lifecycle.
Root owns existing focused/fullMain/package commands, release/integration/docs/
cleanup. No sharedruntime edits, nestedagents or agentengines. WT/branch:
`/srv/mudds-work/katana-access-renewal-20261117/worktree`,work/katana-access-1117.
One initial actor/ship/apron setup per process, original(-8,0,0) and safecontrol
(-6.6,0,1.6); all later movement/Interact/boarding/release use existing APIs.
Closed11×12×3.8; deployedx-6..5.5,z±6,y0..5.8; ramp2.2wide x-6..-1.5/y0..0.6;
original opening/recess/helm/docking transforms and all16 fields remain fixed.

Required: defaultjourney90s; --access180s; --access --transformed180s; definitions/
berth120s; boardingarea120s; unchanged complete Titan Main300s ALONE/actual
clean terminal primary. Every on-foot tick retains completed-Player audit,
continuity<.2m, support, fullcapsule/headclearance; only original query skin
.005radius/.01height allowed, actor unchanged. All original negative reservations,
unsafe start/open/airborneexit and secondusableclaim cases remain. Fixed closed/
open/piloteye private Xvfb/x11/GLES images. Clean pairedexports/startup3; actual
WindowsPCK foundation/bothfullaccessprofiles/fullTitan with identical caps from
blank isolated directories; complete maps/audit9, eight checkpointartifacts,
independent review, merge/push/archive/cleanup. Each check exit0/one marker/raw0,
clean source/cache/HEAD guards. Dummy audio always; CI disabled; native/human/
fullcraft gates NOT_RUN. No source-only or subset acceptance.

Window2026-11-17 **00:03:55.922432→01:33:55.922432UTC**,90minutes ALL-IN including
mapping/restoration/checks/checkpoint/review/cleanup. Causal correctionb93f10015
is delivered; renewed allowance**1/1 used**. Import14.469s/raw0 and exactsource
review pass; complete runtime/render/package gates pending. Renewed counts are
recorded separately from historical1/1. Stop at first unexpected failure,
retain actual operands, require measured cause before repair; exhausted repair/
deadline parks this fullcard. Raw root `/srv/mudds-work/katana-access-renewal-20261117/`.

### Vortex continuous physical access — renewed card2 PARKED, unmerged

Final candidate **49217b6fa2d33c76e57c5362d58036f74c5efb0c** imports cleanly
(14.617s) and passes foundation/controller/geometry (22.823s/1027checks), zero
diagnostics and all source/cache/HEAD guards. Source review accepts the causal
moving-toe correction and genuine supported side-control walk; no gameplay
acceptance is implied. The same real Player opens, walks inbound and reaches
the helm, but the first return fails the unchanged full capsule-clearance query.
At local(0,.518733,9.970517), fully open/OFFLINE/on_floor, actual contact is
SternRampFirstCollision, normal(0,.970142,.242538), depth.00038754337584m.
Identity access exits1 after16.895s; the complete route/reuse has not passed.
Small depth is not a tolerance waiver or proof of a harmless numerical cause.

Renewed correction**1/1** is consumed. Transformed/reuse completion, remaining
regressions/full Titan/captures/exports/startups/PCK/package audit/checkpoint are
**NOT_RUN**. No source merge or new checkpoint; latest validated213a2d8 remains.
Verified archive `/srv/mudds-work/vortex-access-renewal-20261116/records.tar.gz`,
11,603,132bytes, SHA256f0a287fc4cb997a1d945783b4fbcbebd94f38a9d3788878a1ca86230f60e005b,
60members, all member hashes verified; exact candidate bundle and original failed
archive included. Closed2026-11-17 00:00:51.828606UTC,14.406minutes this renewal,
49.296 cumulative including original34.89. Owned processes/worktree/exact local
branch and scratch cleaned after verification; no remote task branch created.
Reopening needs the actual return-contact cause and an authorized repair budget,
with every original route/clearance/geometry/package gate intact. Card3 stays
gated. Original renewal contract follows as historical scope:


Outcome: same real Player walks fixture apron→physical stern hatch/ramp→aisle→
helm approach→outside, seals and reopens twice, without jumps, pose staging or
collision bypass. Existing sealed/start/moving/unsupported safety remains intact.
Approved [card2](docs/design/VORTEX_IMPLEMENTATION_PROPOSAL.md) and full original
card/cases below remain binding. Main stays12craft; berth/Main/roles are separate.

Baseline accepted Main6aba2b189 plus exact archived unaccepted1416c9ece candidate
(only five original owned files; no concurrent changes to those files). Preserve
original34.89minutes, original envelope failure and archived raw. Measured cause:
rigid ramp toe reachesz12.078866 at fraction.909 and contacts the real apron
operator. Renewed repair must keep the complete animated ramp inside original
z≤12.0001 and clear the ordinary actual capsule throughout opening/closing;
no reach, floor flag, endpoint, tolerance or geometry-baseline inflation.

Owner: HIGH implementer owns only Vortex script, existing Vortex foundation/access
tests+UID and existing definition evidence-notes wording; approved numeric values
unchanged. No shared runtime edits. HIGH independent reviewer checks actual rigid
mesh/collider trajectory and support/engine lifecycle; root owns commands/release/
integration/cleanup. No nested agents or agent engines. Worktree/branch:
`/srv/mudds-work/vortex-access-renewal-20261116/worktree`,work/vortex-access-1116.
One initial production ship/deck/Player pose per process; identity and separately
translated/yaw35fixture(30,.38,-20), same composed apron. All later movement uses
real Player controls and discovered/reachable hatch interaction. Preserve entire
original inbound/return/reuse, closed refusal, capsule/head/support sampling,
interior registration/retirement and engine safety cases.

Required checks, each exit0/exact success marker/zero unexpected diagnostics:
Vortex foundation90s; access identity180s; access transformed180s; definition/berth
120s; moving interior120s; unchanged complete Titan Main300s/actual clean terminal
primary. Fixed closed/open/helm-eye private Xvfb/x11/GLES views; exact visible and
collider transforms through intermediate motion. Clean paired exports and strict
startup3; actual Windows-PCK foundation/both complete access profiles/full Titan
from blank isolated directories with same limits; full payload delta/audit9,
fresh EXE/ZIP/notes/preview and paired Linux before review/merge/push/cleanup.
All engines Dummy; native Windows/GPU/human/full-craft/network gates stay NOT_RUN;
hosted CI remains disabled. No source-only or fixture-only full craft claim.

Window **2026-11-16 23:46:27.459059→2026-11-17 01:16:27.459059UTC**,90minutes
ALL-IN including restoration/mapping/checks/package/review/cleanup. Owner-reset
allowance initially0/1, consumed1/1 by49217b6 as recorded above. Stop at first
unexpected failure; retain actual operands, measure cause before correction;
exhausted repair or deadline parks this same full card. No dependent card3 starts.
Raw/closeout root `/srv/mudds-work/vortex-access-renewal-20261116/`.

### Station panel shader compilation — PARKED, unmerged

Final candidate **afd6048bd8f1f6771de6f687d12537720ae5ea4e** fails the unchanged
stock-Mesa25 cold five-view capture: exit124 after90.342s, first four images
saved, fifth mount close-up absent. Exact final import and focused binding suite
pass (6.583s/2.621s, zero diagnostics); independent review accepts only the source
correction's identity/lifecycle handling. No production or package acceptance.

The measured late material-assignment gap was corrected with one deferred retry
and final non-Activity discovery; Activity snapshots retain their captured actual
renderer identities. This consumes the **1/1 substantive correction** and does
not resolve the required rendering outcome. The remaining shader owner/cause is
not established. No more changes or retries were selected after this failure.
Remaining station regressions, full Titan, paired exports/startups, actual-PCK
checks/five views, package audit and a new checkpoint are **NOT_RUN**. Candidate
source is not in Main; latest validated checkpoint remains213a2d8. Gunner card8
remains independently parked with its original gates and cost.

Verified source/raw archive:
`/srv/mudds-work/station-panel-shader-20261116/records.tar.gz`,71,819,845bytes,
SHA25668a18bfde32bb12705dae3b2660f9cee8fbb219a17c02bcea5fd0a6167ce73a2,
4,715members, every member hash verified. Includes a verified exact candidate
bundle, binary source diff, baseline/earlier/final failures, partial captures,
source/cache inventories and focused results. Reconstructible imported caches
are inventoried rather than copied. Closed2026-11-16 23:44:36.208730UTC,
**68.187minutes** against original90-minute all-in window; original failures and
cap retained. Both owned worktrees/processes and the exact local branch are
cleaned after archive verification; no remote candidate branch was created.
The separate local/remote gunner backup branch remains an explicit unfinished
exception. Native/human/full-release gates remain open and hosted CI stays off.

Reopening requires a measured remaining renderer/shader cause and a justified
production correction within an authorized allowance; do not repeat this failed
candidate or weaken views, cameras, features, frame counts or the90s limit.
The original selected task contract follows as historical scope:


Outcome: accepted Main renders all five existing fixed camera views, including
the close view that stalls GL shader linking, within the original90s cap under
stock Mesa25/private Xvfb/x11/GLES/Dummy with fresh shader/user/config caches.
Preserve the exact cameras/eight frames/geometry, world grain, original texture
paths/mipmap sampling, normalstrength.32/sharpness4, roughness/metal/AO response,
clearcoat families and animated door UV phase. No feature/light/quality cutback.
The accepted Main baseline also reproduces the failure independently of gunner.

Bounded production seam: a supported panel shader with the same material math,
bound to canonical StandardMaterial source values through a world-owned render
binding. Native Resource.changed does not emit for the required setters, so
render-frame synchronization and explicit lifecycle ownership are necessary.
Do not mutate native material RIDs. Unsupported materials retain their original
renderer; source/actual renderer identities stay explicit. Producer-owned audit
fingerprints must be recorded after intended binding, or their subtree remains
outside this change. Original gunner card stays parked and unmerged.

One HIGH implementer owns StationSurfaceKit/new shader/material/binding and its
focused runtime test; root owns selected world/door producer integration and
necessary existing material-test consumers. One HIGH independent reviewer
checks shader equations, mip/filter parity, identity and lifecycle. Worktree
/srv/mudds-work/station-panel-shader-20261116/worktree, branch
work/station-panel-shader-1116, baseline10a695150. No recursive agents/engines.

Acceptance: stock accepted-baseline failure retained; targeted runtime material
and source↔renderer/update/reentry/teardown checks; original station triplanar,
finish, playability and door checks; complete Titan source300/actual primary;
five full source cold-render views90 with original frames/cameras and inspected
PBR response. Clean paired exports/startup3, actual exported Windows-PCK station
checks/Titan/five cold-render views with source isolation, complete package delta,
audit9/fresh checkpoint/independent review before merge/push/archive/cleanup.
Native Windows/GPU/device/human/full-release gates remain NOT_RUN, hosted CI off.

Window2026-11-16 22:36:25→2026-11-17 00:06:25UTC90minutes ALL-IN including mapping;
substantive corrections0/1. Stop and retain the first unexpected failure; require
measured cause before correction, no reduced visual/case gate or clock reset.
Shader-owner mapping and supported API probes are included in this window.

### Durable save float roundtrip — dependency DONE

Accepted source **213a2d8849ab5972ffcf7d03f60bb6134d8e1e10**, checkpoint
**213a2d8**. Valid timestamps commit/reload and later terminal events persist;
existing reader/schema/digest verification and exact recovery-stage bytes remain
intact. Eight focused suites and full Titan source164.036s pass; safe-start
retains exactly three deliberate fault-fixture warnings with zero unexpected
warnings. Actual Windows-PCK store and full Titan157.211s pass, including primary
clean_shutdown/clean/session_ended. Paired exports, strict startups3,1599equal
payload maps (one intended script change), existing audit9 and seven artifacts
pass independent review. Native Windows/GPU/hardware/human/full-release gates
remain NOT_RUN. The original runner warning rejection and original Titan failure
are preserved; the unobserved original handoff tick is not retrospectively proven.

Verified archive: /srv/mudds-work/save-float-roundtrip-20261116/records.tar.gz,
14,033,256bytes, SHA256700565989be0d277fe91d4cca4b28fade3a6cec1509fbaac7e85e7400d1743dc,
208members, all member hashes verified. Closed21:25:18.899495UTC in20.315minutes;
merged/pushed main460cc941b, completed branch/worktree/process/scratch cleaned.
Substantive repairs0/1. Original task
card and acceptance contract follow for historical reference.


Outcome: valid runtime diagnostic timestamps survive a committed save, reload,
subsequent events and normal shutdown. Actual Godot JSON decoding can change a
floating-point value by one ULP; the existing writer hashes the pre-encoded value,
then its own reader rejects the staged file (`temp_verification_failed`). A
reproducer using the failed Titan primary records tick5996/99.9333333333289s,
then CLEAN_SHUTDOWN: both commits reject and leave generation59/event count3.
This is a reproduced persistence defect; the original Titan event tick was not
captured, so its exact causal attribution remains unproven.

Scope: only production `scripts/persistence/user_data_store.gd` and its existing
numeric/legacy regression cases in `tests/user_data_store_test.gd`. Preserve the
schema, old valid saves/readers, full-precision numeric boundary, strict digest
verification, transaction authority and rotation/recovery behavior. Hash the
payload as decoded from the actual wire document. No validator/schema family.
One HIGH implementer, one independent HIGH reviewer; root owns checks, package,
integration and cleanup. Branch `work/save-float-roundtrip-1116`, worktree and
raw records `/srv/mudds-work/save-float-roundtrip-20261116`.

Acceptance: deterministic regression fails against unchanged writer and passes
candidate; original failed primary plus bad-float event and terminal event commit
and reload; existing store/rotation/crash-point and diagnostic record/lifecycle/
production/Main integration and safe-start suites pass. Full ordinary Titan
Main ends with actual clean_shutdown/clean/session_ended. Clean paired checkpoint
exports, three strict startup checks, actual Windows-PCK store and full Titan
checks, package delta and independent review before merge/push. Native Windows,
GPU, hardware and human gates remain NOT_RUN; hosted CI stays disabled.

Budget: 2026-11-16 21:05:00→22:35:00UTC, 90 minutes all-in, renewed substantive
repair0/1. Stop on first unexpected failure, preserve actual operands and causal
repair; no weakened checksum or skipped acceptance. Prior gunner cost/failures
stay with that card. No product completion or accepted gunner build claimed.

### Paradox physical gunner cannon — card 8 PARKED, unmerged

The complete candidate **c743f585d0a70beb0e6100b34a47147d16280e08** is preserved
on local/remote `work/paradox-gunner-1116`. This is the single retained unfinished
branch for this task. It is not in Main or the latest checkpoint213a2d8.
The idle worktree/processes and scratch are removed at closeout; no unaccepted
source is merged to retire its branch.

All **16 source cases pass** on this exact candidate, including the actual
physical gunner's two3.2s startups/50damage hits, normal stand/reseat, passenger
refusals and both original armed pilot sorties. Full default196.801s,
crew252.013s, Titan163.923s and Predator171.109s Main journeys pass and their
actual primaries are clean_shutdown/clean/session_ended. Focused simultaneous
pilot/gunner streams retain exact650/70/.62 and360/50/.30, independent persistent
clocks, arc/readiness/physical-owner/range/faction/obstruction and cleanup checks.
These passes do not close the full card.

**Failed gate:** the fixed fifth mount close-up does not complete within the
original90s five-view capture cap. The four original views save, but the close-up
at local(0,8,-12) looking at(0,5.7,-8),FOV60 stalls at shader program linking.
No camera, eight-frame settling period, endpoint or cap was relaxed. Mesa25
llvmpipe, Zink/lavapipe and a private checksum-verified Mesa26.1.6 copy reproduce
the failure; a permitted shader-cache-only preparation also fails. All attempts,
partial images, profiles, real native maps/stacks, shader dumps and exact cache
inputs are retained. The system graphics installation was not changed.

Native symbolization locates NIR range-analysis/algebraic optimization inside
GL program linking. The last dumped pair uses world-space triplanar mapping,
normal mapping and clearcoat, matching the shared station surface recipe;
the particular material instance is not yet established. Paradox's untextured
mount materials do not match. A candidate-only cosmetic change is not a causal
repair. **No production correction was made or consumed (0/1).**

Exports, strict package startups, all12 actual Windows-PCK cases, full package
delta/audit and new gunner artifacts remain **NOT_RUN** after the failed gate.
There is no FINAL_GO/PACKAGE_GO. Native Windows/GPU/device/human/readability,
network/full moving cabin/full craft and full-release gates remain NOT_RUN/open;
hosted CI remains disabled. All36 parent outcomes remain open.

Verified archive:
`/srv/mudds-work/paradox-gunner-renewal-20261116/records.tar.gz`,
164,636,136bytes, SHA256
799401a266ea0327c29b1e47115b2e615bb720aad98649616493c798f4a8671d,
9,128members, every member hash verified. It includes the exact source bundle
and nested original-attempt archive (SHA58799edd23f3fc9ab518046f8e49ec6435bbe1392543b7e3c43b47ef2a6749b0),
full frozen card, all16 raw cases/four actual Main primaries and all render
failures. Original first-attempt71.367minutes and failures remain attached;
accepted save prerequisite20.315minutes is separate. Renewed all-in window
21:25:48→22:55:48UTC was not extended; adjacent closeout records actual total
cost and cleanup. The earlier default-aim fixture correction, compiler annotation
and missing diagnostic ring failure are preserved rather than relabeled PASS.

Reopening requires a causal shared-shader repair or a complete original visual
gate in an eligible environment, followed by explicit selection of this same
full card with cumulative cost/allowance and all fresh required checks. The
approved [proposal/card8](docs/design/PARADOX_IMPLEMENTATION_PROPOSAL.md) remains
the scope: full16source/12PCK/fiveviews/pairedexports/startup3/maps/audit9/eight
artifacts before integration. No smaller subset is accepted. No successor is
selected here.

### Paradox pilot primary — card 7 DONE

Accepted source **86c5a9024f58d1564aa83829207f0f03a193f07d**, merged by **dae47aa707e453108d133a86e25443b38e406d23**; paired checkpoint **86c5a90**.
The actual physical pilot now fires the approved heavy forward primary with
ordinary FIRE. The unchanged Jovian resource resolves hitscan at 650m, 70 damage,
1.61290322580645 shots/s and nominal .62s interval. Its two exact nose anchors
alternate one firing stream: one accepted hit/event per shot. Source 1111 is
unique; earlier source IDs and all eleven earlier craft remain unchanged.
No ammunition, charge, travelling bolt or heat mechanic is invented.

The production pilot prefab opts in; the standalone foundation remains unfitted.
Current actual seated pilot/reservation, sealed live craft, ONLINE/component
readiness and the existing timer fence emission. A synchronous exact emission
is consumed once, so manual/stale callback replay cannot mint damage. Crew and
passenger cannot operate this primary. Real faction/world obstruction rules
protect friendly/occluded targets; candidate nose/hull guard refuses inward fire.
Refusals present honest primary feedback through the existing HUD/audio owners.

Fifteen exact clean-source cases pass: focused primary, the existing complete
live combat regression, default full Paradox Main (197.197s), full crew-mode
Main (218.245s), full Titan/Predator Main and preserved original berth,
foundation/access/carry/routes. Ordinary Main stages production targets only;
actual pilot/body/ship follow unchanged full physical boarding and two-sortie
flight/strict own-home/OFFLINE/inside-stand/physical-exit/reboard/UI-Quit routes.
Each sortie exercises ordinary FIRE for 70 damage plus friendly/world/miss refusal.
All four physical crew sit/stand/reseat cycles and no-action cases remain.
Eleven actual Windows-PCK cases under pinned Linux Godot pass, including these
same complete contracts (crew Main 211.669s). Every Main actual primary is
clean_shutdown/clean/session_ended. Four fixed source views, fresh paired exports,
three strict startups, equal complete payload maps, existing package audit 9 and
eight published artifacts pass independent HIGH review.

Main remains 12/17 flyable craft in 12 berths. **The gunner cannon remains NOT FITTED**;
card 8, full moving cabin, damage/service/recovery/save/network/full-craft and all
36 parent outcomes remain open. Native Windows/GPU/device/audio/human/readability/
full-release gates stay NOT_RUN; CI remains disabled. No successor is assigned.

Original all-in window 18:52:40–20:22:40 UTC on 2026-11-16 includes mapping, code,
checks, package, review, integration/push/archive/cleanup. Production repairs
0/1; all actual earlier attempts/failures and costs are preserved.
Exact source bundle, frozen card, every raw source/PCK log/profile/view/package
record and review are retained in verified
`/srv/mudds-work/paradox-primary-20261116/records.tar.gz`; adjacent closeout records
actual elapsed cost and exact owned worktree/branch/process/scratch cleanup.

### Paradox local physical crew — card 6 DONE (local roles)

Accepted source **b2183752e67c951d072f3574cf533ca5c9962bd0**, merged by **26c5a35ac0f91039b74b9c9944b5acc6dfd54871**; paired checkpoint **b218375**.
Paradox now has its approved physical gunner and passenger chairs. The actual
normal-spawn Player walks the complete station/Titan/spur/hatch/ramp/bridge route,
then uses normal Interact to sit, stand at the supported aisle pose and reseat.
Two cycles per role pass before the same Player completes both original pilot
sorties, strict home landings, OFFLINE shutdowns, physical exits and reboarding.

Existing CrewSeatRoleAuthority and MovingInteriorFrame own the exact seat,
avatar, generation, metadata and body handoff. Distinct sealed pilot/gunner/
passenger records reject foreign, occupied, duplicate, mismatched and stale
requests. Crew input does not drive the ship or grant another pilot. The
passenger has no fitted action. At that local-role handoff, both weapons were
NOT FITTED; the pilot cannon delivery above supersedes its primary status. Gunner FIRE
cannot start propulsion or create a shot, damage, heat or cooldown. Its HUD names
the unfitted defensive cannon instead of an inherited siege lance.

A separate actual two-Player carrier fixture proves both bodies stay seated,
stand on supported poses, walk more than a metre, return and reseat while a
valid command producer moves and turns the real sealed craft. There are no
post-setup body/ship pose or velocity writes. This is fixture carry, not a remote
client, multiplayer capacity or full released moving-cabin journey qualification.
All adopted tuning, hull/ramp, berth, camera, pilot-eye and old eleven craft
contracts remain unchanged; new matching chair geometry stays within the cabin.

Thirteen exact clean-source gates pass, including the full crew-mode Main
journey (210.816 s), original default pilot, carrier, full Titan/Predator
Main and all original berth/foundation/access/routes. Nine actual Windows-PCK
cases under pinned Linux Godot pass, including full crew-mode Main
(203.417 s), default pilot, carrier and complete preserved cases. Every
Main path uses normal clean Quit and actual primary clean_shutdown/clean/
session_ended. Four source views include the actual new interior. Fresh paired
exports, three strict startups, equal complete payload maps, all nine existing
package audit checks and eight published artifacts pass independent HIGH review.

**Main remains 12/17 flyable craft in 12 physical berths.** Primary card 7,
gunner weapon card 8, full moving cabin, damage/service/recovery/save/network,
full craft and all 36 parent outcomes remain open. Native Windows/GPU/device/
audio/human/readability/full-release gates stay NOT_RUN; GitHub Actions stays
disabled. No successor is assigned here.

Original all-in window: 2026-11-16 17:40:55–19:10:55 UTC, including mapping,
implementation, checks, build, review, merge/push/archive and cleanup. Production
repairs used: 0/1. Source review corrected a case-sensitive HUD test
assertion before runtime; its original source/import/review record is retained.
The first packaged pilot run completed cleanly, but its wrapper refused two ignored
Python cache files created by the independent review during the manifest window.
The causal review command, exact added files and failed wrapper remain archived;
only those generated files were removed before the unchanged full nine-case retry.
The frozen card, every actual attempt/failure, exact source bundle, raw source/
PCK logs, profiles, views and package records are preserved in verified
`/srv/mudds-work/paradox-local-crew-20261116/records.tar.gz`; adjacent closeout
records actual cost and owned branch/worktree/process cleanup. Prior accepted
card 4's 76.45 minutes and archives remain separate prerequisite history.

### Paradox ordinary Main pilot — card 4 DONE, early pilot package delivered

Accepted source **976824fb3c62c07dfa536079f61b80f7abd6de18**, merged by **044f85a1788d4f3292d112d3018032c30f2a89f1**; paired checkpoint **976824f**.
Paradox is now the **twelfth flyable Main craft**, in its own occupied home berth.
The actual normal-spawn Player walks the complete existing station/Titan/spur
route, opens the stern hatch, walks the ramp and bridge, takes the physical helm,
flies, strictly lands at its own berth, waits for neutral OFFLINE shutdown, stands
inside, opens the interior hatch control and physically walks out. Fresh reboard
and a second complete sortie pass. All eleven earlier craft retain their poses,
leases, firing identities and settings.

The adopted 3.2 s startup, 8 m lift, handling, hull/ramp/camera and berth bounds
remain unchanged. Physical hull, helm and pilot eye stay aligned through turns;
solid exhaust remains visible OFFLINE with separate cosmetic glow. The actual
registry/HUD identifies the Cruiser candidate. **The primary is NOT FITTED**;
held/direct/generic firing cannot create offensive authority or effects. The
craft remains damageable. At that pilot-only handoff, gunner/passenger roles,
both weapons, full moving-cabin qualification and damage/service/recovery/save/
network journeys remained later cards; the local roles delivery above supersedes
that role status. This is an approved modern candidate, not historical reconstruction.

All eleven exact clean-source gates pass, including full new Main
(189.287 s), the complete existing Titan and Predator Main journeys,
whole berth, standalone foundation, both full access variants and preserved
berth/routes. Seven actual Windows-PCK cases under pinned Linux Godot pass,
including the full new Main (181.819 s), whole berth, foundation, both
access variants and complete Titan/Predator Main. All three Main journeys use
normal clean Quit and actual primary clean_shutdown/clean/session_ended.
Three fixed production views were inspected; fresh paired exports, three strict
startup checks, equal complete payload maps, all nine existing package audit predicates
and eight published artifacts pass independent HIGH review.

**Main is 12/17 implemented craft, with 12 physical berths; full craft acceptance
and all 36 parent outcomes remain open.** Native Windows/GPU/device/audio/human/
readability/full-release gates remain NOT_RUN. GitHub Actions remains disabled.
Earlier empty-berth and parked references below describe their dated handoff.

Initial C1 Main testing copied a z20 crossover from the larger standalone floor
into the production stern rail. A query confirmed the capsule/rail contact and
the existing safe SternApron marker at z19. The four-point test caller correction
changes no production code, tolerance or original journey endpoint; every source
gate was rerun on C2. The failed run and actual diagnostic remain archived.

Original all-in window: 2026-11-16 16:23:36–17:53:36 UTC, including mapping,
implementation, checks, build, review, merge/push/archive and cleanup. Substantive
repairs used: 0/1. The original frozen card, every actual
attempt/failure, exact source bundle, source/PCK raw logs, profiles, views and
release records are retained in verified
`/srv/mudds-work/paradox-main-20261116/records.tar.gz`; adjacent closeout records
actual elapsed cost and owned branch/worktree/process cleanup. Prior card 3's
106.75 minutes and archives remain separate accepted prerequisite history.
At that pilot-only handoff, local roles card 6 remained open; the current delivery above supersedes that state.

### SOLO-AURORA ordinary access/outbound — PASS, outbound capability only

Accepted source **455c15c9f5c7813ca0c20f574c0fb2bac30aa586**, integrated by
**8ff44c0939e8d00e810752194689d615fd4caf50**; paired checkpoint **455c15c**.
The ordinary OS-input route now keeps Halyard level until its aft hull clears
both the actual dock apron and Upper Operations collision geometry, then uses
the original climb. No world/physics/default-provider change supplied the route.

Full packaged Boot/access/boarding/destination/cruise/strict Aurora landing/
OFFLINE/exterior walking/normal HUD Quit passes: **12,011,130.831772m**,1163
rebases,47462 consecutive observations, maximum ship/Player steps333.331435/
333.332412m (<335),staging0. Climb706/1800ticks,alignment219/900,outward44444/
48000,corridor4723/12000,landing32.883333s/60 all retain the original limits.
Actual same controlled capsule walks20supported ticks/1.293092m after normal
exterior exit. OS0,rawdiagnostics0; actual primarygen15/backup14 both retain
crashclean/safeclean_shutdown. Inputs and owned game/Xvfb/helper are reaped.
Independent HIGH full-raw/source review GO; full323native/9package Python,
compiler/whole CLI privacy, paired exports/strictstartup3/equal1575maps/reviewed
payload delta and all9package predicates pass. Seven published artifacts match
the audited bytes. These are Linux/Xvfb/XTest/Dummy results, not native Windows
or GPU/device/audio/human qualification.

Renewed allowance **1/2 used**; prior131.341minutes and every earlier failure
remain retained. Current source/raw/release records and closure cost are at
`/srv/mudds-work/aurora-outbound-20261116/`; prior Nov6/Nov15 archives remain.
Main11/17 is unchanged. **Surface survey, reward/save, complete physical return
and full SOLO-AURORA remain OPEN.** No automatic successor is selected. The
selected window and dated failed-attempt records below describe their earlier
state; their failures are not reclassified as passes.

**Selected renewal 2026-11-16 13:46:38→15:16:38UTC,90minutes ALL-IN.**
Same contract and archived b7371e0db lineage; owner reset grants0/2 corrections,
with all prior131.341minutes/source/failures retained. One bounded implementer
owns the existing native runner/tests/passive observer; root owns full release
and integration; one independent HIGH reviewer checks source and final raw.
The correction binds level departure to actual enabled UpperOperations collision
bounds as well as the apron and actual aft extent, then the original climb.
No world/physics/input-provider change or dropped acceptance case is selected.
Full existing source/privacy, paired exports/startup3/maps, one complete ordinary
Aurora journey, audit9/checkpoint/merge/push/archive/owned cleanup remain required.
Original1800climb/900alignment/>500m departure and2700/2760 route/member caps
are unchanged. First failure stops dependent gates; causal corrections use the
remaining renewed allowance and same deadline. Full task card and current raw:
`/srv/mudds-work/aurora-outbound-20261116/`. Earlier stops follow as history.

**Latest continuation stop, 2026-11-15: b7371e0dbb9bdbc360882e1ffc98e89f1e29b3dc
is unaccepted and unmerged.** The approved additional correction keeps ordinary
W and home attitude until actual aft geometry clears the apron, then pitches;
no world/physics change. Full323 native Python/9 package, compiler/CLI privacy,
paired exports/startup3/equal1575maps pass. The full native run fails95.800s at
same1800-tick climb gate: entry2298,trigger4099,1801ticks, maximum38.327007m
instead of>500m. Passive readbacks directly identify AftBayDeckCollision against
UpperOperations/SolidBatch02/Collision01 at(37.63,5.70,23.11),depth.630349m,
normal(0,.598235,.801321),zero travel. Apron-only clearance was insufficient;
the same aft sweep catches the forward roof. Rawdiagnostics0/all4cleanuptrue.
No full outbound pass, retry, package finalizer/audit, publication or runtime merge.

The earlier exact-pose staged probe confirms apron/rung/slab intersections and
raised-pose clearance; its first invalid body-removal probe is retained as invalid.
An observation-only replay cleared the original apron without contact and was
stopped before acceptance; this never counted as a fix. Both native failures,
all diagnostic source/raw/packages and prior records remain in the verified
continuation archive; only archive/closeout remain after owned cleanup.

Same original finishing deadline12:51:33UTC and all cumulative cost remain.
Both substantive corrections are now used2/2. Further guidance changes require
explicit owner authorization; no automatic successor, clock reset, narrowed
route or threshold change. The concrete remaining correction is to include
UpperOperations in the physical clearance condition, followed by every original
source/package/journey/checkpoint/integration gate. Latest accepted build remains
cc38736; Main11/17 and full survey/reward/save/return/native/hardware gates unchanged.

**Owner-authorized continuation, 2026-11-15 11:51:33→12:51:33 UTC.**
Resume the same archived candidate4e9ec1de2 for one 60-minute finishing window.
Owner additionally approved contact diagnosis and ONE additional substantive
correction on2026-11-15 at12:03:55UTC after the departure failure below. The
same12:51:33UTC deadline and full original cases remain; allowance is now1/2
used before the cause-specific repair. First failed continuation remains archived.
All original cases,2700/2760s route caps, tighter member limits, earlier failures
and95.817minutes spent remain attached. Substantive repair allowance stays1/1
used; this approval extends time, not scope or the repair allowance. Root owns
restoration, unchanged full packaged run, release/integration/cleanup; one HIGH
reviewer checks the original contract and final result. Existing five-file
ownership and all cases in the retained frozen card remain binding. No other
parked task is reopened. Acceptance still requires full arrival/landing/supported
surface walking/normal Quit, original source/package gates, reviewed audit,
merge/push and owned cleanup; first unexpected failure stops dependent gates.
Current continuation record: `/srv/mudds-work/aurora-outbound-resume-20261115/`.
**Continuation result: first-failure stop, unmerged.** Fresh unchanged-source
322 native Python/9 package checks, import/direct observer/loader, full CLI
privacy, paired exports and all three strict startups pass; complete1575-entry
maps match, with only the two intended scripts and typed node_ids metadata.
The complete native route stops91.958s after launch at its original climb cap:
entryframe2282, triggering observation4083 (1801ticks against1800), maximum
actual departure4.522889m against required>500m. Ordinary thrust, ONLINE engine,
default sampler and released home lease are observed. Initial authored lift
works; position remains near home after pitching despite increasing velocity.
Exact contact collider/normal is absent; obstruction is plausible, not proven.
Independent review NO-GO: no routine assertion/caller correction is established.
Raw diagnostics0; inputs/game/Xvfb/helper cleanup all pass. No blind retry,
weakened threshold, extra repair, package finalization, runtime merge or checkpoint
publication. Repair1/1 remains used. Closure cost and archive are recorded in the
adjacent continuation closeout. Reopening needs exact physical contact cause
and explicit authorization for an additional substantive correction, retaining
both windows, all failures and complete original acceptance. The earlier
parked result follows unchanged.

Unmerged candidate **4e9ec1de22dd16c55077b15203646c653eb4280b** adds the explicit ordinary Aurora driver/observer,
private CLI admission and regression checks. Source review GO;322 native Python
and9 package tests, import/direct observer/loader/whole CLI privacy, paired safe
exports, three strict startups and reviewed equal1575-entry maps pass. No
checkpoint is published and none of this candidate is merged into Main.

First candidatea2de33aa7 stops24.464s before input on optional absent metadata;
actual source operands also correct authored-versus-settled spawn and Halyard8°
look normalization. Candidate0097d192b physically walks/boards/selects/departs and
travels1141rebases, then rejects valid initial approachgeneration0. Producer
starts0/arm retains0/retire increments; binding accepts>=0. No gameplay defect
is established. Full origin-registry dumps also produce6.527GB logs and unbounded
whole-file replay/diagnostic processing; postfailure scan is manually reaped.
All original raw bytes are losslessly gzip/hash verified and retained.

Final candidate4e9ec1de2 accepts exact current generation0 binding, projects
only required receipt scalars and streams every original raw line/check. It
reaches fresh Boot,actual idle-convoy UI/full Halyard walk/boarding/90neutral/
departure/destination UI and continuous unstaged travel. At task-budget stop,
frame26989,outbound orbit_ticks23687,
703rebases. **Arrival, surface exit/walk,
normal Quit and full outbound PASS remain unperformed.** No limit or physical
predicate was removed; no survey/reward/full return is claimed.

Original14:38→16:08UTC90minute ALL-IN clock and1/1 substantive pipeline IO repair
retained, including both prior stops and final partial trial. Remaining distance
and cleanup cannot fit the original window. Owner extension to16:30 was requested
but unanswered before stopping; no approval inferred and no clock reset. Native
execution stopped16:05:11; archive/ref/worktree cleanup finished16:08:52.364,
already52.364s past the original deadline. This overrun and final verification
cost remain recorded in the adjacent closeout rather than claimed within budget. Reopen
only after explicit owner reprioritization retaining all source/failures/cost and
passing the complete original2700/2760 route plus tighter members/checkpoint/
audit/review/cleanup. No unchanged retry or successor is selected automatically.

Verified source bundle, exact rejected/partial ELF packages, all raw/source/
privacy/build/map data and task-budget snapshot are retained in
`/srv/mudds-work/aurora-outbound-20261106/records.tar.gz`; adjacent closeout records
actual cost and exact owned ref/worktree/process cleanup. Latest accepted
checkpoint **cc38736**,Main11/17 and all earlier eight PARKED records remain
unchanged. NativeWindows/GPU/device/audio/human/fullworld/final gates stay open.

### Predator local guard/detainee chairs and consent — card6 PARKED, unaccepted

Unmerged clean candidate **6f1fb71aac5273130bf81b1e01fa7edba2e302c0** extends
accepted0ef216d65/cc38736 with physical GUARD/DETAINEE chairs, the approved open
partition passage, explicit voluntary Interact consent, FIRE/Interact withdrawal,
blocked-stand protection and ordinary on-foot cleanup. No cell sealing, travelling
occupants, network or full-craft claim. **None of this candidate is in Main.**

Eight focused source cases and full original Titan Main passed. Full extended
Predator Main retains ordinary local-chair routes and both original complete
sorties. Three staged production geometry views, paired safe exports, three
strict startup checks and equal1577-entry maps/reviewed payload delta passed.
The actual Windows PCK under Linux passed full Predator Main, occupied berth,
foundation and both access profiles. Original cases/limits/guards were retained.

Release stopped at the final Titan PCK clean-Quit gate. Gameplay exited0 with
one success marker, no raw diagnostics, locker4/ship0 and clean_shutdown/clean,
but its saved diagnostic ring ended at sequence3/tick5082/84.69999999999648s,
**control_source_changed instead of required session_ended**. Saved generations
55–59 confirm missing terminal persistence, not an event appended after closure.
Existing GameFlow3427–3472 can close the marker while diagnostic persistence
fails; HUD25073–25077 quits regardless. The actual rejection is not in the first
run's log, and no cause in the Predator changes has been demonstrated.

A bounded2026-11-18 readiness check confirms save fix213a2d8 used the different
Paradox gunner primary (ring tick5090/84.8333333333298), not this Predator failure
(tick5082/84.69999999999648). Shared writer applicability does not recover the
missing original rejected write/status. That causal reopening condition remains;
no Predator replay, restoration or new branch was selected.

One separate full read-only diagnostic replay passed155.632s and showed normal
observation_persisted/clean close. That does not resolve the original155.069s
failure. A cloned-ring restore/append also passed. No assertion was weakened and
no retry was accepted as proof of a fix. Final package audit/publication/merge
were not run. Latest accepted checkpoint remains **cc38736**, Main11/17 craft
and11 berths. Existing native/hardware/human/full-craft gates remain open.

Original **13:36→14:51UTC,75minutes ALL-IN**, two-substantive-repair limit
(**0 used**) and all failures/cost remain attached to this card. Remaining time
cannot cover an underlying source fix and the full original same-source suite,
fresh exports/PCK and closure. Do not rename, shorten or restart it automatically.
Reopen only after explicit owner reprioritization: capture the exact rejected
runtime diagnostic write, repair its cause, then pass all original gates. No
parked predecessor or Salyut/trio source is included and no next task is selected.

Verified source bundle, exact rejected EXE/profile, original raw cases, separate
diagnostic replay and build/metadata records are retained in
`/srv/mudds-work/predator-local-seats-20261106/records.tar.gz`; adjacent closeout
records actual cumulative cost and exact owned branch/worktree/process cleanup.

### Predator physical presentation alignment — ART-FINDINGS DONE (scoped graphics checkpoint)

Source **cc387367b**, merged/pushed via **424297cf2**, keeps Predator's physical hull,
helm and cockpit eye aligned with its collision frame through actual turns.
Both solid exhaust panels remain visible OFFLINE. Separate nonphysical glow
overlays follow existing engine state, and the authored4-degree cosmetic bank
acts only on the presentation root. Existing hull hide/restore ownership is
forwarded to the separated physical visuals. No roles or moving cabin are added.

Seven complete clean-source cases pass: foundation90s, both access180s profiles,
occupied berth240s, definitions120s, registry180s and ordinary Predator Main600s
ALONE. Five source-isolated actual Windows PCK cases repeat full foundation,
identity/transformed access, occupied berth and ordinary Main at original limits.
Main retains both complete sorties, physical exit/reboard and normal clean Quit
(clean_shutdown/clean/session_ended) in source and PCK. Every case exits0 with
one exact marker/raw0 and source/cache/head/worktree guards. Actual controller
startup, turns and shutdown assert solid mesh/collider and physical helm/eye
agreement without pose, velocity or clock overrides; original cases are retained.

Three inspected private Xvfb/x11/GLES/Dummy views offline-exhaust, online-bank
and cockpit-eye use the actual production prefab and inherited3.8s startup/yaw
fixture with staged ambient/sun lighting. Production lighting,
native GPU, device/audio and human readability remain NOT_RUN/unqualified.
Fresh paired checkpoint **cc38736** passes three strict startup checks, equal
complete payload maps, reviewed one-production-file delta and all nine existing
package predicates. Eight artifacts include the Windows EXE/ZIP/notes/alignment
preview and paired Linux executable/archive/export result/notes.

**Main remains11/17 flyable craft and11 physical berths.** This scoped graphics
repair is a prerequisite to local chairs; card6 remains unstarted. Moving cabin,
guard/detainee/cell detention, networking, full damage/service/recovery/save,
whole Main re-entry and full craft/release qualification remain pending. All historical
parked attempts stay closed; no Salyut fix or trio source is included.
Original12:45→13:45UTC60minute all-in budget and two-production-repair allowance
(1 used) retained. Source bundle, baseline/compiler,
all7source/5PCK raw cases,8supervisor statuses, views and export/map/audit records
are retained in verified `/srv/mudds-work/predator-render-alignment-20261106/records.tar.gz`;
adjacent closeout records publication and exact process/ref/worktree cleanup.
No retry or next assignment is selected.

### Dynamic/Utopia/Salyut foundation batch — cards1 PASS

Accepted source **04a0de13cb607de025d2830ebfe23923d5c69e0a**, merged by
**37cd5d25f013a51e41a946dcd32116f96b24cbbd**; checkpoint **04a0de1**.
This closes BUILD-SPLIT-DYNAMIC/card1, BUILD-SPLIT-UTOPIA/card1 and
BUILD-SPLIT-SALYUT/card1 in their complete original standalone scopes.

All48 adopted resource values, seventeen actual profiles/registered-six policy,
editable exact collision/render hulls and stable physical helm/eye frames pass.
Footprints: Dynamic9×10×3.6m/22sections, Utopia9×17×4.8m/13sections,
Salyut8×14×4.5m/18sections. Actual2.1/3.45/2.9s startup, thrust/turn/brake,
neutral OFFLINE and a second usable cycle pass; Dynamic/Utopia retain one centre
pulse origin, Salyut remains unarmed with no shots/heat/cooldown/emitter. Salyut
solid drive panels now remain visible and collidable OFFLINE without changing
geometry/materials/profile. These are labelled modern foundations, not historical
model authentication or combat-damage qualification.

All seven source cases and all three source-isolated Windows-PCK foundations
pass, along with full ordinary Predator Main source169.297s and PCK162.438s
(two sorties/normal Exit/actual clean primary/session_ended). Original90/120/
180/300/600s caps and every fixture case/comparator remain. Exact markers1,
rawdiagnostics0, source/cache/head/worktree guards pass. Seven staged exterior/
eye/preview images inspected; paired exports/three strict startups/complete1593
entry equalmaps/reviewed18newpaths and all9package predicates pass. Eight
published artifacts match their audited bytes. Independent HIGH review GO.

Renewed repairs used: Dynamic0/1,Utopia0/1,Salyut1/1. Prior33.878minutes and all
failed source/raw remain retained. Current release/archive/closure cost:
`/srv/mudds-work/fleet-foundations-renewal-20261116/`.
**Main remains11/17.** Physical access, own berths, normal Main pilot journeys,
passengers/cargo/functions, lifecycle/network and complete craft qualification
remain later cards; nativeWindows/GPU/device/audio/human remainNOT_RUN. No
automatic successor is selected. Dated selection and previous stop below remain
history of those earlier candidates, not a reclassification of failed snapshots.

**Owner-reset renewal2026-11-16 14:33:05→16:03:05UTC,90minutes ALL-IN.**
Same BUILD-SPLIT-DYNAMIC/UTOPIA/SALYUT card1 contracts; archiveda0446136e restored
on accepted main75fd90059/Aurora455c15c. All prior33.878minutes/source/failures
remain preserved. Renewed allowance0/1 per craft; Salyut nowuses1/1 to remove
solid drive-panel registration from the engine-glow array, keeping exact meshes/
collision/materials/approvedvalues. Dynamic/Utopia use0/1. One MEDIUM implementer
owns only that Salyut change; root owns integration/release, one HIGH reviewer
checks source and actual results. Candidate04a0de13cb607de025d2830ebfe23923d5c69e0a.
Original complete fixture remains byte-identical: allthree source90s, definitions
120s,registry180s,switching300s,full ordinary PredatorMain600s ALONE; six inspected
exterior/eye images+preview; freshpairedexports/startup3/equalmaps/revieweddelta;
actualWindowsPCK allthree90s andfullPredatorMain600s ALONE; audit9/eightpublished
artifacts/merge/push/verifiedarchive/ownedcleanup. No old case/limit/tolerance is
removed. Main remains11/17 until later access/berth/Main cards pass. Fresh
records/card: `/srv/mudds-work/fleet-foundations-renewal-20261116/`. Older stop
below describes the historical candidate, not current acceptance.

Combined unmerged candidate **a0446136e** retains the three new original craft
scenes/controllers and the shared runtime fixture. Dynamic and Utopia each pass
the complete standalone fixture at clean96ceb4be3: exact adopted values, all17
actual numeric profiles/registered-six policy, actual geometry/entry/eye,
real startup/flight/turn/brake/OFFLINE and second flight, one center fire origin
and cooldown, stable physical mesh/helm/eye through actual turns. They have not
passed the complete combined release card and are not merged or Main-registered.
Main remains11/17; latest playable checkpoint stays16a6361.

Salyut stops the combined sequence. Actual OFFLINE startup shows PortDriveCore
and StarboardDriveCore **visible=false, collidable=true**: the script registers
solid engine panels in HeroShip's cosmetic glow visibility array. Proposed
one-line removal is retained for owner review; it has NOT been applied. Salyut's
ONE substantive allowance was already used correcting cosmetic bank moving solid
meshes/physical helm frames. Dynamic's bank fix likewise uses1/1; Utopia uses0/1.
Additional Salyut repair requires explicit owner reprioritization and a renewed
bounded allowance, retaining cumulative original cost and every original case.
No automatic continuation, renaming or smaller subset reopens this candidate.

Two caller errors were measured and corrected without relaxing comparators:
world inverse roundtrip at179m produced15micrometre local-pose error while the
actual hierarchy was exact; cached Mesh.get_faces vertices differed61.807micrometres
while actual render-buffer vertices matched collision EXACTLY. Fixture now reads
physical hierarchy/render buffers and explicitly requires visible solid meshes.
Corrected final fixture sourcea0446136e is retained, not claimed runtime-validated.
Earlier runner directory collision was corrected and original worktree restored;
all attempts and exact operands remain retained.

Remaining source definitions/registry/physical-switching/full ordinary Predator
Main, captures, exports/startup3, actual PCK fixtures/Main, audit9 and publication
are NOT_RUN for this candidate. No unaccepted runtime is merged and no new
checkpoint published. Original12:10→12:55UTC45minute all-in budget, frozen cases,
source histories, proposed patch and failure records are retained in verified
`/srv/mudds-work/fleet-foundations-20261106/records.tar.gz`; adjacent closeout
records actual cost and exact process/ref/worktree/scratch cleanup. Owner question
for one further Salyut repair remains unanswered at closure. Full craft/access/
berth/function/lifecycle/network and native/human gates stay open/NOT_RUN.

### Predator ordinary Main pilot loop — build card4 DONE (first live pilot checkpoint)

Source **16a6361a4**, merged/pushed via **0c5bb67b8**, adds the eleventh usable Main
craft at its own reachable `predator_home_berth`. Main uses the authored production
pilot-fitout prefab extending the accepted standalone base: one actual physical
pilot chair and boarding area, with the real capsule, eye and aisle clear. The
same actual normal-spawn Player walks the complete accepted station/spur/ramp/aisle
route, operates the real stern hatch and claims the exact supported physical helm.
Normal controls run the inherited3.8s spool, launch and fly. Candidate identity,
Detention transport role and UNARMED cockpit/readiness feedback remain correct.

Two complete ordinary sorties each return to exact strict own home, release
controls to automatic shutdown/OFFLINE, stand through normal generation-fenced
Player disembarkation at supported inside(1,1,-5.5), then physically walk to the
stern control, open, walk out and seal. Physical reboard and a second usable sortie
are demonstrated with the same body. Full normal walking body restoration and
support/head/capsule/continuity checks pass. Through-wall/outside-helm claims and
unsafe/active/airborne exit refuse; no moving frame/cabin authority is added.
Predator has no offensive source ID, weapon profile or outgoing projectile/damage
from FIRE, including direct generic callback refusal, while existing lifecycle
damageability remains. All16 approved fields/all14 compared definitions and all
old10 craft poses/leases remain unchanged. The dynamic console lists11 unique craft.

Nine exact-clean-source cases pass: ordinary Predator Main600s ALONE, foundation90s,
access identity/transformed180s each, occupied berth240s, definitions120s,
registry180s, full Titan berth240s and physical switching300s. Full original Titan
Main300s ALONE retains all cases with livecount11 only. Actual Windows PCK repeats
the same complete Predator Main600s ALONE, full Titan Main300s ALONE, berth240s,
foundation90s and both access180s profiles; adapters only inline excluded same-commit
route/old-transform constants and add source-isolation guards. Both Main source/PCK
journeys finish normal clean Quit with clean_shutdown/clean/session_ended state.
Every case has exit0/one marker/raw0 and original source/cache/head/worktree guards.

Three private Dummy-audio views production-fitout/berth-ready/cockpit-eye are
inspected using the retained staged ambient/sun profile with world local lights
disabled. Production lighting, target-GPU and human readability stay unqualified.
Fresh paired checkpoint **16a6361** passes strict startup3, complete equal
Windows/Linux maps and all nine existing package predicates. Eight artifacts include
EXE/ZIP/notes/pilot preview and paired Linux executable/archive/export result/notes.
This early package satisfies the scoped card5 pipeline without full-release credit.

**Main now11/17 flyable craft and11 physical berths.** Card4 first pilot checkpoint
is delivered. Cards6+ moving cabin, guard/detainee/cell detention, networking,
full damage/service/recovery/save and full-craft qualification remain pending.
Whole Main re-entry is not qualified by this card. Native Windows/GPU/device/audio/
readability/human/capacity/world/full-release gates remain OPEN/NOT_RUN. All four
parked attempts remain closed; no failed source/retry or next assignment is selected.
Original11:07:00→12:22:00UTC75minute all-in budget, clean base1fabe6388 and TWO-
production-repair limit (0 used), source bundle, all9source/5PCK
Predator checks plus full Titan Main source/PCK,10statuses, views and package records
are retained in verified `/srv/mudds-work/predator-main-20261106/records.tar.gz`;
adjacent closeout records publication and exact process/ref/worktree cleanup.

### Predator own reachable home berth — build card3 DONE (infrastructure scope)

Source **3bd0c0619**, merged/pushed via **c93cc9e05**, adds the unique compatible
`predator_home_berth`, signed13x26m deck and2.8m supported spur at world
(39,-.02,-30),yaw0. The independent StarboardBerthNode branch changes no
Titan/Paradox connector rails. The same actual normal-spawn Main Player walks the
cabinet-avoiding existing route to the new spur/deck and normal-range fixture hatch,
opens/seals through the existing API, and physically returns. Every completed
movement tick retains support, capsule/head clearance and continuity; no actor staging.
The candidate is initially placed solely as a geometry/control fixture, without
Main registration or production craft claim. Production infrastructure is unoccupied.

Exact shared strict-volume centre(0,2.5,1.5),half(5.5,4,11.5) contains the entire
closed/deployed hull. DefaultZERO preserves every legacy berth; invalid centres
fail closed and transformed point/full-hull containment is covered. Parked root,
assist capture defaults and departure semantics remain unchanged. Complete actual
hull/access shapes, full5m departure/inverse landing sweeps, forward approach lane,
stern headroom and actual chase-camera clearance pass against live Main neighbours.
Wrong-tag/foreign/occupied/duplicate/stale leases refuse atomically; legitimate
reserve/occupy/release/reuse passes. All old10 berth poses and leases are conserved.
Graph now has9 modules/endpoints/slots and57 route markers, new supported edge1.5m.

Seven focused source checks pass: berth240s, unchanged foundation90s, complete
access identity/transformed180s each, definitions120s, registry180s and full
Titan berth240s with legitimate roster changes only. Complete ordinary Titan Main
source and actual Windows PCK loops pass separately ALONE at300s with clean Quit.
Actual Windows PCK repeats exact new berth240s (only same-commit old-transform
constant inlining and isolation guard), unchanged foundation90s and both full
access180s profiles using the same guard-only access adapter. Every case has
exit0/exactlyone marker/raw0 and source/cache/head/worktree guards.
Three private Dummy-audio views berth-approach/berth-closed/berth-open are inspected.
Fresh paired checkpoint **3bd0c06** passes strict startup3, complete equal
Windows/Linux maps and all nine existing package predicates. Eight artifacts include
EXE/ZIP/notes/berth preview and paired Linux executable/archive/export result/notes.

**Main remains10/17 flyable craft; physical berths are now11. Predator is not
registered/selectable in Main.** Card3 own reachable home infrastructure is delivered;
card4 Main integration is pending. Pilot claims, moving cabin, guard/detainee/cell
and detention, damage/service/recovery/save/network and full journeys remain open.
No pilot/role/detention/three-player capacity credit is granted. Native Windows/GPU/
device/audio/readability/human/full-release gates remain NOT_RUN/unqualified.
All earlier parked attempts remain closed with original failures and allowances.
Original10:13:09→11:13:09UTC all-in budget, clean base2320bb7e9 and TWO-production-
repair limit (0 used), source bundle, all7source/4PCK raw
checks and9statuses, views and package records are retained in verified
`/srv/mudds-work/predator-berth-20261106/records.tar.gz`; adjacent closeout records
publication and owned process/ref/worktree cleanup. No next assignment selected.

### Predator continuous stern access — build card2 DONE (standalone landed scope)

Source **b803cd377**, merged/pushed via **d8620b1d7**, adds continuous physical stern
access to accepted foundation53201f8e09dc8b94ce3f22b776c7e30906c57267. The same actual
Player walks apron→reachable physical stern control→real Interact→deployed ramp
and bridge→full starboard aisle→exact helm stand(1,1,-5.5), returns and seals,
twice at identity and elevated35degree yaw. Every completed Player walking/motion
physics tick is observed for support, actual capsule/head clearance and continuity.
Closed crossing and unsupported/moving/active/airborne exterior opening refuse;
open or moving access blocks manual/automatic start and throttle. Original
closed9x16x5m hull/pods/secure-wall/window, floor1, aisle and anchors are retained;
ramp x[-.2,2.2],z7..11,surfacey1→0 stays within deployedz11 through complete motion.
Actual visible/collision geometry agrees without overlapping interiors.

Five focused source checks cover full default Predator foundation, full access
identity and transformed cases, definition/berth and boarding-area. Foundation
retains all16fields/all14profiles/registered6, inherited3.8s startup and UNARMED.
Full ordinary Titan Main source and actual Windows PCK loops pass separately ALONE
with original300s limits and clean Quit. The source-isolated actual Windows PCK
also passes unchanged foundation90s and BOTH full access180s profiles, using one
exact committed external access test plus isolation guard only. Three fixed views
closed-aft, open-stern and cockpit-eye are inspected privately with Dummy audio.
Fresh paired checkpoint **b803cd3** passes strict startup3 and all nine package
predicates with complete matching Win/Linux payload maps. Eight published artifacts
include EXE/ZIP/notes/access preview and paired Linux executable/archive/export
result/notes. VM/Linux-PCK evidence does not qualify native Windows/GPU performance.

**Predator remains standalone, not registered/selectable in Main; Main10/17 and
10physical berths are unchanged.** Continuous landed physical access is delivered.
Card3 own home berth, pilot seat claims, moving cabin, guard/detainee/cell/detention,
production integration, damage/service/recovery/save/network and full journeys
remain open. No seated claim or three-player capacity is established.
Native Windows/GPU/device/audio/readability/human/full-release gates remain open.
Katana access bf5834b22, Paradox berth9d124e5cd, Vortex access1416c9ece and Titan
remote867565997 remain parked/unmerged with their original failures and allowances.
Original09:37:37→10:37:37UTC all-in budget, clean base5684b3ef4, frozen card and
one-production-repair allowance (0 used), source bundle,
raw source/PCK checks/cache guards/views and package records are retained in verified
`/srv/mudds-work/predator-access-20261106/records.tar.gz`; adjacent closeout records
publication and owned process/ref/worktree cleanup. No next assignment is selected.

### Predator standalone hull and pilot — build card1 DONE (foundation scope)

Source **53201f8e0**, merged/pushed via **2140a1a22**, adds the approved original Predator
provisional definition, editable chamfered cabin/twin side pods/port observation
window and separate matched convex collision within the closed9x16x5m envelope.
Cabin floor y1, room/aisle/corridor reservations and pilot anchor(0,1.45,-5.5)
are preserved. All16 approved fields are applied to the actual HeroShip, including
3.8s manual and automatic-demand startup. Actual commands produce flight,
rotation, braking/arrest, neutral OFFLINE/audio retirement and a second usable
start. FIRE/direct-fire paths are unarmed: readable UNARMED, no projectile,
muzzle or charge emitter. This original modern hull is not authenticated history.

Five focused checks cover Predator, unchanged Katana and Paradox foundations,
definition/berth and boarding-area. All14 combined profiles retain14-axis
separation/non-dominance/sibling signatures; registered-six is unchanged.
The full ordinary Titan Main source loop passes serially with clean Quit.
Three fixed source views closed-aft, port-cabin and cockpit-eye were inspected
under isolated display/Dummy audio. Fresh paired checkpoint **53201f8** passes
strict startup3 and all nine package predicates with complete matching payload
maps. Actual Windows PCK under pinned Linux Godot separately passes the exact
committed Predator fixture plus isolation guard and the full ordinary Main loop
from source-isolated directories. Eight published artifacts include the EXE,
Windows ZIP/notes/preview and paired Linux executable/archive/export-result/notes.

**Predator is standalone content and is not registered/selectable in Main.
Main remains10/17 and10 physical berths.** Continuous physical access, own berth,
production integration, guard/detainee roles, consent/cell function, networking,
damage/service/recovery/save and full ordinary craft journeys remain open.
Room geometry and standalone pilot flight do not prove detention or capacity.
Native Windows/GPU/device/audio/readability/human/full-release gates remain open.
All four parked attempts—Katana access bf5834b22, Paradox berth9d124e5cd,
Vortex access1416c9ece and Titan remote867565997—remain archived/unmerged with
original failures and allowances. No retry or next assignment is selected.
Original09:13:23→09:58:23UTC all-in budget, clean base9cba1a85e, frozen card,
source bundle, raw checks/source-cache guards/views and package records are
retained in verified `/srv/mudds-work/predator-foundation-20261106/records.tar.gz`;
adjacent closeout records actual publication and owned process/ref/worktree cleanup.

### Katana physical port access and pilot claim — build card2 PARKED (historical first attempt)

This dated failed attempt is preserved unchanged below. The accepted full renewal
is recorded at [Katana access delivered](#katana-access-delivered); its current
source/checkpoint supersede this historical PARKED status.

Goal / contract: approved Katana card2 in docs/design/KATANA_IMPLEMENTATION_PROPOSAL.md. Foundation b0f97baf1 is accepted. Paradox berth, Vortex access and Titan remote remain parked; pending reprioritization is unchanged. This is candidate-only access, not Main integration or a travelling cabin.
Result: the same real Player walks supported apron → port control → ramp/recess → helm approach, claims the single pilot through existing ShipBoardingArea/Player APIs, safely releases to the supported stand pose, walks outside, seals and repeats. Sealed crossing and unsafe launch/access/exit refuse. No jump, through-hull shortcut or free-standing flight/cargo/crew capability.
Candidate / start: clean4936877ea; one initial ship/apron/actualPlayer/command-source placement per process. Identity and elevated35degree-yaw profiles run separately. Initial Player local(-8,0,0), safe control approach(-6.6,0,1.6), return apron(-8,0,0), exact stand/boarding pose(-.9,.6,0). Pilot anchor(0,.55,-1), eye(0,2.31,-1.25) and identity root DockingReceiver unchanged. Complete walk/claim/release/return/seal repeats twice on both profiles.
Owner / files: one high implementer owns only scripts/ships/katana_fighter.gd, scenes/ships/katana_fighter.tscn, existing tests/katana_fighter_journey_test.gd and UID. All16 resource values/provenance/tags fixed. Independent high reviewer covers moving geometry and pilot/exit composition. Root owns docs, gates, release, merge/push/archive/cleanup. No shared HeroShip/GameFlow/Player/registry/world/weapon/cargo/role-framework edits. Existing public APIs suffice; a discovered shared gap stops for concrete scope reconciliation.
Fixed geometry: closed11x12x3.8m, x±5.5,z±6,y0..3.8; deployed x-6..5.5,z±6,y0..5.8. Actual ramp2.2m wide,z±1.1,x-6..-1.5, risingy0..0.6. Opening atx-1.5 at least2x2.3m. Recess x±1.5,z-2..2.5,floor.6, with at least1.2m beside the chair. Retain original tub/blunt nose/aft outriggers. Reachable existing hatch control fits closed bounds and 2.5m reach from safe approach outside the sweep. Visible hull/ramp/canopy/furniture agrees with actual physical shape/poses through inherited motion; all fractions bounded, no hidden unsupported floor/full-room collider/sweep inflation. Measure the whole trajectory and critical fractions before freeze, then observe actual animated poses; fix geometry rather than reach/masks/gravity.
Claim/exit scope: real Player Interact operates discovered/reachable hatch. Only at the physically reached helm approach does a standalone coordinator compose existing ShipBoardingArea.try_reserve(actualPlayer) and Player.begin_boarding(entry,actualAnchor,normalDuration,ship). Existing normal seating animation is allowed; no direct actor pose/velocity/state changes replace it. This fixture composition does not qualify Main. Boarding completion binds the actual command source/piloted state and normal coordinator sealing; only the reserved seated pilot drives. Release requires landed/supported/OFFLINE, normal Input edge and existing Player.begin_disembark(exactStandPose,normalDuration,ship), normal collision/control restoration and reservation retirement. No positive direct door opening replaces on-foot hatch Interact; seated coordinator sealing/release opening are the normal seat handoff. Foreign/duplicate/stale reservations cannot steal. No airborne stand/free cabin. Record actual seated camera/anchor/current claim and every walking tick; legitimate Player-owned boarding/seated/disembark collision changes are allowed, while walking mask/layer/gravity/full capsule restore unchanged. No invented pilot authority owner or test-only success.
Cases: closed real-capsule crossing refusal and return; port Interact open, continuous supported ramp/recess walk to stand pose, real Input pilot claim, sealed2.3s start/neutral OFFLINE, safe normal release, continuous walk out and seal; repeat twice. Every ON_FOOT tick has adjacent completed-Player audit, continuity<.2m, support and actual capsule/head clearance. Query-only contact skin .005radius/.01height is allowed; never change actor shape. Negative foreign/duplicate/stale claim, open/moving start/throttle, unsupported/active opening and airborne exit refuse. After positive cycles, a final real-command airborne/OFFLINE attempt may test no-free-cabin refusal, then cleanup; no pose reset. Same full transformed case. Preserve all16 tuning fields,13 profiles and default foundation behavior.
Proof / commands: /srv/mudds-work/katana-access-20261106/. Extend the SAME journey file: default foundation90s markerKATANA_FIGHTER_JOURNEY_TEST_OK; --access180s markerKATANA_FIGHTER_ACCESS_TEST_OK; --access --transformed180s same access marker. Production preloads only, no excluded-test dependencies. Existing ship_definition_berth120s and ship_boarding_area120s, unchanged complete ordinary Titan Main300s ALONE. Three fixed source views closed/open/actual pilot eye. Actual Windows PCK repeats full foundation and BOTH full access profiles with the same timeouts, plus full ordinary Main300s ALONE, from blank source-isolated directories. Fresh paired safe exports, strictstartup3 each exit0/oneSTARTUP_MENU_READY_OK/raw0, complete Win/Linux maps, existing package audit9 and eight checkpoint artifacts/notes/preview. Every Godot uses Dummy; headless or private Xvfb/GLES explicitx11, independent suite_process abort/reap and released inputs. Clean exact commit/source/cache guards. Native/GPU/device/human/fullcraft/Main/comparative handling/combat/recovery/network stay open.
Budget / stop: original start08:35:14UTC2026-11-06 (mapping/reading included), absolute deadline09:35:14UTC,60minutes ALL-IN including implementation, full source/package checks, fresh build, merge/push/archive and exact-tip branch/worktree/process/scratch cleanup. One substantive production correction. Routine compiler/caller/assertion corrections preserve all original cases/endpoints/thresholds/durations/deadline. First unexpected failure retains operands and stops dependent checks. Exhaustion/deadline/contract conflict parks the original card; no renamed retry, subset acceptance, silent relaxation or automatic parked-work reopening.
Close: PARKED, unmerged source bf5834b2221bfc9f5976b096cf1da3a4075c51ca. The closed retracted ramp intersects the port sill; production repair1/1 was already consumed correcting moving-mesh winding. Source, both raw attempts and exact operands are retained in verified `/srv/mudds-work/katana-access-20261106/records.tar.gz`; adjacent closeout records pushed status, actual elapsed cost and exact-ref/worktree/process cleanup. No runtime merge or new checkpoint. Latest accepted playable remains b0f97ba; Main10/17 and10 physical berths.

First source67dc2d508 failed outward generated normals on PortSill. The sole bf5834 correction reverses only moving-leaf triangle submission; vertices, colliders, motion, timing and acceptance remain unchanged. The full original default foundation rerun then fails actual PortSillCollision/PortRamp0Collision overlap, projected area0.21999645233154m². Sill spans x[-1.6,-1.5], y[.6,1], z[-2,2.5]; closed ramp spans x[-3.75,-1.5], z[-1.1,1.1]. At x=-1.55 its bottom/top are .754222/.793333: point(-1.55,.78,0) lies strictly inside both. Independent review confirms a production defect, not an assertion error. All dependent walking/claim/transformed/Main/render/export/PCK/package checks are NOT_RUN.

Reopening requires explicit owner reprioritization and a newly bounded repair budget, retaining original08:35:14 start/cost, both failures and every original acceptance case. Correct actual closed geometry; do not relax non-overlap or rename/retry automatically. Card2 is unaccepted; dependent Main integration remains gated. Paradox berth, Vortex access and Titan remote remain parked. No next assignment is selected.

| Case | Initial state and action | Expected result | Actual result and proof |
| --- | --- | --- | --- |
| Closed/support/access | Same Player closed refusal/control/Interact/open/continuous ramp+recess walk and return | No closed hull crossing; support and clear actual capsule/head every walking tick, no jump/warp/reach/mask/gravity bypass | NOT_RUN |
| One pilot/reuse | Reached stand pose Interact/exclusive reservation/Player seating, sealed start/idle, safe release, walk out/seal, repeat | Exact anchor/camera/current claim,2.3s clock, pilot-only commands, restored walking body/claim cleanup and second usable claim | NOT_RUN |
| Transformed/unsafe | Same full profile35yaw/elevated; foreign/duplicate/stale, unsupported/active opening, airborne exit | Same ordinary route/claims, atomic refusals, no travelling cabin/extra authority | NOT_RUN |
| Geometry/motion | Actual closed/open/intermediate shape queries, pure trajectory and fixed images | Fixed envelopes/aperture/ramp/recess/aisle, matching bounded motion and clear eye; no hidden floor/full void box | FAIL default foundation: actual closed ramp/sill overlap after sole winding repair. Remaining motion checks NOT_RUN. |
| Regression/package/closure | All named cases/full Main, fresh paired export/actual PCK foundation+both access+Main/startup3/audit9/publish/cleanup | One marker/exit0/raw0/source-cache guards; eight artifacts/notes/preview, merged/pushed/owned cleanup; Main10/17/later cards open | NOT_RUN |


### Katana standalone hull and pilot — build card1 DONE (standalone scope)

Source **b0f97baf1**, merged/pushed via **4b1c19777**, adds the approved original Katana
definition, editable procedural hull/scene and existing HeroShip pilot controller.
Its broad central cockpit pod, blunt squared nose and compact aft outriggers fit
the exact closed11×12×3.8m envelope. Actual convex sections match visible
vertices, face outward, do not overlap and leave the reserved cockpit recess
and eye clear. All16 approved values remain unchanged, including braking64,
landing15 and engine start2.3s. PilotSeatAnchor is exactly(0,.55,-1), cockpit
eye(0,2.31,-1.25), with identity DockingReceiver at the root. Actual command-source
flight completes inherited manual and automatic timed startup, translation,
turning, braking/arrest and normal neutral OFFLINE with engine audio retired,
then a second usable timed start. No runtime pose/velocity/clock override,
access/cargo/specialist/moving-cabin/guest/combat grant or historical-model claim.

Four source checks and unchanged complete ordinary Titan Main pass on the exact
clean commit with source/cache guards and clean Quit. All ten current Main craft
plus accepted standalone Vortex, Paradox and Katana (13 profiles) pass unchanged
14-axis/non-dominance/signature constraints; the registered-six audit is unchanged.
An independently reviewed external adapter asserts exact live Main10, then runs
all original legacy-nine cases/floors/waits unchanged. Vortex, Paradox and Katana
are excluded from Main. This is legacy-nine regression inside ten-craft Main,
not full current-ten/Titan handling qualification. Numeric braking64 establishes
no equal-speed comparative braking/turn/boost/weapon tradeoff qualification;
actual comparative handling remains Katana card6. Three fixed source views were
inspected using private Xvfb/OpenGL ES with Dummy audio.

Fresh paired checkpoint **b0f97ba** passes strict startup3 and all nine existing
package predicates; complete Windows/Linux payload maps match. Actual Windows
packaged content under pinned Linux Godot separately passes the unchanged full
standalone Katana fixture and complete ordinary Titan Main loop from blank
source-isolated directories. Native Windows/GPU/device/audio/human/full-craft
and full-game gates remain open.

**Katana is standalone content, not selectable in Main. Main remains10/17 and
10 physical berths.** The checkpoint includes its runtime scene and companion
preview. Ordinary physical access, berth/Main registration, real emitter damage,
comparative handling, component service, recovery/save and remote pilot journeys
remain later cards. Paradox berth9d124, Vortex access1416 and Titan remote867
remain PARKED/archived/unmerged; their text and exhausted allowances are retained
below. The pending Paradox reprioritization question remains unanswered. No
parked attempt is retried and no next assignment is selected.
Original08:01:12→08:46:12UTC all-in budget, clean based5132eaa1, frozen card,
source bundle, raw checks/source-cache guards/views and package records remain
in verified `/srv/mudds-work/katana-foundation-20261106/records.tar.gz`; adjacent
closeout records actual publication and owned branch/worktree/process cleanup.

### Paradox own reachable home berth — card3 DONE (berth scope)

Accepted source **5e7db655248b925b334e7542b7da0830a8e4b44d**, integrated by **0900a07521ffca5ba9d2d5f04a00fb899122e381**; paired checkpoint **5e7db65**.
Paradox now has an empty 20 × 38 m supported home deck, a 2.8 m spur from the existing
Titan connector, safety rails, approach sign and its own conserved
`paradox_home_berth` reservation/occupancy lease. The actual normal Main Player
walks the full unchanged Titan route, new spur and future stern-control approach,
then physically returns. Every completed walk tick retains support, clearance,
continuity and ordinary 2.5 m reach. All 11 old craft/berth poses and leases survive.

The production repair opens the actual south Titan rail onto new support;
north stays intact. Tight landing volume center (0,3,2), half-extents (9,4,17) fits closed
and deployed candidate; ship root, broad capture and departure stay root-based.
Actual hull/access queries, complete 8 m lift, 28 m forward path/staging lane and default
chase camera clear. Wrong-tag, occupied and stale leases refuse atomically.
Eight exact source suites, full ordinary Titan Main, three inspected fixed views,
fresh paired exports, all three strict startup checks and equal complete payload maps pass.
Actual Windows PCK under pinned Linux Godot separately passes the complete new
berth fixture and full Titan Main from blank source-isolated directories.
Actual primary state is crashclean/safeclean_shutdown/session_ended. Existing
nine package audit checks and all eight published artifacts pass independent HIGH review.

**Main remains 11/17 flyable craft, now with 12 physical berths.** Paradox is empty
and unregistered in production; the once-staged test candidate proves geometry,
not a Main craft journey. Card 4 ordinary Main boarding/flight/home/exit/reboard
is the next dependency, not completed by this card. Crew, weapons, lifecycle,
network, native Windows/GPU/device/audio/human/fullcraft/fullrelease gates remain
open/NOT_RUN. GitHub Actions remains disabled. No successor is assigned here.

Fresh owner-reset window 2026-11-16 15:09:02→16:39:02UTC; production repair 1/1.
Prior 33.262 minutes and original failed source/raw archive remain preserved.
First renewal candidate a8 passed eight source suites but full Main exposed a late-frame
muzzle measurement: ship drift 0.022345 m over nine ticks versus emission error 0.00000574 m.
Routine test-only 5e captures local origin in its existing emission callback;
all actions/counts/damage/ownership, .01m tolerance and per-case caps remain.
All eight source suites and full Main were rerun on 5e before dependent release gates.
Earlier 90 s capture timeouts and Intro-only images were rejected; routine external
camera-order/normal-HUD-start corrections retain the original three views, full world,
quality, settling waits and 90 s cap. Final actual images show the intended geometry.
The failed run, causal diagnostic, exact source bundle, fresh raw runs, actual
reviews/views/package records and allowance ledger are preserved in verified
`/srv/mudds-work/paradox-berth-renewal-20261116/records.tar.gz`; adjacent closeout
records actual cumulative cost and owned branch/worktree/process cleanup.

**Historical Nov6 attempt below:** retained as failed, with its original count,
clock, source and causal gate. Current accepted result is above.

Goal / contract: [approved Paradox card3](docs/design/PARADOX_IMPLEMENTATION_PROPOSAL.md#bounded-implementation-cards--after-owner-approval-only). Foundation/access cards1–2 accepted; Vortex access/Titan remote remain parked. This card adds actual station geometry and docking authority, not Main craft registration.
Result: normal Main Player walks existing station route through Titan connector to a new supported Paradox spur/deck/sign and future stern-control approach; own valid unoccupied paradox_home_berth supports exact modern candidate geometry and compatible conserved lease. Main flyable fleet remains10/17; no candidate spawn/role/combat integration.
Candidate / start: clean c46bac90b. Site source-inspected at root(154,.38,90),yaw−90deg, new floor.38; own local deck x±10,z−18..20 gives20×38m, full ramp tipz18 plus2m apron. New2.8m-wide supported spur at worldx135 fromexistingTitanconnectorz38 toParadoxapronz90; one default-closed Titan connector rail option enabled only inproduction opens its south side atworldx135/z39.52 onto real new support. Preserve all10old berth/craft transforms/leases and existingroutes; no other deck or deferredmarker commandeered.
Owner / files: medium implementer owns new scripts/world/paradox_cruiser_berth.gd, scenes/world/modules/paradox_cruiser_berth.tscn/UID only. Root integrates shared scripts/world/ship_berth.gd, shipyard_world.gd, titan_transport_berth.gd and scenes/world/shipyard_world.tscn; root owns new tests/paradox_cruiser_berth_test.gd, extends existing ship_definition_berth_test.gd, titan_transport_berth_test.gd and station_route_registry_integration_test.gd/UID ifrequired. Independent high reviewer for spatial/layout/shared landing semantics. No Paradox hull/resource/profile/GameFlow/fleet-registry/weapon/role edits.
Dependencies / exact fit: ownShipBerthIDparadox_home_berth, exclusivetagparadox_cruiser, exact parked shiprootmoduleorigin; geometric landing center(0,3,2), halfextents(9,4,17), so permitted volume x±9,y−1..7,z−15..19. Add finite default-zero landing_volume_center to consolidatedShipBerth; only tight containment uses dock*center, while dockplacement/departure/broadassist remainroot-based; defaultzero preserves everyoldberth. Markerat(0,3,2) mustagreeactualAPI. Root authored broadcapturecenter(0,12,−28),half(28,18,42),speed25,tilt65,lift8; broadcapture separatefromtight fit. Preserve Paradox16×28×6stowed/deployedrampz18/all16fields/camera/ordinaryaccess. Unoccupiedownberthisnewworldoutcome; latercard4ownsMaincraftspawn/ordinaryflightlanding.
Cases / proof: /srv/mudds-work/paradox-berth-20261106/, pinnedGodot4.7.1headlessDummy orprivateXvfb/GLES explicitx11, suite_processindependentabort/reap/inputrelease. One full newberthfixture(300s): actualMain normalPlayer noinitialposewrite walks unchangedTitanroute to(135,.38,38) thennewspur(135,.38,50),(135,.38,70),(135,.38,90),apron(139.5,.38,91.9); ordinarylook/move only, everycompletedphysicaltick adjacent/support/capsule/headclear, finalwithin normal2.5reachofactualParadoxcontrol in separate stagedcandidategeometryfixture. Sameactor physically returns tooldconnector. Candidategeometry is installedONCEatownexactdock forfit/collisionqueries, not registeredflyable; distinguishfixturecraft fromproductionfleet. Testwrongtag/occupied/staleleaseatomicrefusal, correctreserve/occupy/release/reuse, root/volume separation/closed+deployed fit/outside-cornerrefusal, livealloldneighbors/chasecamera andcontinuous8mdeparturecasts plusforward/staginglane.
Existing gates: Paradoxfoundation90s, fullaccessidentity180s +transformed180s, extendeddefinition/berth120s, existingTitanberth300s andstationrouteintegration120s (update exact newworldmodule/11berthroster only; oldroute/thresholds/cases preserved), complete unchangedordinaryTitanMain300s ALONE. Threefixedsourceviews newdeck/spur/defaultchase. Freshpairedsafeexports/strictstartup3 each exit0/oneSTARTUP_MENU_READY_OK/raw0; actualWindowsPCK exactnewberthfixture300s +fullordinaryMain300s ALONE, sourceisolatedblankdirs; existingpackageaudit9/completeWinLinuxmaps,8checkpointartifacts/notes/preview. Native/human/fullcraft/release gates stayopen.
Budget / stop: originalstart07:23:29UTC2026-11-06 (mappingincluded); harddeadline08:23:29UTC,60minutesALLIN includingchecks/build/merge/push/archive/exactref/worktree/process/scratchcleanup. One substantiveproductionrepair, routinecompiler/caller/assertionfixesretainalloriginalendpoints/thresholds/durations/deadline. Firstunexpectedfailure retainsoperands/stopsdependentchecks. Exhaustion/deadline/designconflict parksoriginalcard; no renamedretry/subsetacceptance/silentfieldrevision orautomaticparkedworkreopening.
Close: PARKED, unmerged source9d124e5cd; production repair1/1 exhausted. Rawsource/attempts/diagnostics retained in verified `/srv/mudds-work/paradox-berth-20261106/records.tar.gz`; adjacent closeout records originalcost, pushed park status and exactref/worktree/process cleanup. No new checkpoint or runtime merge. Accepted production remains10physical berths/10flyable craft (10/17); latest playable2898b63. Paradox Main card4 is GATED.

Confirmed final failure: the real supported Main Player is at(135.0051,.381211,39.05958), mask7/layer2/gravity_multiplier1, against `/root/Main/ShipyardWorld/TitanTransportBerth/ConnectorSideStarboard`, contact(135.0051,1.62,39.44), normal−Z/depth.000125885; all four forward capsule probes hit the same rail. The productionflag is enabled, but yaw−90 maps local+X toworld+Z: side<0 opens NORTH z36.48, leaving the SOUTH z39.52 rail intact. Its nearface39.44 minus capsule.38 predicts39.06 exactly. This is a production geometry failure, not a missing caller, tolerance or need for a jump.

Earlier1c5baa0's new spur rails crossed the old z38 connector and stoppedx133.0195. The sole63f9 correction shortens both rails toworldz39.6..80 (mesh103), preserving floors/routes/endpoints/masks, and the original crossing then passes. Source9d124 adds only failure operands; productionbytes remain63f9. No further production change is authorized under this exhausted card. Reopen only after explicit owner reprioritization and a newly bounded repair budget, retaining original07:23:29 start/cost/allcases/thresholds/failures, and changing the actual south opening while preserving north safety. Do not rename/retry or start dependent Main integration automatically.

| Case | Initial state and action | Expected result | Actual result and proof |
| --- | --- | --- | --- |
| New own authority/lease | Actual world discovers ownberth, reserve/occupy/release/reuse withcompatiblecandidate; wrongtag/occupied/staletoken | Exactly11physicalberths/10flyablecraft, old10posesunchanged, ownunoccupieduntilfixture; atomicrefusals/no borrowedlease | PARTIAL: own11-candidate-berth/10flyable discovery, old10poses/defaultzero, compatible/wrongtag/occupied/stale/freshlease checks PASS. Final post-return oldlease conservation NOT_RUN because route fails. |
| Root versus volume | Exactdockroot +center(0,3,2),half(9,4,17), closed/openwholecandidatebounds andoutsidecorner | Fullfixedhull/ramp fits tightvolume; outsidecornerrefuses; dock/departure/capture rootunchanged, olddefaultzero contracts pass | PASS in63f9: definition regression plus complete actual closed/deployed fit and outsidecorner refusal; same production in diagnostic9d124. |
| Physical reach/return | ActualnormalMainPlayer spawn→unchangedTitanroute→newspur/deck/controlapproach→oldconnector usingordinarycontrols | Everycompletedtick observed/support/headclear, no warp/jump/reach/mask/gravity bypass; normalreach≥actualdistance; oldroute remainsusable | FAIL: initial1c5baa0 stopsx133.0195 atnewspurrail acrossoldconnector. Sole63f9 repair clearsleg17; leg18 then stopsz39.05958 on actual Titan ConnectorSideStarboard. Fullnewspur/control/return NOT_RUN. |
| Spatial/camera safety | Actualclosed/openconvexshapequeries/casts againstlivedeck/rails/oldships/world,8mlift andforward/staginglane; inspectfixedviews | Onlysupportdeckcontactexcluded, nootherneighborintersection; actualdefaultchasecamera/selfboundaryclear, fullcaptureseparatefromtight | PARTIAL: actualshape8mlift/forward28/vertical4/staging/defaultchase queries PASS; rendered inspection NOT_RUN after route failure. |
| Preserved/package/closure | Literalexistingsuites +fullMain; freshpairedexports/actualPCKnewwholefixture+Main/strictstartup3/audit9 | Allmarkersonce/exit0/raw0/source-cacheguards;8publishedartifacts+notes, merged/pushedandownedcleanup. Main10/17/latercardsopen | Definition suite PASS; fullnewberthfixture FAIL. Subsequentfoundation/accessI/T/Titanberth/route/fullMain/render/export/startups/PCK/audit NOT_RUN. No failed runtime merged or checkpoint published; verified archive and cleanup recorded in closeout. |


### Paradox continuous physical access — build card2 DONE (standalone scope)

Source **2898b63d1**, merged/pushed via **0cf71a5d4**, adds the approved stern hatch,
matched moving ramp, supported vestibule and bounded MovingInteriorFrame.
The same actual Player walks the complete apron→reachable existing hatch
control→ramp→bridge→helm approach→apron route, seals and repeats. Closed
crossing refuses. Every sampled walk retains actual support and capsule/head
clearance with unchanged masks/gravity/reach, and real automatic frame
admission/retirement follows the supported cabin boundary. The complete case
also passes in a separate elevated35degree-yaw fixture. No positive-route
teleport, jump, direct door call, seat warp or controller-state forcing.

Actual intermediate ramp/door mesh and collision transforms stay within the
approved16×28×6m stowed and ramp-only z18 extended bounds. Open/moving access
rejects start/throttle, unsupported/airborne/active opening refuses, and sealed
3.2s timed startup remains usable. All16 numeric definition values/provenance,
12-profile separation/non-dominance/signatures and existing pilot controller
remain unchanged. Shared runtime/Main/role owners are untouched.

Five exact clean-source focused suites and unchanged complete ordinary Titan
Main pass, with clean source/cache guards and normal Quit. Three source views
(closed/open/actual cockpit) were inspected under privateXvfb/GLES/Dummy audio.
Actual WindowsPCK under pinned Linux Godot independently passes the full
foundation and BOTH complete access cases plus full ordinaryMain from blank
source-isolated directories. Paired checkpoint **2898b63**, strictstartup3,
complete matching Win/Linux payload maps and existing package audit9 pass.
EXE/ZIP/notes/preview and companion Linux files are in builds; notes retain
standalone limits and actual validation. Native Windows/GPU/device/human and
fullcraft/release gates remain open/NOT_RUN.

**Paradox remains standalone/unselectable in Main; fleet10/17.** Its own home
berth, Main integration, crew chairs, weapons, service/recovery/save and network
journeys remain later cards. Vortex access and Titan remote remain PARKED and
unmerged; this card does not reopen/reset either. No new task selected here.
Original06:37:57→07:37:57UTC all-in budget and frozen cases/source/raw runs/
review/captures/package records are preserved in verified
`/srv/mudds-work/paradox-access-20261106/records.tar.gz`; adjacent closeout
records actual publication and owned branch/worktree/process/scratch cleanup.

### Paradox standalone hull and pilot — build card1 DONE (standalone scope)

Source **f3c20bf10**, merged/pushed via **624761483**, adds the approved original
Paradox definition, editable procedural scene/hull and existing HeroShip pilot
controller. Its faceted long foredeck, raised aft bridge, twin compact stern
engine blocks and inset stern well fit the exact16×28×6m envelope;21
actual convex sections match visible vertices, face outward, do not overlap
and leave the reserved bridge/cockpit eye clear. All16 approved values remain
unchanged, including landing speed11 and engine start3.2s. The pilot anchor is
exactly(0,1.65,-3.8). Actual command-source flight completes inherited manual
and automatic timed startup, forward translation/turning, braking/arrest and
normal idle OFFLINE with engine audio retired. No runtime pose/velocity/clock
override, cargo/crew/combat grant or historical-model claim.

Four source checks and unchanged complete ordinary Titan Main pass on the exact
clean commit with source/cache guards and clean Quit. All ten current craft
plus accepted standalone Vortex and Paradox (12 profiles) pass unchanged
14-axis/non-dominance/signature constraints. The registered-six audit remains
unchanged. An independently reviewed external adapter asserts exact live Main10
then runs all original legacy-nine cases/floors/waits unchanged; neither Vortex
nor Paradox is in Main. This is legacy-nine regression inside ten-craft Main,
not full current-ten/Titan handling qualification. Three fixed source views
were inspected using private Xvfb/OpenGL ES/Dummy audio.

Fresh paired checkpoint **f3c20bf** passes strict startup3 and all nine existing
package predicates; Windows/Linux payload maps match. Actual Windows packaged
content under pinned Linux Godot separately passes the unchanged standalone
Paradox fixture and full ordinary Titan Main loop from source-isolated blank
directories. Native Windows/GPU/device/human/full-craft gates remain open.

**Paradox is standalone content, not selectable in Main. Main remains10/17.**
The checkpoint includes its runtime scene and a companion preview; continuous
physical access, berth/Main registration, gunner/passenger roles, both weapons,
damage/service/recovery/save and network journeys remain later cards. Vortex
access and Titan remote attempts remain PARKED/archived/unmerged; this delivery
neither retries nor resets either allowance. No new work is selected here.
Original06:13:39→06:58:39UTC all-in budget, clean base53c1ed7f2, frozen card,
source bundle, raw checks/images and package records are retained in verified
`/srv/mudds-work/paradox-foundation-20261106/records.tar.gz`; adjacent closeout
records actual publication and owned branch/worktree/process cleanup.

### Vortex continuous physical access — build card2 PARKED

Goal / contract: [approved Vortex card2](docs/design/VORTEX_IMPLEMENTATION_PROPOSAL.md#bounded-implementation-cards--only-after-approval), supported fixture apron→stern hatch/ramp→aisle→helm approach→same physical return. Accepted card1 source0c2f322e4 is the dependency; Vortex Main/berth/seat/network integration remains separate and Main stays10/17.
Result: the same real Player opens the physical hatch through normal Interact, walks the continuous supported route without jump/teleport/collision bypass, reaches the helm approach, then walks outside and seals/reopens the access. Closed hatch blocks passage. Existing controller cannot launch through open/moving access.
Candidate / start: cleanfbbcb0677; existing Vortex geometry/controller, one staged initial fixture ship/deck/Player pose per independent process. Identity fixture and separately translated/yaw-rotated fixture with ship origin(30,0.38,-20), yaw35degrees; deck/apron composes the same transform. After setup no caller changes actor/ship pose, velocity, gravity, masks, clocks or floor flags. Physical Interact dispatch may be fixture-routed from actual Player.interact_requested to the existing discovered/reachable ShipCabinHatch; no direct positive ship-door call substitutes for the ordinary route.
Owner / files: one high-effort physical/lifecycle implementer owns only `scripts/ships/vortex_troop_transport.gd`, `scenes/ships/vortex_troop_transport.tscn`, Vortex resource evidence-notes wording (all approved numeric fields unchanged), existing `tests/vortex_troop_transport_test.gd`, and new `tests/vortex_troop_transport_access_test.gd`/UID. Independent bounded review for geometry/support/access gates. Root owns release/integration/docs/cleanup. Reuse existing HeroShip/MovingInteriorFrame/ShipCabinHatch/Player owners without editing shared runtime or reopening parked Titan role retirement.
Dependencies / geometry: cabin floor1m; clear x±2.2,z±7.5,ceiling≥3.6; minimum1.4m aisle. Ramp is2.4m wide,4m run atz8..12,y1..0 with supported bridge/no gap; hatch clear opening≥2.0×2.4m. Preserve original10×20×5m stowed envelope; only the deployed ramp extends toz12, no other deployed extension. Actual hull/collision/camera/support must agree; correct candidate geometry rather than enlarging reach or disabling collisions.
Proof: `/srv/mudds-work/vortex-access-20261106/`, actual source and source-isolated Windows-PCK fixtures under pinned Linux Godot; real physics samples and matching visible/collider transforms, private Xvfb/OpenGL ES views and strict package gates. Every Godot call Dummy, rendered display explicitx11; no active desktop/native GPU/human qualification.
Budget: original start05:37:40UTC2026-11-06, absolute deadline06:37:40UTC,60minutes all-in including mapping, implementation, complete source/package checks, checkpoint, merge/push/archive/exact-tip branch/worktree/process cleanup. One substantive production repair; routine compiler/caller/assertion fixes preserve every endpoint and the absolute deadline. Stop at first unexpected failure, retain operands and stop dependent checks; independent supervisor aborts/reaps and releases inputs. No renamed retry/subset pass or silent shape/handling baseline revision.
Cases / commands: focused source existing Vortex controller/geometry(90s), new physical access identity and `--transformed` in separate processes(180s each), existing `ship_definition_berth_test.gd`(120s), existing `moving_interior_frame_test.gd`(120s); complete unchanged ordinary Titan Main(300s, run alone). New access tests preload production resources only. Repeat Vortex foundation plus both full access profiles and complete ordinary Main against actual Windows PCK from blank source-isolated directories, retaining those limits. Existing safe paired exports, strict startup3 and existing nine package predicates remain required.
Close: PARKED, unmerged source1416c9ece. The new ramp toe exceeds the frozen intermediate z≤12.0001 envelope; production repair1/1 is already consumed. Source/raw attempts/diagnostic operands are preserved in verified `/srv/mudds-work/vortex-access-20261106/records.tar.gz`; adjacent closeout records actual push/archive/ref/worktree/process cleanup and elapsed cost. No new access checkpoint is published; accepted standalone build remains0c2f322.

Confirmed final failure: the first actual opening contacts `SternRampToeCollision` at localz12.07887/y.56953 (normal+Z, depth.004470825m), not merely the apron. At the recorded inherited fraction.909 the unchanged authored rigid transforms reconstruct toez12.0788662, exceeding the existing `_geometry_motion` limit12.0001. The centreline caller also stood partly inside the planned sweep; a normal side-control approach could avoid that contact but would still violate the SAME envelope check. No caller change or tolerance waiver can make this card pass. Reopen only after explicit owner reprioritization, a measured trajectory inside the original envelope with a physically clear normal operating approach, and a newly frozen repair budget preserving original cases/thresholds/failures/cost. Card3 is GATED; no automatic successor/retry.

Earlier attempts: e245 could not instantiate because the approach marker was not allocated;8fa adds only its mechanical constructor allocation. Actual new ramp inward normals then failed;7815's sole substantive correction reverses only triangle winding, preserving all vertices/colliders/poses/tests. That source passes the complete foundation geometry/profile/controller check. The access test then fails during first opening;1416 adds failure-only contact operands without changing production/query/assertion/flow, proving the envelope defect. One production repair1/1 remains consumed; original05:37:40→06:37:40UTC window never extended.

| Case | Initial state and action | Expected result | Actual result and proof |
| --- | --- | --- | --- |
| Closed refusal | Fresh supported Player on fixture apron walks toward closed stern and back using ordinary controls | Actual door/collision blocks crossing; same capsule remains supported outside and can walk to hatch control, with unchanged masks/gravity/reach | PARTIAL: same real Player remains supported outside closed assembly and physically returns toward control; no inbound access pass. |
| Physical inbound/return/reuse | Actual Player Interact opens existing hatch, walks apron/ramp/vestibule/aisle to helm approach, walks back outside, seals and repeats opening/return | No jump/teleport/seat warp; every movement sample supported and capsule/head clear. Same Player automatically registers only while inside the actual bounded MovingInteriorFrame and retires on exterior return. Same complete case passes on identity and elevated35degree fixture | FAIL before first complete opening: actual moving ramp contacts capsule; full inbound/return/reuse and transformed case NOT_RUN. |
| Geometry and motion | Query actual open/stowed hull/ramp/aperture and intermediate inherited animation fractions; inspect fixed open/closed/helm-eye views | Approved envelope/opening/ramp/aisle, matching mesh and convex collision through motion, no sealed hull bypass/room blocker, continuous supporting floor, clear camera; no volume/reach inflation | FAIL: actual contactz12.07887 matches reconstructed ramp-toe z12.0788662 at fraction.909, beyond12.0001 limit. Stowed foundation geometry/controller passes7815; full motion cannot qualify. |
| Access/engine safety | Request start/throttle while open and during motion; seal access then use normal3.6s startup and idle shutdown; attempt opening without supporting apron and under actual active/moving flight | Open/moving access retains OFFLINE/no movement; sealed controller clock/flight preserved; unsupported/airborne/active opening refuses with unchanged safe access. Negative API fixtures do not replace ordinary walking proof | NOT_COMPLETE: failing opening observes OFFLINE/no hull movement, but full sealed/start/unsupported/flight negatives gated after failure. |
| Existing source + package | Run all literal focused cases and unchanged full Titan Main; fresh paired exports, actual PCK foundation+identity/transformed access+Main, strict startup3/audit9 | Each invocation exits0/one exact marker/raw diagnostics0 and final clean-source/cache guards. Proper Windows/Linux checkpoint/notes/preview, source merged/pushed, verified archive and owned cleanup; Main remains10/17 | Foundation passes7815; final1416 diagnostic fails identity opening. Transformed/definition/frame/fullMain/newcapture/export/startups/PCK/audit NOT_RUN. Verified source/archive retained before cleanup; no runtime merge. |


### Vortex standalone hull and pilot — build card1 DONE (standalone scope)

Source **0c2f322e4**, merged/pushed via **cde60feb6**, adds the approved original
Vortex definition, editable procedural scene/hull and existing HeroShip pilot
controller. Its broad chamfered pod, two engine housings and recessed stern fit
the exact10×20×5m envelope;15 actual convex sections match visible vertices,
face outward, do not overlap and leave the reserved cabin/cockpit eye clear.
All16 approved fields remain unchanged. Actual command-source flight completes
the3.6s inherited manual and automatic startup, forward translation/turning,
braking/arrest and normal idle OFFLINE with engine audio retired. No runtime
pose/velocity/clock override, cargo/specialist grant or historical-model claim.

Four source checks and unchanged complete ordinary Titan Main pass on the exact
clean commit with source/cache guards and clean Quit. Combined profiles for all
ten current craft plus Vortex pass the unchanged14-axis/non-dominance/signature
constraints. The old fleet audit's obsolete9craft setup was corrected only by
an independently reviewed external adapter: exact live Main10 assertion, then
all original nine cases/floors/waits unchanged. This is **legacy-nine regression
inside ten-craft Main**, not full current-ten/Titan handling qualification. Its
original failure and exact source/adapter hashes remain archived. Three fixed
source views were inspected using private Xvfb/OpenGL ES/Dummy; initial GLX
V-Sync warning captures are retained, final capture exits0 with no diagnostics.

Fresh paired checkpoint **0c2f322** passes strict startup3 and all nine existing
package predicates; Windows/Linux payload maps match. Actual Windows packaged
content under pinned Linux Godot separately passes the unchanged standalone
Vortex fixture and full ordinary Titan Main loop from source-isolated blank
directories. Native Windows/GPU/device/human/full-craft gates remain open.

**Vortex is standalone content, not selectable in Main. Main remains10/17.**
The checkpoint includes its runtime scene and a companion preview; ordinary
access, home berth/Main registration, four chairs, weapon, lifecycle/recovery
and network journeys remain later cards. Vortex card2 continuous
physical fixture access is now PARKED above. Titan's parked remote attempt remains unmerged.
Original05:02:41→05:47:41UTC all-in budget, frozen card, source bundle, raw
checks/images and package records are retained in verified
`/srv/mudds-work/vortex-foundation-20261106/records.tar.gz`; adjacent closeout
records actual publication and owned branch/worktree/process cleanup.

### Titan host and one remote passenger — child 11 PARKED

Goal / contract: [Titan child 11](docs/design/TITAN_IMPLEMENTATION_PROPOSAL.md#bounded-implementation-children), actual playing-host pilot plus one remote passenger. Child10 is accepted in2213baf66; child12 two remote passengers/host loss stays separate.
Result: a joined remote uses either authored Titan passenger chair during host flight, can stand/walk/reseat, and can physically exit after normal home docking. Disconnect retires the old claim; reconnect must earn a fresh claim and cannot acquire the occupied helm.
Candidate / start: clean6f6d179b7; two independent Main/ENet OS processes with separate fresh profiles, ordinary Intro/Begin and station spawn. No actor/ship pose, velocity, clock, hull or seat-state assignment in the ordinary journey.
Owner / files: titan_remote_seam_1106 implements `scripts/game/game_flow.gd`, `scripts/network/network_halyard_passenger_binding.gd`, `scripts/network/network_jovian_engineer_binding.gd`, Titan-local adapters in `scripts/ships/titan_medium_transport.gd`, the exact Titan OFFLINE supported-cabin hatch admission in `scripts/interaction/ship_cabin_hatch.gd`, and `tests/network/titan_network_passenger_route_test.gd` (plus its UID). Independent network/lifecycle reviewer; root owns card, release, integration and cleanup. No shared authority redesign, sibling handling changes, specialist roles or cargo authority expansion.
Dependencies: accepted Titan berth/Main/cabin/chairs/cargo/cannon/component/lifecycle children1–10. Existing production ENet, remote walking-body simulation, boarding/seat authority and moving-interior replication owners are reused. No new external input required.
Proof: `/srv/mudds-work/titan-remote-passenger-20261106/`, silent headless/private Xvfb x11/Dummy peers. Raw OS exit0, explicit terminal success, zero raw diagnostics, actual host and client manifests and process cleanup; source scope and actual source-isolated Windows packaged content under Linux only.
Budget: original start04:23:28UTC2026-11-06, absolute deadline05:23:28UTC,60minutes all-in including mapping, implementation, full affected checks, fresh paired checkpoint, merge/push/archive/ref/worktree cleanup. Existing peer stage waits and300s total/10s abort grace stay unchanged. One substantive production repair after first observed runtime failure; routine compiler/caller/assertion repairs retain this deadline and every affected gate.
Stop: retain first unexpected failure and actual operands, stop dependent checks; no shortened route, pose staging, direct seat claims or simulated peers as ordinary proof. Unresolved production failure after allowance or deadline parks the whole card with original cost. Independent supervisor terminates/reaps owned peers and releases inputs.
Close: PARKED on clean867565997 after actual unsolicited remote chair-claim retirement during departure. The single production repair1/1 was already consumed; no second repair, source merge, checkpoint or successor is authorized by this closure. Source bundle/raw attempts are preserved in verified `/srv/mudds-work/titan-remote-passenger-20261106/records.tar.gz`; adjacent closeout records actual cleanup, remote refs and elapsed cost. Latest accepted playable checkpoint remains2213baf.

First actual attempt9fd45cc4e reached remote station/ramp walking and standing cabin admission, then failed the physical chair claim: shared `NetworkHalyardPassengerBinding.claim` calls absent Titan `get_moving_interior_component()`. Exact host backtrace/guest timeout and source bundle are retained under the task's `attempt-9fd45cc4e`. Sole substantive correction1/1 is db401d32b's Titan-local alias returning its existing `_interior_frame`; no second frame/authority is created. Full ordinary Main and five focused suites passed that earlier source. The sixth existing Jovian regression also exposed a root invocation mistake (its explicit-x11 child had no display); a private Xvfb wrapper fixes only the invocation. Actual processes were reaped before edits. All required source and package cases remain required on the repaired clean commit; original05:23:28UTC deadline and exhausted production correction allowance remain binding.

Confirmed final failure: `host.helm` retains body3787657857150/entity1, passenger claim1 and seated=true; `host.moving` retains that same body/entity but has assignment={} and seat_state=standing, while last_interaction_id remains1. The guest's stand observation occurs later. The host therefore retired the physical passenger claim without a new interaction. The existing passenger-binding `advance()`→`stand_crew_body()`/release path can produce this transition. Strict floor-boundary roundtrip in the physical role contract is a plausible cause, **not proven**: the exact failing contract coordinate was not captured. Full ordinary remote travel is FAIL, reconnect and package gates remain NOT_RUN. Reopen only after explicit owner reprioritization, measured reconciliation of this exact support/role-contract retirement cause and a new bounded repair budget preserving all original endpoints, attempts and cumulative cost. Child12 remains GATED; no automatic retry is scheduled.

Frozen source commands (all through existing `tools/release/suite_process.py`, owned isolated profiles, `godot --headless --audio-driver Dummy --path <clean-worktree> --script res://...`): `tests/titan_medium_transport_test.gd` (100s), `tests/titan_cargo_custody_test.gd` (100s), `tests/network/network_crew_role_authority_test.gd` (60s), `tests/network/game_flow_moving_interior_network_integration_test.gd` (60s), `tests/network/game_flow_halyard_crew_role_bridge_test.gd` (60s), `tests/network/jovian_network_passenger_seat_test.gd` (300s), and `tests/game_flow_titan_integration_test.gd` (300s). New ordinary and `--reconnect` profiles of `tests/network/titan_network_passenger_route_test.gd` each retain300s total plus existing10s owned exit grace. These two profiles and the complete ordinary Titan Main loop are repeated against actual Windows packaged content from a blank directory, with excluded test constants/adapters inlined only as needed and no source runtime fallback. Native Windows is NOT_RUN.

| Case | Initial state and action | Expected result | Actual result and proof |
| --- | --- | --- | --- |
| Ordinary host/remote travel | Two fresh Main processes, host starts session and guest joins using existing production UI/ENet; both Begin and walk station route to Titan; guest walks hatch/ramp to chair and Interacts, host reaches helm and starts normally | Same physical actors; host is sole pilot, one remote owns the selected exact passenger anchor/current claim and supported host body; no pose staging or API seat claim | PARTIAL: actual ordinary station/hatch/ramp, exact remote chair claim and sole host helm reached; complete travel NOT qualified. Raw source-remote host/client logs. |
| Moving stand/walk/reseat | Host physically departs more than existing5m threshold; guest stands, walks more than existing0.6m within moving cabin, approaches and reseats through ordinary controls | Moving authoritative and consumed hull, same guest body/frame, fresh seat claim, no helm/fire authority gained; original8s boundary waits retained | FAIL: same host body loses claim1 during departure before guest stand, interaction cursor unchanged1. Confirmed raw host.helm/host.moving operands; no GO. |
| Dock and physical exit | Normal host neutral/shutdown and own L home landing; guest stands and walks continuous cabin/ramp route outside | Exact own occupied berth; supported unseated remote outside, old chair assignment cleared, no duplicate craft or cargo; normal clean Quit | NOT_RUN: dependent on failed moving-cabin ownership case. |
| Disconnect/reconnect and stale refusal | Separate actual host/remote run, current remote chair claim; guest disconnects through normal session owner, reconnects/joins and physically reboards | Host clears prior seat/body/claim; old generation cannot reclaim or steal helm, rejoined peer earns fresh body/seat authority through physical interaction; host pilot retained | NOT_RUN: dependent on failed ordinary remote journey. |
| Existing behavior | Existing Titan medium/custody suites; existing network crew-role, moving-interior GameFlow integration and physical passenger binding regressions; complete existing ordinary Titan Main test | Each selected suite exits0 with its one success marker/zero diagnostics; original local chairs/cargo/service/cannon/home/Quit behavior retained | PASS final867: six focused suites and unchanged full ordinary Titan Main (serial) exit0/one marker/raw0 with source/cache guards and normal clean Quit. Earlier failures preserved. |
| Fresh package and cleanup | Clean final commit, existing safe paired exports; actual Windows PCK ordinary Titan Main and both new remote profiles; strict startups and existing nine package predicates | EXE/Windows ZIP/notes plus paired Linux files in builds; all scoped checks pass, merge/push verified, accepted branch/worktree/processes removed and failed attempts archived; native/GPU/human/full-craft gates remain open | Package/startups/audit NOT_RUN: unaccepted source. Bundle/archive verified before owned branch/worktree/process cleanup; adjacent closeout records actual outcome. No runtime merge or new build. |


### Titan destruction, regeneration and custody — child 10 DONE in local scope

Source **2213baf66**, merged/pushed via **50f542377**, seals Titan's exact live cargo
manifest through existing authority reassignment and tree detachment. Dead UI
and direct authority requests refuse; ordinary scene reentry cannot unseal it.
The actual normal pending/home regeneration owner restores that same manifest
with fresh handles and unchanged2/2 quantities. No reseed, second spendable pile,
shared cargo framework or new persistence slot. Public early, occupied and stale
reset attempts refuse before gameplay/berth/custody mutation. The sole substantive
correction requires an actual active attempt and elapsed real deadline; existing
Hero pending capability fences synchronous lease reentry.

Three local physical Player fixtures exercise moving pilot/passenger claims,
seat/camera/fire/frame cleanup, supported on-foot recovery and fresh role
rosters. Actual Main separately retains the full original service/cannon/cargo
journey and runs a lifecycle journey: physical load2/2/departure/cannon, real
registered terminal incoming damage, normal supported Player recovery, unchanged
regeneration timer, one nominal220-hull Titan at its exact own occupied berth,
physical return/reboard/start/OFFLINE/exit and actual UI Quit. Old service and
shared-authority handles remain refused; the same manifest and quantities survive.
Custody isolation preserves save bytes; normal death/activity/session writers
remain permitted and are separately recorded in the integrated journey.

Eight final-source invocations pass with guarded source/cache and clean SHA,
including existing destruction/reentry and actual-store fault checks, both full
Main modes and two distinct cold processes. Cold probes consume the actual
post-death committed2/2 envelope: fresh Main and repeated replacement project
exactly four existing parcels to locker4/Titan0, with safe on-foot continuation
and no pilot/seat/camera/in-flight/hull authority resume or duplicate stock.
Fresh paired checkpoint **2213baf** passes three strict startups and all nine
existing package predicates. All1,545 Win/Linux payload entries
match; actual Windows packaged content under pinned Linux Godot independently
passes ordinary/lifecycle Main and two cold processes from source-isolated blank
directories. This proves packaged content under Linux, not native Windows.

Main remains10/17. Next is bounded host/remote passenger composition; complete
role/handling, full craft/world/capacity/final-release and applicable hardware
qualification stay OPEN. Prior Jovian engineer admission failure remains
unchanged/unqualified. Titan remains an approved modern interpretation, not an
authenticated historical reconstruction. Frozen card, source bundle, failure
operands/raw profiles and package records are in verified
`/srv/mudds-work/titan-lifecycle-20261106/records.tar.gz`; adjacent closeout records
actual publication/cleanup and original03:25:54→04:25:54UTC all-in budget.

### Titan component damage and berth service — child 9b DONE

Source **9b5491ef4**, merged/pushed via **babe104ab**, installs Titan's existing shared
localized damage/recovery presentation and a Titan-local adapter over the same
five-component ledger. Anchors now sit on its actual nose, both side engine
boxes, core roof and aft header, retaining inherited radii. Nose performance
caps engine mobility through min(engine,nose) using existing1/.62/0 stages;
side weapon sections and core targeting retain their existing consumers. No
shared/sibling damage or handling tuning changes, new service role or cargo heal.
The single production repair handles measured floor roundoff at local0.799997
against nominal0.8: Titan accepts at most0.0001m below its floor, keeps walls/
ceiling strict and rejects0.001m below. Player containment/reporting reuse only
the live registered exact matching coordinator predicate; bounds/reach/generation
ownership remain unchanged. The failed c032 packaged candidate is retained.

All seven selected existing suites pass with guarded final source/cache. Physical
rays identify all five surfaces, localized feedback tracks actual ledger damage,
and matched real controller/fire/aim inputs prove impairment and recovery.
Ten-craft berth repair/regeneration parity and unchanged shared model/integration
checks pass. In ordinary Main, the complete original cargo/chairs/start/cannon
journey precedes genuine incoming opponent resolver damage. Real automatic
OFFLINE and physical pilot leave/reboard preserve the same Player and damaged
hull/components. Own normal L landing and existing intact landed service restore
nominal components within the unchanged4s window; exact hull damage remains.
Physical cargo return/exit/reboard proves usable helm without seat healing, and
actual UI Quit persists clean recovery/session markers and locker4/Titan0.

Paired checkpoint **9b5491e** passes all three strict startups and all nine
existing package predicates. All1,545 Windows/Linux payload entries
match; only the source-owned Titan/Player runtime changes, with unrelated typed-node
metadata differences separately inspected. The complete Main test passes against
actual packaged Windows content under pinned Linux Godot, blank directory and
source isolation guard. This proves packaged content under Linux. It does not
qualify native Windows/GPU/device/audio/rendered readability/human/full release.
The prior Jovian engineer admission failure remains unchanged and unqualified.

Main remains10/17. Local destruction/regeneration/cold policy is delivered above; remote crew,
complete role/handling and full craft qualification stay OPEN. Titan remains an
approved modern interpretation, not an authenticated historical reconstruction.
Frozen card, raw results/failed attempts and source bundle are in verified
`/srv/mudds-work/titan-service-20261106/records.tar.gz`; adjacent closeout records
actual publication/cleanup and original02:24:30→03:39:30UTC all-in budget.

### Titan pilot cannon — child 9a DONE

Source **bd6938683**, merged/pushed via **f7f629c85**, gives Titan its approved centre
pilot cannon through the existing command, combat and damage owners. The unchanged
Jovian resource supplies650m range,70 damage and0.62s cooldown. Titan owns
source1110; prior1101..1109 identities and weapon resources are retained. The
centre bore at(0,1.1,-8.9) clears a matched skin/collision recess; complete hull
bounds remain12x18x5m. Normal held FIRE drives actual damage and heat/cycling.

All six selected existing suites pass on the final clean source with guarded
source/cache. The complete ordinary Begin/walk/parcel/chair/start/flight journey
adds a staged production opponent at the real pilot reticle: one held-fire shot
emits one70-damage event, subsequent held fire waits38–39 physics ticks and then
misses without target damage. This staged target does not qualify encounter
discovery. Tests retain same Player, healthy220 hull, real3.4s startup, own-home
landing,90 neutral OFFLINE ticks, locker4/Titan0, physical exit and actual UI Quit
with durable clean recovery/session markers. Direct authority cases cover replay,
self/friendly/world blocking, wrong/unregistered/spoofed/inactive/client sources.
Queued real Titan owner refuses source_unavailable and then unregistered_source,
retiring only its registration while protected health/other sources remain intact.

Fresh paired checkpoint **bd69386** passes three strict startup probes and all
nine existing package predicates. All1,545 Windows/Linux payload
entries match. The complete unchanged-input Main test also passes against the
actual Windows package under pinned Linux Godot, blank directory and source
isolation guard. This is packaged-content proof under Linux. Native Windows,
GPU/device/audio/readability/human and full release gates remain open/NOT_RUN.
The prior Jovian engineer admission failure is unchanged and unqualified here.

Child9b component/service is now delivered above. Complete role/handling and
full craft qualification remain OPEN, followed by broader lifecycle and remote crew. Main stays10/17; this is
an approved modern interpretation, not an authenticated historical reconstruction.
Frozen card, raw results, source bundle and failure records are preserved in
`/srv/mudds-work/titan-cannon-20261106/records.tar.gz`; adjacent closeout records
actual publication/cleanup and original01:58:12→03:13:12UTC all-in budget.

### Titan finite parcel transport and cold custody — DONE in parcel scope

Source **2794cfa4c**, merged/pushed via **27f57a620**, delivers four inert sealed repair-kit
parcels, a supported stern supply locker and compact port hold panel. Normal E
loads at supply and returns at hold; both show current stock. Existing cargo
quantity authority owns the pair; no new mission, reward, healing or shared-stock
mutation. Both quantities and safe on-foot recovery commit together before
success. Stale/duplicate/range/actor/seat/lease/quantity/capacity and write failures
refuse without a second spendable pair. Opaque panels/pedestal have solid collision;
status labels clear the surfaces.

Cold restoration returns the four already committed parcels to locker4/Titan0,
using first-use markers and fresh scoped endpoints rather than additive refill.
Corrupt/missing initialized data and unresolved storage recovery fail closed for
cargo/launch. Actual-file refusal/interruption/corruption tests pass. Other ships'
saved recovery contexts remain verbatim in both durable data and live GameFlow;
new actual-store/Main-startup and packaged checks cover that regression.

Safely docked Titan passenger stand now releases cabin/boarding containment into
ordinary supported on-foot movement. Actual full Main input proof loads2/2,
cycles both chairs, returns4/0 after standing, physically exits/reloads2/2/reenters,
then completes healthy flight, own home landing,90 OFFLINE ticks, return4/0,
physical exit and UI Quit. Moving passenger containment remains intact in flight.
Fresh source and packaged retained profiles confirm clean shutdown/recovery.
The packaged route observes 4,493 supported/capsule-clear walking samples.
Two separate packaged cold processes restore the actual physical2/2 commit to4/0,
repeat Main replacement without duplication and reject old scoped requests.

Core immutable checks at037f5bf73 pass; later label/context changes have focused
proof plus final-source full Main and final packaged replay/cold/captures. Legacy
Jovian cargo passes176 checks on the preceding implementation; its mission/authority
code is unchanged and unrelated recovery preservation is separately proved. The
previous Jovian engineer admission failure remains an unqualified gate, not fixed.
Three strict startups and all nine package predicates pass; all1,545 Win/Linux
payload entries match. Three isolated local packaged panel/cabin views inspected;
Main/native GPU/device/audio/human/art and full craft qualification remain open.
No full-project green claim or new craft count: Main remains10/17.

Verified records, failed candidates, source bundles, profiles and captures:
`/srv/mudds-work/titan-parcels-20261106/records.tar.gz`. Adjacent closeout records
actual publication/cleanup and original00:42:59→01:57:59UTC all-in budget. Owned
branch/worktree/process/scratch cleanup is part of closure. Next dependency-ready
construction at that checkpoint was Titan child9a pilot cannon, now delivered
above. Child9b component/service work remains next.

### Titan's two physical passenger chairs — DONE in local scope

Source **c3ba813d7**, merged/pushed via **8bd3e70f3**, adds two visible, collidable
ordinary chairs at the approved distinct port/starboard anchors. Normal E sits;
E stands into the supported aisle. One existing role ledger owns all three
pilot/passenger identities; the narrow optional seal configuration preserves
existing roster defaults. Duplicate, stale, wrong-identity/frame/anchor/generation
claims refuse without mutation. Passengers gain no helm, weapon, repair, cargo
or specialist navigation action.

The actual component fixture seats two Player bodies, then stands, walks and
reseats them while Titan's controller genuinely translates and rotates. The
normal Main loop physically walks from spawn through hatch/ramp, performs
port/starboard/port sit/stand cycles, then retains the complete pilot departure,
flight, own-home landing, 90 neutral OFFLINE ticks, physical exit and UI Quit.
Independent persistent-profile source run passes 3,672 supported/clear walking
samples and clean shutdown/recovery/session-ended markers, with stable full
source/cache hashes. The identical packaged loop passes 3,671 observations,
OS0/one sentinel/zero diagnostics and durable clean markers from a blank source
directory under the pinned Linux engine. This is not native Windows proof.

**12 selected suites pass 957 checks; the full 13-suite selection is not green.**
Jovian's existing engineer ordinary-interaction and dependent hull-loss-admission
test remains FAIL (8 passes, 2 failures). The untouched f200a993f baseline produces
a byte-identical complete raw log, with stable source/cache; no introduced
regression was observed. That failed gate remains OPEN and is recorded in notes.
Existing Halyard and Bulwark crew-owner checks pass. Source review GO is scoped
to the new Titan passenger behavior, not full release qualification.

Fresh paired checkpoint **c3ba813** passes three strict startups and all nine
package-audit predicates. All 1,541 Windows/Linux entries match: four intended
runtime script changes, 68 typed-node-metadata-only scene changes, no added or
removed paths/UID/class mappings. Three packaged local chair/cabin fixture views
inspected on isolated Xvfb/X11/llvmpipe/Dummy (OS0, one environment V-Sync warning).
This does not close Main readability, art, native GPU, device/audio or human gates.
Remote passengers, cargo, combat, lifecycle and full craft qualification remain
OPEN. The fleet count remains 10/17.

Complete frozen card, failed attempts, source bundle, raw results/profiles and
captures are in verified `/srv/mudds-work/titan-passengers-20261106/records.tar.gz`.
Owned branch/worktree/processes/scratch are removed at closure; adjacent
`closeout.json` records actual hashes and publication. Original 00:11:50→01:11:50UTC
2026-11-06 all-in deadline retained and met.

Next dependency-ready construction child: **Titan's four-parcel loading controls
(proposal child 7)**. Freeze the exact existing cargo authority/item/manifests and
physical panel route, conservation/capacity/remote-refusal checks before work.
Cold custody/persistence remains the separate child 8; no whole cargo completion
is inferred from a loading checkpoint.

### Titan minimum Main pilot loop — DONE in pilot scope

Source **af0199339**, merged and pushed via **fe3455ecc**, adds exactly one live
`titan_provisional` at its own berth.
Normal Begin Shift, the 21-leg station walk, physical hatch/ramp/cabin entry,
helm claim, sealed access, timed 3.4s startup, actual flight, own home landing,
90 neutral OFFLINE ticks and physical cabin/ramp exit pass with the same Player.
The final loop records 204 startup physics ticks and 3,369 supported/capsule-clear
walking observations; actual UI Quit exits 0 and persists clean shutdown/recovery.
The final 12-suite regression matrix passes 1,138 checks with stable source/cache.
The original nine craft remain unchanged. Titan has no offensive combat source.
At that checkpoint passengers were not fitted; local chairs are now delivered
above. Cargo, combat, lifecycle/network and full craft qualification remain open.

The station connector producer now separates the coincident navigation markers
by 1.5m, restoring the valid graph/minimap without changing its edge limits or
moving the berth. Earlier berth qualification did not catch that graph defect.

The same full loop passes against actual Windows packaged content under the
pinned Linux engine from an empty source directory: 3,399 supported/clear walking
observations, actual UI Quit, OS0, zero diagnostics and persisted clean markers.
All 1,541 Windows/Linux payload entries match; the existing nine-predicate package
audit passes. Native Windows execution is not established by this Linux probe.

Actual Main software-rendered capture remains **TIMEOUT / unqualified**: private
Xvfb/X11/Dummy/llvmpipe attempts at 120s and 360s produced no image; the second
last reported startup stage was Routing the station. Both owned process groups
were reaped. This is recorded in the build notes; earlier standalone renders
do not establish current Main readability or native GPU performance.

Original readiness 23:17:40 UTC November 5 and hard deadline
00:17:40 UTC November 6 are unchanged. The complete frozen task card, failed
attempts, raw results and verified source bundle are retained in
`/srv/mudds-work/titan-main-20261106/records.tar.gz`. Owned branch/worktree/processes and scratch are removed; the adjacent
`closeout.json` records archive hashes, publication and the retained visual gate.
The original all-in deadline was retained and met.

The subsequent local passenger child3 is delivered above. Cargo and the
remaining full transport/network scope follow through their own bounded cards.

### Titan own reachable berth — DONE in berth scope

Source **6bb77845f**, pushed via **e3d42b6a8**. Own compatible berth/deck at
(154,.38,38), yaw−90°, plus6m supported connector and default-closed/production-open
spur gate. The new eighth module is registered through the normal world hub;
10berths are discovered while old nine craft placements/compatibility and six
feedback placements stay unchanged. Wrong-tag reserve and rogue audit refusal
pass. Actual Main Player traverses all21 frozen route legs from normal spawn,
reaches the normal-range control and opens the staged Titan hatch:2589 source
observations supported/capsule-clear. Complete closed/deployed shape sweeps,
continuous5m lift and actual inherited20m/.55m camera sphere/arm/near boundary pass.

Final committed matrix176checks/OS0/sentinel1each/diagnostics0/guards stable;
spur default/enabled72checks pass. Windows packaged-content replay from a blank
source directory passes25checks and2562 supported/clear observations; excluded
tests and raw runtime.gd are absent. Three strict startup probes and all nine
paired package-audit predicates pass; full1541-entry Win/Linux raw maps match.
Four authored-module render views inspected at production poses on private
llvmpipe/X11/Dummy (OS0, one environment V-Sync warning). Staged hull image is
fit evidence; at that checkpoint the actual production bay remained empty.
Source/artifact review GO.

Seven checkpoint files are published above. Complete records/source/captures are
in verified `/srv/mudds-work/titan-berth-20261105/records.tar.gz`; owned branch,
worktree/processes and scratch removed. Original22:39:21→23:39:21UTC all-in
budget retained and met. At that checkpoint, the bay was empty and count remained
9/17. Main/pilot composition is now delivered above; full craft/native/human gates
remain OPEN. The coincident navigation endpoint defect found subsequently is
corrected in af0199339 above; that was not proved by the earlier berth checks.

### Titan construction — standalone children1 and2 DONE

**Hull/pilot foundation834cc50a3**, pushed via dded94bda: original editable
12×18×5m hull, exact approved definition/pilot/eye, convex shell/engine collision,
clear cabin volume and inherited spool/thrust/braking/neutral shutdown. Focused
suite40checks PASS; all committed hashes match guarded inputs. Source and two
inspected software-rendered views retained in the verified standalone task archive.

**Physical access3b9f5617c**, pushed via4621bf485: real folding stern ramp,
vertically sliding hatch with roof slot, matching moving collision, continuous
floor and existing cabin frame. Actual Player walks apron→helm→apron after
neutral shutdown; all224 inbound and222 outbound frames supported and capsule
clear, endpoints within5cm. Actual unsupported exterior-access opening and
open/moving-access departure refuse. Focused suite63checks/30.109s, OS0,
sentinel1/diagnostics0/source-and-cache-stable; independent review GO. Closed/open
renders inspected on isolated llvmpipe/X11/Dummy (OS0, one environment V-Sync
warning). Complete raw/source/captures preserved in verified
`/srv/mudds-work/titan-access-20261105/records.tar.gz`; owned branch/worktree and
scratch removed. Original22:22:07→23:22:07UTC all-in budget retained and met.

These are standalone children of the [approved Titan proposal](docs/design/TITAN_IMPLEMENTATION_PROPOSAL.md).
At those standalone checkpoints the count remained 9/17. Reachable berth and
minimum Main pilot/physical exit composition are now delivered above. Passenger,
cargo, weapon, lifecycle and full craft qualification remain OPEN; native
Windows/GPU/human gates remain NOT_RUN.

### Hauler ordinary mass-driver hit, miss and home — PARKED, unaccepted

Final retained source **8c56e9d15**. No source from this attempt is merged and
no checkpoint is published. Actual native **c94f4867f** passes ordinary approach,
boarding, neutral90, departure/clearance and a genuine travelling hit: source1109,
correct weapon/sequence/current target, positive-age advancing flight,26damage
and100→74health. The run then stops after80.504s in `miss_aim`: the caller
asserts terminal+42ticks before waiting. Diagnostics0; every input/process cleaned.
The final Python-only wait-gate fix passes317 tests but has no native run.
Distinct lifetime miss, reverse route, strict home, physical exit, normal Quit
and final nine-predicate package audit remain **NOT_RUN**. Full craft and the
ordinary member remain OPEN. Seven source suites, paired exports/three strict
startups pass on c94; those do not close the missing full journey.

Original20:40:26UTC start and22:10:26UTC all-in deadline retained; one substantive
correction used, with routine observer/float/caller repairs recorded separately.
No time reset, smaller endpoint or automatic successor. Unique source, all raw
runs and exact false-miss/fixed-hit Linux packages are preserved in the verified
`/srv/mudds-work/hauler-weapon-20261105/records.tar.gz` with closeout metadata.
The frozen contract below is retained for audit, not an active assignment.
Next construction selection is Titan proposal child1 (standalone authored hull,
definition and pilot fixture), with a new concrete card required before starting.

**CRAFT-ACCEPT-CINDER-HAULER / travelling pilot weapon member**, reusing the
[existing firing-role map](docs/WEAPON_DEFINITION_CONTRACT.md) and accepted
Hauler admission/home99f2717ee. Deliver its missing executable ordinary caller
and terminal observation, not cargo replay or full craft/eleven-binding closure.

- **Candidate/start:** clean e67299a53; fresh normal Boot/private empty profile,
  ordinary E/18 `CinderHaulerSupplyPilot.INITIAL_GOALS`/actual Dock04 boarding
  and90 neutral ticks. No activity arm/load, state/pose/health write or injected
  shot/packet. Ordinary default pilot input only; no parked route retry.
- **Owners/files:** one high-effort implementer owns existing
  `tools/release/run_native_sortie.py`, `tools/release/test_native_sortie.py`,
  `scripts/diagnostics/native_sortie_observer.gd`,
  `scripts/game/startup_loader.gd`, `tests/startup_cli_privacy_test.gd`.
  Root owns card/commands/package/integration/cleanup; one independent high
  reviewer checks terminal attribution, actual input and complete outcomes.
  No gameplay tuning change or missing-original/crew/remote scope.
- **Literal source-owned route binding:** from actual departed Dock04 use its
  accepted live capture→capture+world-UP60m clearance, then station-local
  (0,120,-200)→(0,30,-75), reaching each at≤2m/≤.5m/s. Query actual complete
  current hull/geometry before each leg; fail a blocker, never teleport or
  substitute another goal. Station coordinates follow the live World transform.
  Brake at the firing point; aim from actual muzzle to the current supported
  moving target, using real mouse and measured motion/lead. Missile-style
  camera or actor pose writes are prohibited. Return through (0,120,-200),
  the same live clearance point and original capture/home path.
- **Hit/miss binding:** actual `ExteriorTargetRange/TargetDrone01`, `DRONE-01`,
  base(-13,7,-95), real moving collider radius2.35m, starts100 health. Exactly
  one accepted real FIRE flight must travel then commit26 once (100→74).
  After normal cooldown, ordinary input aims the same muzzle station-UP;
  passively query its actual .45m-radius/180m swept corridor excluding own hull.
  Exactly one second FIRE flight must genuinely miss/expire after the authored
 1.2s/180m, with health74 unchanged. No fabricated target/empty-space receipt.
  Weapon stage45s from settled firing arrival through both terminals; total
  original CAP300/independent360 remains from process launch, never reset.
- **Source facts:** registered source1109/current Hauler, weapon
  cinder_cargo_mass_driver,180m/26/.70s,150m/s/1.2s/.45m; actual3-slot pool.
  Preserve inherited heat/component/ONLINE/cadence gates. Do not use
  get_last_player_shot_result's launch dictionary as a terminal proof. Passive
  pool bolt_launched/resolved/abandoned callbacks and real authoritative
  terminal ShotRequest/adapter hit context must correlate exact flight/source/
  weapon/sequence; slot identity alone does not establish source attribution.
- **Literal executable command:** `python3 -B tools/release/run_native_sortie.py
  ABS_LINUX_ELF --output /srv/mudds-work/hauler-weapon-20261105/ordinary
  --route hauler-weapon`. Add exactly this opt-in selector under existing
  x11/Dummy/private-input admission; preserve all old selectors/order/defaults.
  Existing native private Xvfb/dummy renderer/abort/input release/reaping stays.
  Normal output result must contain success=true and NATIVE_HAULER_WEAPON_OK
  only after every stage/normal OS0. No rendered/GPU/device/human qualification.
- **Complete checks:** existing full Python native suite; seven full headless
  matrix scopes: startup_cli_privacy_test, cinder_cargo_mass_driver_bolt_test,
  cinder_cargo_hauler_test, weapon_definition_test, live_combat_integration_test,
  combat_resolver_test, main_reentry_quality_test. Pinned Godot4.7.1, Dummy,
  jobs1/timeout300, first import always then never, original marker once,
  raw diagnostics0/OS0/stable source+imports. Compile actual observer via
  startup/privacy preload, without calling instance-only methods on its class.
  Clean paired exports/three strict --startup-check probes/full inventory+
  all nine existing package audit predicates remain required before publication.
- **Proof/close:** one exact immutable source/package, actual PID/input/actor/
  muzzle/target/flight/authority/impact/terminal/home/support/stock/reward/claim
  operand records and normal durable clean close. Root retains verified records
  and unique source; merge/push accepted work, seven repository checkpoint files
  with actual scope notes; exact owned worktree/ref/process/scratch cleanup.
  No validators/schema versions/new evidence family, Downloads or hosted CI.
- **Budget/stop:** readiness costs retained from20:40:26UTC2026-11-05;
 90min all-in estimate/absolute22:10:26UTC deadline. Freeze **three corrections
  total** for this cross-component input/flight/terminal capability, each only
  after concrete cause plus cumulative-cost GO. First unexpected failure stops
  dependent work; final failed correction/deadline parks complete delivery.
  Original input/home sublimits remain:15s/walk goal,12s boarding,15s home
  alignment,120s landing,10s exit,90 neutral OFFLINE observations. No cost or
  correction reset, smaller endpoint or automatic successor. Prior parked
  station/Cinder attempts retain their distinct costs and owner gates.

| Frozen case | Actual action | Expected endpoint | Result |
| --- | --- | --- | --- |
| Physical admission/departure | Normal Boot/E/supported18-goal walk/actual E boarding/neutral90/W departure/live clearance and fixed firing route | Same production Dock04 Hauler/Player/source/default controls, ONLINE/home lease released, healthy hull and unchanged cargo/reward/other claims; real full-hull route queries pass | NOT_RUN |
| Genuine travelling hit | Native FIRE once at actual DRONE-01 with real muzzle/motion aim | One correlated current source1109/weapon/sequence/flight; launch health100, positive-age displaced flight observation before actual terminal; supported adapter commits26 once, health74, no duplicate damage | NOT_RUN |
| Genuine miss/retirement | Wait normal .70s gate; physically aim/query station-UP corridor, native FIRE once | Distinct flight, real positive-age travel then lifetime miss; health74 stable, pool/authority active counts0, no abandonment/resurrection/duplicate, authored weapon/heat behavior retained | NOT_RUN |
| Complete home and delivery | Fixed reverse route, original captured L/strict lease,90 neutral OFFLINE, physical E exit/apron walk/normal UI Quit | Exact occupied dock_04_cargo/root error≤.05m/speed≤.05m/s, supported same Player walk≥1m to accepted apron(8.8,4.18,90); actual OS0/both clean markers/diagnostics0; all source/native/package gates pass, pushed source/checkpoint and owned cleanup complete | NOT_RUN |

Hauler correction1/3 authorized21:57UTC: actual travelling impact reached the
moving target, but the authoritative re-query ended at a rounded surface point
roughly1µm outside its collider and returned a miss. Repair only the runtime
terminal-segment handoff in `travelling_bolt_projectile.gd`, extend the existing
oblique target regression in `cinder_cargo_mass_driver_bolt_test.gd`, and retain
the original range/occlusion/source/faction/once-only damage rules. Observer and
Python timing/representation repairs retain real airborne proof and exact26
once-only damage. The original22:10:26UTC all-in deadline is unchanged; failed
native records remain retained. Full hit/miss/home delivery remains unaccepted; the actual hit later passed but the caller stopped before miss/home.

### Station Reduced Flash ordinary package/UI episode — integrated

Source **e3880319c**, pushed in main **a7538b24e**. Actual packaged ordinary
Boot/E, supported spawn, settings OFF→ON→OFF→ON, unchanged actor/resource
identities and gameplay authority, exact presentation caps, explicit Save and
independent durable settings, normal Exit and both clean markers pass in71.645s;
zero diagnostics and all synthetic inputs/processes cleaned up. Six focused
Godot suites pass on unchanged Godot sources;310 Python checks pass. The store
negative-fixture suite deliberately produces four expected warnings; ordinary
package/startup checks produce none. Paired exports, three strict startup probes
and all nine package audit predicates pass. EXE/ZIP/notes and paired Linux
checkpoint are in builds/. This is property/UI qualification, not pixel,
native Windows/GPU or full COMFORT-FLASH acceptance.

Original start20:17:08UTC and21:32:08UTC all-in deadline retained. Runtime,
package audit, integration and push finished before the deadline; archive and
branch housekeeping overran it. Do not count this as an on-budget completed
sprint or reset its cost. Earlier failures remain in the preserved task archive
and [initial failure record](docs/history/ROADMAP_DELIVERIES.md#station-flash-startup-test-compile-stop-20261105).
No more station scope is opened by this result.

### Cinder remote pilot exterior-body handoff — PARKED, unaccepted

The selected ROLE-CINDER-LOADMASTER pilot-body member stopped on its final
allowed correction. Candidates7a356bd18→a98e3b7ac→677c5c4f2→ae24ec526 remain
unmerged. **No gameplay from this attempt is accepted; no checkpoint exported.**

Final actual client/host ENet run exits1 after16 passing assertions: cabin-body
promotion retirement, trusted fresh generation2 handoff, actual host pilot-anchor
birth, early cargo-authorization refusal, real seat-exit completion, restored
collision and on-floor state. Its next required check fails: the actual support
is Hauler `CinderCargoVisual/BoardingRampSupport`, while the frozen assertion
requires support beneath current Cinder access. Actual body position:
(35.21464,-66.98969,-700). This is a measured support-owner mismatch, not proof
of missing floor, a complete physical handoff or an accepted alternative.

Walking/client binding, post-exit cargo eligibility, stale/foreign input,
ordinary A reboard and all four retirement cuts remain **NOT_RUN**. Initial
7a356's complete remote-body suite passes190 assertions/245.002s with stable
source/import guards and zero diagnostics; it does not qualify the corrected
final candidate. Remaining source suites and every package gate are NOT_RUN.

Three corrections are spent: preserve the existing same-A pilot return (review
found an unconditional boarding refusal), repair two multiline fixture lambda
predicates, then explicitly type three WeakRef declarations under warnings as
errors. No failed predicate, original case, threshold or deadline was waived.
The fixed90-minute budget starts19:27:45UTC and ends20:57:45UTC2026-11-05;
actual failure occurs before the deadline. Closure cost and verified retained
source/results are in the [delivery record](docs/history/ROADMAP_DELIVERIES.md#cinder-pilot-exterior-support-owner-stop-20261105).

**Reopening requires explicit user reprioritization**, retaining all prior cost
and exhausted allowance, plus a bounded reconciliation of the actual supported
Hauler-ramp exit with the original live-exit/Cinder support contract. Establish
whether an actual further supported step is required; do not simply loosen the
support-owner assertion. All original walking, eligibility, replay, pilot return,
retirement, regression and checkpoint cases remain required. No retry or next
implementation is selected by this closure. Parked B passenger work is separate.

### Next delivery chain: remote Cinder pilot and terminal

These are separate members of the existing
[ROLE-CINDER-LOADMASTER contract](docs/ROADMAP_BACKLOG.md#cinder-remote-crew-moving-handback),
not new roadmap IDs. Execute in order only after the recorded selection gates
are satisfied. The first member is now PARKED above; the other members remain
GATED. No readiness resurvey or automatic retry is selected.

| Goal | Player-visible result | Fixed proof endpoint | Dependency / selection state |
| --- | --- | --- | --- |
| Host-authoritative pilot exit and walking body | Remote A leaves the Hauler pilot seat at the occupied Cinder berth and walks the same exterior actor on client and host | Host creates exactly one production body at its actual pilot anchor; real seat-exit completes onto support; authenticated input moves that same body≥1m; client/publication generations agree; host Player/camera stays unchanged. Foreign, duplicate and retired-generation input cannot move/recreate it; lease/source loss and disconnect retire it. Stock/payment unchanged. | Existing live Cinder berth/source/attachment and authenticated pilot grant. PARKED/unaccepted at the support-owner predicate above; six-case contract below remains binding. Parked B passenger exit/readmission is not a prerequisite or a retry authorization. |
| Remote terminal interaction and one conserved transfer | A uses normal terminal E after its physical exit and delivers one existing crate | Real host body passes live exit≤2.5m eligibility; current terminal action reaches existing cargo owner; source/hold2→1, destination0→1, exactly one completion/reward. Duplicate/stale/foreign attempts change neither stock nor payment. Existing120s activity limit retained. | GATED on accepted pilot body handoff and the existing load/clear-gate/dock phases. Readiness alone is not cargo authority. |
| Complete Loadmaster moving-crew journey | A pilots while B uses Loadmaster, then both complete the specified home/rejoin/handback route with the conserved delivery | Every original moving/chair/action/home/owner-loss/standing-rejoin/physical-exit/reuse case passes, all three processes exit0, no diagnostics, within original900s internal/960s outer bounds | GATED on both capabilities above, accepted standing readmission, guest ramp/exit and the missing ordinary caller. Two prerequisite attempts remain PARKED; their explicit reopening conditions still apply. |

The first delivery has this finite case membership. This is the acceptance
contract, **not a claim of execution or a completed start card**:

| Case | Setup/action | Expected observation |
| --- | --- | --- |
| 1. Actual pilot exit | Actual Main, authenticated ENet A, exact current Hauler pilot grant and occupied attached Cinder berth; request ordinary confirmed departure | Exactly one host production Player starts at the actual host pilot anchor and follows existing seat-exit motion; collision restored and floor support established at the live exit. No fixture spawn at the exit or actor teleport. |
| 2. Walk and publication | After physical completion, send fresh authenticated walking input | Same body moves≥1m under host simulation; publication advances with matching client/body generation. Host local Player/camera and stock/payment snapshots remain unchanged. |
| 3. Physical eligibility | Try existing cargo actor authorization before and after completion | No authorization before completion; actual completed body qualifies only under the existing live source/lease/attachment and≤2.5m exit rule. This does not perform or prove a transfer. |
| 4. Rejected ownership/replay and preserved pilot return | Submit foreign-peer input, duplicate departure and old body-generation/stream input; then same A walks to the actual supported boarding hatch and requests normal pilot BOARD | No second body, unauthorized movement, authorization, debit or reward. Replacement generation is authority-issued and retires the old input stream. Legitimate same-A/same-craft reboard obtains one current pilot grant and usable helm; old exterior body/publication/client prediction retire once before the ordinary boarding presentation. |
| 5. Retirement | Separately disconnect A, invalidate the berth lease and remove the current source/attachment | Each cut retires its body, movement authority and publication once; later packets cannot resurrect or authorize it. |
| 6. Integration and delivery | Run complete existing Halyard remote-pilot/body regressions and the new Cinder cases, then clean-commit checkpoint export and isolated startup | Original regression cases pass; each required command exits0 with its exact success marker and zero diagnostics. Package startup exits0 with exactly one STARTUP_MENU_READY_OK. Accepted source is merged/pushed; build notes state the scoped result; owned cleanup completes. |

Implementation owners are GameFlow, NetworkRemoteBodySimulation and the ENet
adapter, with the existing remote-pilot test extended. Freeze exact paths,
commands, per-case limits, remaining correction allowance and absolute≤90-minute
all-in deadline on the selected card **before code**. If that cannot fit, stop
selection and split the production capability; do not quietly omit a case.
No full-role, cargo, native-hardware or general exterior-networking completion
is implied by the pilot-body member.

### Closed work and retained exceptions

| Result | Status / retained boundary | Proof |
| --- | --- | --- |
| Checkpoint duplicate cleanup | 298 verified duplicates removed /50.2GB reclaimed; five permission mismatches retained and three Linux candidates NOT_RUN at cutoff. Remaining cleanup PARKED. | [Accounting, archive and restore checks](docs/history/ROADMAP_DELIVERIES.md#checkpoint-duplicate-cleanup-cutoff-20261105) |
| Jovian distant exterior | Scoped runtime/image/package PASS; complete craft and native qualification OPEN | [Delivery](docs/history/ROADMAP_DELIVERIES.md#jovian-whole-lod-delivered-20261105) |
| Hauler distant exterior | Scoped runtime/image/package PASS; complete craft and native qualification OPEN | [Delivery](docs/history/ROADMAP_DELIVERIES.md#hauler-whole-lod-delivered-20261105) |
| Bomber distant exterior | Scoped runtime/image/package PASS; complete craft and native qualification OPEN | [Delivery](docs/history/ROADMAP_DELIVERIES.md#bomber-whole-lod-delivered-20261105) |
| Shared retained-Main all-nine | Source identity/claim/home/repair scope PASS; ordinary journey/restart/networking OPEN | [Delivery](docs/history/ROADMAP_DELIVERIES.md#main-nine-component-claims-home-qualified-20261105) |
| Bulwark editable source | Scoped handoff/reproduction PASS; gameplay/art/LOD OPEN | [Delivery](docs/history/ROADMAP_DELIVERIES.md#bulwark-editable-source-handoff-accepted-20261105) |
| Player-motion retained images | Nine image hashes match; source/run/inspection binding missing. GATED; no unchanged search or recapture selected. | [Exact missing artifacts and search boundary](docs/history/ROADMAP_DELIVERIES.md#player-motion-retained-binding-stop-20261105) |

These are selection constraints, **not a list of tasks running in parallel**:

| Existing goal/member | Current result or blocker | Condition before further work |
| --- | --- | --- |
| [Cinder Light role-choice card](#cinder-light-choice-current) | DONE 6e15126: exact trade-off, instructions/facts/state fit both states in all six cells; source/PCK/package gates pass | Scoped choice member complete; full normalized roles/craft and native/human gates remain open; prior failures/cost retained |
| [Bulwark whole-craft LOD runtime](docs/history/ROADMAP_DELIVERIES.md#bulwark-lod-cockpit-clearance-stop-20261105) | PARKED: required capture fails two unchanged cockpit-clearance assertions despite source and dimension passes | Log exact failed operands, reconcile original clearance contract, explicitly reprioritize with prior cost/exhausted allowance; no subset acceptance |
| [Halyard whole-craft LOD runtime](docs/history/ROADMAP_DELIVERIES.md#halyard-lod-capture-viewport-stop-20261105) | PARKED: source passes,but captured strip/panel dimensions crop the staged review layout | Explicitly reprioritize exact harness viewport/content scaling;unchanged image/geometry/camera/package gates and prior cost remain |
| [Rime solo access/outbound caller](docs/history/ROADMAP_DELIVERIES.md#rime-solo-outbound-alignment-stop-20261105) | PARKED: consumed look continues after alignment stage changes; four-tick tolerance fails | Measured input cause/correction and explicit reprioritization; no tuning or tolerance change inferred |
| [Cinder remote terminal handoff](docs/ROADMAP_BACKLOG.md#cinder-remote-crew-moving-handback) | Pilot-body attempt is PARKED at the measured support-owner mismatch; terminal transfer remains GATED | Explicit reprioritization plus exact support-contract reconciliation is required before retry; all six cases and prior cost remain; parked B egress remains separate |
| [Eight missing craft baselines](docs/ROADMAP_BACKLOG.md#owner-design-baselines-20261105) | Owner ADOPTED all eight prepared modern designs2026-11-05; Titan minimum pilot loop now brings Main to10/17 | Select dependency-ready build capabilities; no repeat design approval or false construction credit |
| [Halyard fresh-Main re-entry](docs/history/ROADMAP_DELIVERIES.md#halyard-fresh-main-offtree-stop-20261105) | PARKED: off-tree cabin-transform errors during actual HUD Restart Shift; no complete re-entry pass | Focused repair/retry request unanswered; original12:47:51UTC deadline expired. Requires explicit reprioritization, retaining cost and exhausted allowance |
| [Jovian first kit-delivery caller](docs/history/ROADMAP_DELIVERIES.md#jovian-native-caller-pause-epoch-stop-20261105) | PARKED: observer motion epoch jumps across Resume before walking; no movement defect established | Concrete pause/freshness correction and explicit reprioritization; original limits/cost remain |
| [Guided flight-observation caller](docs/history/ROADMAP_DELIVERIES.md#guided-flight-observation-stimulus-stop-20261105) | PARKED: requested120px input observed as about150px; exact cause unmeasured | Demonstrated input-unit cause and explicit reprioritization; no renamed retry |
| [Cinder Light whole-craft LOD](docs/history/ROADMAP_DELIVERIES.md#cinder-light-whole-lod-render-stop-20261105) | PARKED: capture timed out without an image; declared internal watchdog missing | Retry request unanswered and11:12:11UTC deadline expired; explicit reprioritization required |
| [Arrow whole-craft LOD](#arrow-whole-lod-renewal-current) | PARKED8337feec1: all5fullsource/geometry12,374≤25% pass; requireddefaultcapture110s timeout/exit124/marker0/images0 | Cause-backed plan for original fixed capture/cap; no identical warm replay or renderer/material waiver, remaining render/PCK/release NOT_RUN; same01:40→03:10window1/1used/priorcost retained |
| [Zenith modern-airframe LOD](#zenith-modern-lod-current) | DONE09e0ece: complete modern roots/source+PCK234each/render10/package gates pass | Scoped runtime/component member closed; ordinary/native/Player/Main/fullcraft gates remain open; original failures/cost retained |
| [Cinder retained-cabin readmission](docs/history/ROADMAP_DELIVERIES.md#cinder-standing-readmission-initial-chair-stop-20261105) | PARKED: initial Navigator chair Interact fails before rejoin | Diagnose that rejection, preserve landing guard, explicitly reprioritize |
| [Cinder guest egress](docs/history/ROADMAP_DELIVERIES.md#cinder-guest-egress-home-gate-stop-20261105) | PARKED: host home-ramp eligibility fails before guest launch | Satisfy the recorded causal reopening and cumulative-cost conditions |
| [Landed-crew browser entry](docs/history/ROADMAP_DELIVERIES.md#landed-crew-admission-ui-entry-stop-20261105) | PARKED: failed before admission; no joining feature accepted | Satisfy its recorded reopening conditions; no subset pass |

Every parked source/result remains recoverable from its linked delivery record.
Owned branches/worktrees/scratch for the closed attempts are cleaned up. Their
complete routes, failures, original budgets and correction limits stay binding;
a new label or automatic continuation cannot reset them.

Previously accepted [Rime arrival guidance](docs/history/ROADMAP_DELIVERIES.md#rime-arrival-guidance-delivered-20261105),
[retired-world residency](docs/history/ROADMAP_DELIVERIES.md#retired-world-residency-delivered-20261105)
and [Ember passive progress](docs/history/ROADMAP_DELIVERIES.md#ember-passive-progress-delivered-20261105)
remain closed in their recorded scopes. Aurora/Rime settled resume retirement,
Ember Save Progress, Arrow guidance and exported dedicated startup also retain
their accepted scopes. Halyard physical egress and Ember outbound remain parked
at their previously recorded station-spawn and planetary-gravity caller failures.
Do not reselect accepted components or use them to pass an unperformed full journey.

## Read this as a delivery plan

The [canonical backlog](docs/ROADMAP_BACKLOG.md#concrete-child-outcomes)
retains the original requirements and their detailed acceptance contracts.
Its 337 records include containers, definitions and decisions; **337 is not the
number of coding tasks left**. The [36 original outcomes and ten phase gates](docs/ROADMAP_BACKLOG.md#coverage-of-the-original-remaining-outcomes)
remain open. Accepted and failed attempts belong in the
[delivery history](docs/history/ROADMAP_DELIVERIES.md), not in the next-work queue.

Use these three levels:

| Level | What it means | When it closes |
| --- | --- | --- |
| Product outcome | A complete craft, activity, world journey or release requirement | Every named child and its complete integration gate passes |
| Delivery goal | One independently usable game behavior or executable build capability | The fixed player/build action passes, accepted code is merged/pushed, required checkpoint is available and owned cleanup is complete |
| Qualification goal | One named journey, package, hardware or device check | Its original complete cases pass on the declared candidate and environment |

A source map, specification, test fixture or passing component check does not
close a delivery goal for a behavior it has not demonstrated. A completed child
does not close its parent. An unavailable owner decision or device is a named
blocked dependency, not an indefinite coding assignment.

<a id="current-planning-goal-finish-the-executable-breakdown"></a>

## One goal, one result, one stopping point

The existing [337-record backlog](docs/ROADMAP_BACKLOG.md#concrete-child-outcomes)
retains the requirements and their acceptance contracts. The backlog inventory
and goal classification are closed; do not repeat them. Missing acceptance
fields and owner inputs remain blocked as recorded in their contracts. The
records include completed work, broad containers, implementation, qualification
and owner decisions. They are not 337 unfinished coding tasks. The eight delivery groups below organize that scope;
none is an executable assignment.

Select a bounded child or an explicitly named member of its existing contract.
Give independently deliverable behaviors separate cards. Keep the complete
ordinary journey as a required integration goal; smaller checks never replace
it. No implementation may start from “finish the ship”, “improve multiplayer”
or another broad heading.

## How we will work from this roadmap

### Task card required before starting

Keep the selected card in [Current work](#current-work-and-next-selection),
using the existing goal ID and contract. Fill every field before editing code:

```text
Goal / contract: existing ID and exact member; link to its acceptance contract
Result: one observable player behavior or executable build/release result
Candidate / start: source or package, initial state, location and participants
Owner / files: implementer and exact files; reviewer when needed
Dependencies: prerequisite IDs and accepted results; missing input + owner
Cases: complete finite list, with ordered ordinary actions or literal commands
Expected: observable endpoint/value for EACH case, including preserved behavior
Proof: output location, environment and which scope it can establish
Budget: all-in estimate, absolute start/deadline, original test limits
Stop: correction allowance, independent abort, first-failure endpoint
Close: actual versus expected, status, elapsed cost, merge/push/build/cleanup
```

**A link alone does not fill a field.** Resolve the linked contract to its actual
cases and expected observations on the card. Reuse its values and limits; do not
invent numerical thresholds. A case should read “given this state, perform these
actions, observe this result”. Words such as “polished”, “robust”, “usable” or
“all applicable” need the literal observation that makes them pass or fail.

Use this small table for the cases, then fill the last column at closure:

| Case | Initial state and action | Expected result | Actual result and proof |
| --- | --- | --- | --- |
| Each named case | Exact setup and steps/command | Observable endpoint/value and preserved state | NOT_RUN until performed; then measured result and artifact |

### Missing information has an endpoint

| Situation | Required next action | When that action ends |
| --- | --- | --- |
| Contract field missing | Codex supplies that exact field in its existing contract, using a 15–30 minute bounded definition pass | Finite answer recorded, or exact absent value/artifact, completed search boundary and owner recorded; no rolling research |
| Product choice or external resource missing | State the exact question/artifact and its owner using the [existing input contracts](docs/ROADMAP_BACKLOG.md#blocking-decisions-and-resources) | Answer/resource recorded; no inferred approval and no blocked implementation |
| Runtime or ordinary caller missing, but behavior defined | Select its bounded implementation with a fixed check | Implemented result passes that check, or failure is parked; a caller/component check alone cannot qualify the ordinary journey |
| Prerequisite unfinished | Name its existing ID and required result | Dependency actually passes before dependent work launches |
| Earlier attempt parked | Retain its failure, source, cumulative cost and causal reopening condition | Apply the owner allowance reset above where eligible, then satisfy actual causal/dependency conditions and record the renewed allowance and fresh bounded window |

An undefined goal is **BLOCKED definition**; an unavailable choice/resource is
**BLOCKED input**; an unfinished prerequisite is **GATED**. OPEN and UNSCHEDULED
never mean READY. No missing field authorizes an open-ended assignment.

### Fixed budget and failure boundary

Estimate implementation, checks, required checkpoint, integration and cleanup
**together**, at no more than 90 minutes per implementation assignment. Split
larger production capabilities before starting. Full journeys and soaks retain
their original durations; do not shorten them to fit an implementation card.
Default correction allowance is one; freeze it and the absolute deadline first.
For unfinished tasks covered by the latest owner reset, use the renewed
allowance above rather than carrying forward an exhausted historical count.

Stop dependent checks at the first unexpected failure and retain its actual
operands/output. Every correction needs a demonstrated cause and cumulative-cost
decision. **Routine compiler errors and incorrect test assertions are normal
implementation repairs inside the unchanged absolute time budget. They do not
require owner permission or consume the substantive-behavior correction limit.**
They still require a clean candidate and rerunning the complete affected gates;
no check, threshold or endpoint may be dropped to obtain a pass.

Frozen correction allowances apply to substantive production/behavior repairs.
Exhausting the renewed allowance, an unresolved product requirement or the new
window's hard deadline parks the task. New names, branches or smaller subsets
never reset cumulative cost or extend a deadline. The owner reset supersedes
historical allowance/deadline permission barriers; actual causal reopening
conditions and dependencies remain. No dependent check starts before its
prerequisites pass; unrelated defects return to their existing owner. Ask the
user for real product/scope/resource decisions, not approval already supplied
by the reset or approval to repair a mistake in a test.

### What counts as finished

A goal is PASS only when **every frozen case passes in the declared scope**,
accepted changes are merged and pushed, any required playable checkpoint is in
`builds/windows/`, and owned branches/worktrees/processes/scratch are cleaned.
Preserve unique rejected source and results before deleting their task refs.
Report retained exceptions. An unfinished task closes as FAIL, BLOCKED or PARKED
with the exact next input/reopening condition; do not quietly move to another
branch. No automatic successor is scheduled by closing a card.

Source tests establish their source scope; staged setup does not establish
ordinary access, and Linux/software rendering does not establish native Windows
or target-GPU performance. Required physical-device and human checks stay open
until performed, subject to the recorded owner exclusions. A completed definition
or child never closes an unperformed gameplay journey or its parent container.

Progress reports use **goal → player/build result → status → proof → blocker →
elapsed cost → next action**. Definitions, validators, test counts and commits
are not a project percentage. Do not invent a finish date from the row count.

## What finishing means

The full original scope is retained. A smaller release would require an explicit
scope decision; this plan does not make one.

| Delivery | Concrete finish line | Canonical goals |
| --- | --- | --- |
| Complete game loop and station | Final-package Guided 3/3, original all-nine/54-waypoint Sandbox/recovery 1/1 and original Settings/re-entry 1/1; all nine named station branches physically usable, required interactions/revisit complete | [Core and station proof](docs/ROADMAP_BACKLOG.md#proof-core) |
| All 17 craft | All twelve originals plus five modern additions exist; each passes its specified boarding, flight, actual functions, damage/recovery, strict home landing/exit/reuse, cross-craft and Main re-entry checks | [Craft proof and missing specifications](docs/ROADMAP_BACKLOG.md#proof-craft) |
| Combat and twelve activities | Real player weapons achieve the named encounter results; every activity completes its actual objective, durable result and usable home return; all twelve required ten-run repeats and Hulk revisit pass | [Combat](docs/ROADMAP_BACKLOG.md#proof-combat), [activity proof](docs/ROADMAP_BACKLOG.md#proof-activity) |
| Three worlds and shared travel | Complete Ember, Aurora and Rime canonical physical round trips, required survey/reward/save/abandonment outcomes and all 21 explicitly named shared-world cases | [World proof](docs/ROADMAP_BACKLOG.md#proof-world) |
| Supported multiplayer | Complete server/two-client baseline and remaining role/helm/actor/browser/reconnect cases; original 30-minute session with required adverse networking; chosen supported capacity qualified | [Multiplayer proof](docs/ROADMAP_BACKLOG.md#proof-network) |
| Durable recovery | Named real-file interruptions restart in the settled supported state, preserve accepted progress/debt, pay once and permit ordinary continuation; migration/corrupt/unsupported data handled correctly | [Recovery proof](docs/ROADMAP_BACKLOG.md#proof-recovery) |
| Presentation and hardware quality | Existing 13 capture sets/143 PNGs reviewed; required UI/device/comfort/audio cases pass; representative actual hardware meets declared performance budgets | [Quality proof](docs/ROADMAP_BACKLOG.md#proof-quality) |
| Ship the exact candidate | Unfiltered local matrix, required ordinary routes, packages/install transactions, rights, trusted signing and authorized downloadable-byte identity pass on one integrated candidate | [Release proof](docs/ROADMAP_BACKLOG.md#proof-release) |

Parents 3/27 share the same 21 world cases; 6/35 share one final matrix; 11/21
share the damage work. Breach/Torpedo combat and activity journeys are reused,
not counted as duplicate deliveries. [All 36 promises and ten gates](docs/ROADMAP_BACKLOG.md#coverage-of-the-original-remaining-outcomes).

[Final defect reconciliation](docs/ROADMAP_BACKLOG.md#final-candidate-defect-inventory)
now specifies the existing ledger/result inputs, candidate build-note inventory
and exact blocking verdict. Actual candidate review and implementation/qualification
remain open; zero known bugs alone cannot pass unfinished release journeys.

[Torrent remaining damage](docs/ROADMAP_BACKLOG.md#torrent-remaining-contact-repair-contract)
now fixes hit budgets and actual component consumers. It also identifies the
missing legitimate return path after wing/engine failure: the defender phase
blocks landing, so those cases cannot yet be selected for execution.

Existing [docking recovery](docs/ROADMAP_BACKLOG.md#installed-recovery-exact-cuts),
[Halyard engineer](docs/ROADMAP_BACKLOG.md#halyard-engineer-moving-return),
[Zenith contact/repair](docs/ROADMAP_BACKLOG.md#zenith-remaining-contact-repair-contract)
and [caption episode](docs/ROADMAP_BACKLOG.md#caption-ordinary-episode-contract)
contracts already define their acceptance fields. Their remaining work is the
named implementation and qualification, with parked prerequisites preserved;
do not restart those definition surveys from stale status wording.

[Packaged Ember abandonment](docs/ROADMAP_BACKLOG.md#ember-packaged-physical-abandon-contract)
now names the real pause-menu action, incomplete checkpoint/data checks and
physical home/reuse endpoint. Its normal Save integration and complete input
caller remain missing; the parked outbound gate remains a prerequisite.

[Exported dedicated authority](docs/ROADMAP_BACKLOG.md#packaged-dedicated-authority-contract)
now has a concrete Boot/CLI, listening, orderly one-session exit and packaged
two-client acceptance contract. The accepted source harness remains narrower;
normal Boot launch and optional orderly session exit are delivered on24ed6bc86;
packaged gameplay participation and full qualification remain open.

## Selecting work after the breakdown

Select one ready delivery or qualification goal from an existing row; fill its
card before editing or running checks. A broad craft/activity/world container is never one assignment. Follow
literal prerequisite IDs; independent ready capabilities may run in parallel
with disjoint ownership. A parked task needs its recorded causal reopening
condition and cumulative-cost decision before selection. Apply the owner reset
above to historical exhausted allowances and expired windows; it supplies that
authorization without another permission question.

Close each assignment before moving on: actual result and proof, merge/push
accepted changes, required playable checkpoint, and owned branch/worktree/process
cleanup. Preserve unique rejected source without merging it. Report retained
exceptions explicitly. A new failure belongs to its existing goal; it does not
automatically enlarge the current task.

## Validation and final release

Automated Godot always uses Dummy audio, headless or private Xvfb with explicit
x11. Audible output requires authorization. GitHub Actions remains disabled.
Native Windows execution and mandatory human review remain owner-excluded;
unperformed facts stay NOT_RUN. Applicable Linux/native GPU/device/audio gates
remain; simulated checks cannot supply physical measurements.

The final exit is one accepted candidate with zeroP0/P1, explicitP2 dispositions,
required complete ordinary journeys and unfiltered local matrix, matching
installable artifacts, settled rights/signatures and authorized downloaded-byte
identity. All [ten phase exits](docs/ROADMAP_BACKLOG.md#original-phase-gates-and-completion)
remain binding. Missing design decisions or hardware access stay named blockers;
they do not become indefinite implementation tasks.
