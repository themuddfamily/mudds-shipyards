extends SceneTree

const NativeSortieObserverType := preload("res://scripts/diagnostics/native_sortie_observer.gd")
const StartupLoaderType := preload("res://scripts/game/startup_loader.gd")

class TitleHUD extends Control:
	var _intro_start_button: Button

var _failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_dedicated_server_admission()
	_test_settings_restart_admission()
	for route: String in ["station-flash", "crew-recovery", "zenith-torrent-handback", "zenith-return-reuse", "hauler-supply", "patrol-relay-home", "race-home", "heavy-breach", "courier-withdraw-distance", "courier-escorted-withdrawal", "courier-withdraw-phase", "courier-escape", "courier-intercept", "arrow-return-reuse", "torrent-return-reuse", "torrent-damaged-return", "torrent-arrow-handoff", "life-tow", "life-gantry", "life-arm", "life-patrol", "beacon-entry", "beacon-settlement", "beacon-home", "hauler-weapon"]:
		var life_args := PackedStringArray(["--native-sortie-observer=" + route])
		_check(StartupLoaderType.native_sortie_request(life_args, "X11", "Dummy", true).accepted,
			"%s explicitly admits only the silent private X11 observer" % route)
		for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
			_check(not StartupLoaderType.native_sortie_request(life_args, row[0], row[1], row[2]).accepted,
				"%s requires private X11 and Dummy audio" % route)
		for conflict: String in ["--native-sortie-observer=station-flash", "--native-sortie-observer=crew-recovery", "--native-sortie-observer=zenith-torrent-handback", "--native-sortie-observer=hauler-supply", "--native-sortie-observer=patrol-relay-home", "--native-sortie-observer=race-home", "--native-sortie-observer=heavy-breach", "--native-sortie-observer=courier-withdraw-distance", "--native-sortie-observer=courier-escorted-withdrawal", "--native-sortie-observer=courier-withdraw-phase", "--native-sortie-observer=courier-escape", "--native-sortie-observer=courier-intercept", "--native-sortie-observer=beacon-home", "--native-sortie-observer=arrow-return-reuse", "--native-sortie-observer=torrent-return-reuse", "--native-sortie-observer=torrent-damaged-return", "--native-sortie-observer=torrent-arrow-handoff", "--native-sortie-observer=beacon-settlement", "--native-sortie-observer=beacon-entry", "--native-sortie-observer", "--native-sortie-observer=life-tow", "--native-sortie-observer=life-gantry", "--native-sortie-observer=life-arm", "--native-sortie-observer=life-patrol", "--native-sortie-observer=habitat-restart", "--native-sortie-observer=habitat-loop", "--native-sortie-observer=sandbox-walk", "--native-sortie-observer=sandbox", "--native-sortie-observer=ember", "--native-sortie-observer=hulk-arrival", "--native-sortie-observer=hulk-breaker", "--native-sortie-observer=hulk-home", "--startup-check", "--frame-capture", "--version", "--help", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm", "--native-sortie-observer=hauler-weapon"]:
			var conflicting := life_args.duplicate()
			conflicting.append(conflict)
			_check(not StartupLoaderType.native_sortie_request(conflicting, "X11", "Dummy", true).accepted,
				"%s rejects duplicate or competing mode: %s" % [route, conflict])
		for malformed: String in ["--native-sortie-observer=Station-flash", "--native-sortie-observer=station-flash-extra", "--native-sortie-observer=station-flash=", "--native-sortie-observer station-flash", "--native-sortie-observer=Crew-recovery", "--native-sortie-observer=crew-recovery-extra", "--native-sortie-observer=crew-recovery=", "--native-sortie-observer crew-recovery", "--native-sortie-observer=Zenith-torrent-handback", "--native-sortie-observer=zenith-torrent-handback-extra", "--native-sortie-observer=zenith-torrent-handback=", "--native-sortie-observer zenith-torrent-handback", "--native-sortie-observer=Torrent-arrow-handoff", "--native-sortie-observer=torrent-arrow-handoff-extra", "--native-sortie-observer=torrent-arrow-handoff=", "--native-sortie-observer torrent-arrow-handoff", "--native-sortie-observer=Torrent-damaged-return", "--native-sortie-observer=torrent-damaged-return-extra", "--native-sortie-observer=torrent-damaged-return=", "--native-sortie-observer torrent-damaged-return", "--native-sortie-observer=Hauler-supply", "--native-sortie-observer=hauler-supply-extra", "--native-sortie-observer=hauler-supply=", "--native-sortie-observer hauler-supply", "--native-sortie-observer=Patrol-relay-home", "--native-sortie-observer=patrol-relay-home-extra", "--native-sortie-observer=patrol-relay-home=", "--native-sortie-observer patrol-relay-home", "--native-sortie-observer=Race-home", "--native-sortie-observer=race-home-extra", "--native-sortie-observer=race-home=", "--native-sortie-observer race-home", "--native-sortie-observer=Heavy-breach", "--native-sortie-observer=heavy-breach-extra", "--native-sortie-observer=heavy-breach=", "--native-sortie-observer heavy-breach", "--native-sortie-observer=Courier-withdraw-distance", "--native-sortie-observer=courier-withdraw-distance-extra", "--native-sortie-observer=courier-withdraw-distance=", "--native-sortie-observer courier-withdraw-distance", "--native-sortie-observer=Courier-escorted-withdrawal", "--native-sortie-observer=courier-escorted-withdrawal-extra", "--native-sortie-observer=courier-escorted-withdrawal=", "--native-sortie-observer courier-escorted-withdrawal", "--native-sortie-observer=Courier-withdraw-phase", "--native-sortie-observer=courier-withdraw-phase-extra", "--native-sortie-observer=courier-withdraw-phase=", "--native-sortie-observer courier-withdraw-phase", "--native-sortie-observer=Courier-escape", "--native-sortie-observer=courier-escape-extra", "--native-sortie-observer=courier-escape=", "--native-sortie-observer courier-escape", "--native-sortie-observer=Courier-intercept", "--native-sortie-observer=courier-intercept-extra", "--native-sortie-observer=courier-intercept=", "--native-sortie-observer courier-intercept", "--native-sortie-observer=Beacon-home", "--native-sortie-observer=beacon-home-extra", "--native-sortie-observer=beacon-home=", "--native-sortie-observer beacon-home", "--native-sortie-observer=Torrent-return-reuse", "--native-sortie-observer=torrent-return-reuse-extra", "--native-sortie-observer=torrent-return-reuse=", "--native-sortie-observer torrent-return-reuse", "--native-sortie-observer=Arrow-return-reuse", "--native-sortie-observer=arrow-return-reuse-extra", "--native-sortie-observer=arrow-return-reuse=", "--native-sortie-observer arrow-return-reuse", "--native-sortie-observer=Beacon-settlement", "--native-sortie-observer=beacon-settlement-extra", "--native-sortie-observer=beacon-settlement=", "--native-sortie-observer beacon-settlement", "--native-sortie-observer=Beacon-entry", "--native-sortie-observer=beacon-entry-extra", "--native-sortie-observer=beacon-entry=", "--native-sortie-observer beacon-entry", "--native-sortie-observer=Life-patrol", "--native-sortie-observer=life-patrol-extra", "--native-sortie-observer=life-patrol=", "--native-sortie-observer life-patrol","--native-sortie-observer=Life-arm", "--native-sortie-observer=life-arm-extra", "--native-sortie-observer=life-arm=", "--native-sortie-observer life-arm", "--native-sortie-observer=Life-tow", "--native-sortie-observer=Life-gantry", "--native-sortie-observer=life-gantry-extra", "--native-sortie-observer=life-gantry=", "--native-sortie-observer life-gantry", "--native-sortie-observer=life-tow-extra", "--native-sortie-observer=life-tow=", "--native-sortie-observer life-tow", "--native-sortie-observer=Hauler-weapon", "--native-sortie-observer=hauler-weapon-extra", "--native-sortie-observer=hauler-weapon=", "--native-sortie-observer hauler-weapon"]:
			_check(not StartupLoaderType.native_sortie_request(PackedStringArray([malformed]), "X11", "Dummy", true).accepted,
				"%s rejects malformed observer selector: %s" % [route, malformed])
	var native_args := PackedStringArray(["--native-sortie-observer"])
	_check(not StartupLoaderType.native_sortie_request(PackedStringArray(), "X11", "Dummy", true).requested,
		"ordinary Boot leaves the native sortie observer unloaded")
	_check(StartupLoaderType.native_sortie_request(native_args, "X11", "Dummy", true).accepted,
		"native sortie observation admits the explicit silent private X11 route")
	var sandbox_args := PackedStringArray(["--native-sortie-observer=sandbox-walk"])
	_check(StartupLoaderType.native_sortie_request(sandbox_args, "X11", "Dummy", true).accepted,
		"scoped station walking uses the same explicit private observer admission")
	var hulk_arrival_args := PackedStringArray(["--native-sortie-observer=hulk-arrival"])
	_check(StartupLoaderType.native_sortie_request(hulk_arrival_args, "X11", "Dummy", true).accepted,
		"HULK arrival explicitly admits the same silent private OS-input route")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(hulk_arrival_args, row[0], row[1], row[2]).accepted,
			"HULK arrival preserves private X11 and Dummy admission")
	for conflict in ["--native-sortie-observer", "--native-sortie-observer=hulk-arrival", "--native-sortie-observer=sandbox", "--startup-check", "--frame-capture", "--version", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var conflicting := hulk_arrival_args.duplicate()
		conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(conflicting, "X11", "Dummy", true).accepted,
			"HULK arrival rejects duplicate or competing mode: %s" % conflict)
	var hulk_breaker_args := PackedStringArray(["--native-sortie-observer=hulk-breaker"])
	_check(StartupLoaderType.native_sortie_request(hulk_breaker_args, "X11", "Dummy", true).accepted,
		"HULK breaker explicitly admits the same silent private OS-input route")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(hulk_breaker_args, row[0], row[1], row[2]).accepted,
			"HULK breaker preserves private X11 and Dummy admission")
	for conflict in ["--native-sortie-observer", "--native-sortie-observer=hulk-arrival", "--native-sortie-observer=hulk-breaker", "--native-sortie-observer=sandbox", "--startup-check", "--frame-capture", "--version", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var breaker_conflicting: PackedStringArray = hulk_breaker_args.duplicate()
		breaker_conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(breaker_conflicting, "X11", "Dummy", true).accepted,
			"HULK breaker rejects duplicate or competing mode: %s" % conflict)
	var hulk_home_args := PackedStringArray(["--native-sortie-observer=hulk-home"])
	_check(StartupLoaderType.native_sortie_request(hulk_home_args, "X11", "Dummy", true).accepted,
		"HULK home explicitly admits the same silent private OS-input route")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(hulk_home_args, row[0], row[1], row[2]).accepted,
			"HULK home preserves private X11 and Dummy admission")
	for conflict in ["--native-sortie-observer", "--native-sortie-observer=hulk-arrival", "--native-sortie-observer=hulk-breaker", "--native-sortie-observer=hulk-home", "--native-sortie-observer=sandbox", "--startup-check", "--frame-capture", "--version", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var home_conflicting: PackedStringArray = hulk_home_args.duplicate()
		home_conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(home_conflicting, "X11", "Dummy", true).accepted,
			"HULK home rejects duplicate or competing mode: %s" % conflict)
	var ember_observer_args := PackedStringArray(["--native-sortie-observer=ember"])
	_check(StartupLoaderType.native_sortie_request(ember_observer_args, "X11", "Dummy", true).accepted,
		"Ember observation admits only the same silent private X11 route")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(ember_observer_args, row[0], row[1], row[2]).accepted,
			"Ember preserves private X11 and Dummy admission")
	for conflict in ["--native-sortie-observer", "--native-sortie-observer=ember", "--native-sortie-observer=sandbox-walk", "--native-sortie-observer=sandbox", "--native-sortie-observer=hulk-arrival", "--native-sortie-observer=hulk-breaker", "--native-sortie-observer=hulk-home", "--startup-check", "--frame-capture", "--version", "--help", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var ember_conflicting := ember_observer_args.duplicate()
		ember_conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(ember_conflicting, "X11", "Dummy", true).accepted,
			"Ember rejects duplicate or competing mode: %s" % conflict)
	for malformed in ["--native-sortie-observer=Ember", "--native-sortie-observer=ember-extra", "--native-sortie-observer=ember=", "--native-sortie-observer ember"]:
		_check(not StartupLoaderType.native_sortie_request(PackedStringArray([malformed]), "X11", "Dummy", true).accepted,
			"Ember rejects malformed selector: %s" % malformed)
	var habitat_args := PackedStringArray(["--native-sortie-observer=habitat-loop"])
	_check(StartupLoaderType.native_sortie_request(habitat_args, "X11", "Dummy", true).accepted,
		"Habitat loop admits explicit silent private OS input")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(habitat_args, row[0], row[1], row[2]).accepted,
			"Habitat loop preserves private X11 and Dummy admission")
	for conflict in ["--native-sortie-observer", "--native-sortie-observer=habitat-loop", "--native-sortie-observer=sandbox", "--native-sortie-observer=ember", "--native-sortie-observer=hulk-home", "--startup-check", "--frame-capture", "--version", "--help", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var habitat_conflicting := habitat_args.duplicate()
		habitat_conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(habitat_conflicting, "X11", "Dummy", true).accepted,
			"Habitat loop rejects duplicate or competing mode: %s" % conflict)
	for malformed in ["--native-sortie-observer=Habitat-loop", "--native-sortie-observer=habitat-loop-extra", "--native-sortie-observer=habitat-loop=", "--native-sortie-observer habitat-loop"]:
		_check(not StartupLoaderType.native_sortie_request(PackedStringArray([malformed]), "X11", "Dummy", true).accepted,
			"Habitat loop rejects malformed selector: %s" % malformed)
	var restart_args := PackedStringArray(["--native-sortie-observer=habitat-restart"])
	_check(StartupLoaderType.native_sortie_request(restart_args, "X11", "Dummy", true).accepted,
		"Habitat restart admits explicit silent private OS input")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(restart_args, row[0], row[1], row[2]).accepted,
			"Habitat restart preserves private X11 and Dummy admission")
	for conflict: String in ["--native-sortie-observer", "--native-sortie-observer=habitat-restart", "--native-sortie-observer=habitat-loop", "--native-sortie-observer=sandbox", "--native-sortie-observer=ember", "--native-sortie-observer=hulk-home", "--startup-check", "--frame-capture", "--version", "--help", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var restart_conflicting: PackedStringArray = restart_args.duplicate()
		restart_conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(restart_conflicting, "X11", "Dummy", true).accepted,
			"Habitat restart rejects duplicate or competing mode: %s" % conflict)
	for malformed: String in ["--native-sortie-observer=Habitat-restart", "--native-sortie-observer=habitat-restart-extra", "--native-sortie-observer=habitat-restart=", "--native-sortie-observer habitat-restart"]:
		_check(not StartupLoaderType.native_sortie_request(PackedStringArray([malformed]), "X11", "Dummy", true).accepted,
			"Habitat restart rejects malformed selector: %s" % malformed)
	var supply_args := PackedStringArray(["--native-sortie-observer=cinder-supply"])
	_check(StartupLoaderType.native_sortie_request(supply_args, "X11", "Dummy", true).accepted,
		"Cinder supply observation admits the owned silent ordinary OS-input route")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(supply_args, row[0], row[1], row[2]).accepted,
			"Cinder supply preserves display, audio and private input admission")
	for conflict: String in ["--native-sortie-observer=cinder-supply", "--native-sortie-observer", "--startup-check", "--support-info"]:
		var supply_conflicting: PackedStringArray = supply_args.duplicate()
		supply_conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(supply_conflicting, "X11", "Dummy", true).accepted,
			"Cinder supply rejects duplicate or competing startup selectors")
	var fleet_args := PackedStringArray(["--native-sortie-observer=sandbox"])
	_check(StartupLoaderType.native_sortie_request(fleet_args, "X11", "Dummy", true).accepted,
		"full Sandbox observation admits only the same silent private input route")
	for row: Array in [["headless", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(fleet_args, row[0], row[1], row[2]).accepted,
			"full Sandbox preserves private display and silent audio admission")
	_check(not StartupLoaderType.native_sortie_request(sandbox_args, "X11", "Dummy", false).accepted,
		"station walking cannot enable telemetry on an unowned display")
	_check(not StartupLoaderType.native_sortie_request(PackedStringArray([
		"--native-sortie-observer", "--native-sortie-observer=sandbox-walk"]), "X11", "Dummy", true).accepted,
		"two observer routes cannot compete")
	for row: Array in [["headless", "Dummy", true], ["wayland", "Dummy", true], ["X11", "PulseAudio", true], ["X11", "Dummy", false]]:
		_check(not StartupLoaderType.native_sortie_request(native_args, row[0], row[1], row[2]).accepted,
			"native observer rejects unsupported display/audio/ownership")
	for conflict in ["--native-sortie-observer", "--startup-check", "--frame-capture", "--version", "--support-info", "--support-export", "--reflection-reentry-check", "--in-world-interruption-stage=arm"]:
		var conflicting := native_args.duplicate()
		conflicting.append(conflict)
		_check(not StartupLoaderType.native_sortie_request(conflicting, "X11", "Dummy", true).accepted,
			"native observer rejects duplicate or competing mode: %s" % conflict)
	_check(not StartupLoaderType.native_sortie_request(PackedStringArray(["--native-sortie-observer=wrong"]), "X11", "Dummy", true).accepted,
		"native observer rejects malformed selector")
	for script_path in [
		"res://scripts/diagnostics/runtime_settings_restart_probe.gd",
		"res://scripts/diagnostics/native_sortie_observer.gd",
		"res://scripts/game/game_flow.gd",
		"res://scripts/world/shipyard_world.gd",
		"res://scripts/ships/hero_ship.gd",
	]:
		_check(not ResourceLoader.has_cached(script_path),
			"early Boot and CLI compilation leaves %s for the Main worker" % script_path.get_file())
	var reflection_args := PackedStringArray(["--reflection-reentry-check"])
	_check(not StartupLoaderType.reflection_reentry_probe_request(PackedStringArray(), "X11", "Dummy", "forward_plus", true, 4096).requested,
		"ordinary Boot does not opt into the packaged reflection lifecycle check")
	_check(StartupLoaderType.reflection_reentry_probe_request(reflection_args, "X11", "Dummy", "forward_plus", true, 4096).accepted,
		"packaged reflection lifecycle admits exact isolated rendered diagnostic inputs")
	for row: Array in [["headless", "Dummy", "forward_plus", true, 4096], ["X11", "PulseAudio", "forward_plus", true, 4096],
		["X11", "Dummy", "gl_compatibility", true, 4096], ["X11", "Dummy", "forward_plus", false, 4096], ["X11", "Dummy", "forward_plus", true, 256]]:
		_check(not StartupLoaderType.reflection_reentry_probe_request(reflection_args, row[0], row[1], row[2], row[3], row[4]).accepted,
			"reflection lifecycle refuses unsupported renderer/audio/profile/capacity input")
	for conflict in ["--reflection-reentry-check", "--startup-check", "--frame-capture", "--version", "--support-info", "--support-export", "--in-world-interruption-stage=arm"]:
		var conflicting := reflection_args.duplicate()
		conflicting.append(conflict)
		_check(not StartupLoaderType.reflection_reentry_probe_request(conflicting, "X11", "Dummy", "forward_plus", true, 4096).accepted,
			"reflection lifecycle refuses duplicate or competing modes: %s" % conflict)
	var probe_args := PackedStringArray(["--in-world-interruption-stage=arm"])
	_check(not bool(StartupLoaderType.in_world_probe_request(PackedStringArray(), "headless", "Dummy").requested),
		"ordinary boot does not opt into the in-world fixture")
	_check(bool(StartupLoaderType.in_world_probe_request(probe_args, "headless", "Dummy").accepted),
		"one explicit headless Dummy arm stage is admitted")
	_check(StartupLoaderType.in_world_probe_request(probe_args, "headless", "Dummy").recovery_context == "pilot",
		"omitted recovery context keeps the existing pilot contract")
	_check(StartupLoaderType.in_world_probe_request(probe_args, "headless", "Dummy").activity == "convoy",
		"omitted activity keeps the existing convoy contract")
	var beacon_args := probe_args.duplicate()
	beacon_args.append("--in-world-interruption-activity=beacon")
	_check(StartupLoaderType.in_world_probe_request(beacon_args, "headless", "Dummy").accepted,
		"the beacon interruption selector admits the supported pilot context")
	for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
		var unsupported := beacon_args.duplicate()
		unsupported.append("--in-world-interruption-context=" + context)
		_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
			"beacon refuses unsupported context before Main loading: %s" % context)
	var scan_args := PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=scan"])
	_check(StartupLoaderType.in_world_probe_request(scan_args, "headless", "Dummy").accepted,
		"scan interruption admits its supported pilot recovery")
	for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
		var unsupported := scan_args.duplicate()
		unsupported.append("--in-world-interruption-context=" + context)
		_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
			"scan refuses unsupported context before Main loading: %s" % context)
	_check(not StartupLoaderType.in_world_probe_request(scan_args, "x11", "Dummy").accepted
		and not StartupLoaderType.in_world_probe_request(scan_args, "headless", "PulseAudio").accepted,
		"scan refuses active display or audible driver before Main loading")
	var mining_args := PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=mining"])
	_check(StartupLoaderType.in_world_probe_request(mining_args, "headless", "Dummy").accepted,
		"the mining interruption selector admits the supported pilot context")
	for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
		var unsupported := mining_args.duplicate()
		unsupported.append("--in-world-interruption-context=" + context)
		_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
			"mining refuses unsupported context before Main loading: %s" % context)
	_check(not StartupLoaderType.in_world_probe_request(mining_args, "x11", "Dummy").accepted
		and not StartupLoaderType.in_world_probe_request(mining_args, "headless", "PulseAudio").accepted,
		"mining refuses an active display or audible driver before Main loading")
	var hulk_args := PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=hulk"])
	_check(StartupLoaderType.in_world_probe_request(hulk_args, "headless", "Dummy").accepted,
		"hulk interruption admits its supported pilot recovery")
	for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
		var unsupported := hulk_args.duplicate()
		unsupported.append("--in-world-interruption-context=" + context)
		_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
			"hulk refuses unsupported context before Main loading: %s" % context)
	_check(not StartupLoaderType.in_world_probe_request(hulk_args, "x11", "Dummy").accepted
		and not StartupLoaderType.in_world_probe_request(hulk_args, "headless", "PulseAudio").accepted,
		"hulk refuses active display and audible driver before Main loading")
	for breach_stage in ["arm", "resume"]:
		var breach_args := PackedStringArray(["--in-world-interruption-stage=" + breach_stage, "--in-world-interruption-activity=breach"])
		_check(StartupLoaderType.in_world_probe_request(breach_args, "headless", "Dummy").accepted,
			"Heavy Breach admits its explicit silent terminal recovery stage: %s" % breach_stage)
		for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
			var unsupported := breach_args.duplicate()
			unsupported.append("--in-world-interruption-context=" + context)
			_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
				"Heavy Breach refuses unsupported recovery context: %s" % context)
		_check(not StartupLoaderType.in_world_probe_request(breach_args, "X11", "Dummy").accepted
			and not StartupLoaderType.in_world_probe_request(breach_args, "headless", "PulseAudio").accepted
			and not StartupLoaderType.in_world_probe_request(breach_args, "headless", "Dummy", true).accepted,
			"Heavy Breach preserves silent headless admission and rejects private engineer widening")
	var ember_args := PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=ember"])
	_check(StartupLoaderType.in_world_probe_request(ember_args, "headless", "Dummy").accepted,
		"ember interruption admits its supported pilot recovery")
	for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
		var unsupported := ember_args.duplicate()
		unsupported.append("--in-world-interruption-context=" + context)
		_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
			"ember refuses unsupported context before Main loading: %s" % context)
	_check(not StartupLoaderType.in_world_probe_request(ember_args, "x11", "Dummy").accepted
		and not StartupLoaderType.in_world_probe_request(ember_args, "headless", "PulseAudio").accepted,
		"ember refuses active display and audible driver before Main loading")
	for malformed in [
		PackedStringArray(["--in-world-interruption-activity=ember"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=ember", "--in-world-interruption-activity=ember"]),
	]:
		_check(not StartupLoaderType.in_world_probe_request(malformed, "headless", "Dummy").accepted,
			"Ember refuses a missing stage or duplicate selector before Main loading")
	for abandon_stage: String in ["arm", "resume"]:
		var abandon_args := PackedStringArray(["--in-world-interruption-stage=" + abandon_stage,
			"--in-world-interruption-activity=ember-abandon"])
		var abandon_request := StartupLoaderType.in_world_probe_request(abandon_args, "headless", "Dummy")
		_check(bool(abandon_request.get("accepted", false))
			and abandon_request.get("activity") == "ember-abandon"
			and abandon_request.get("stage") == abandon_stage
			and abandon_request.get("recovery_context") == "pilot",
			"ember-abandon %s admits only its exact silent pilot selector" % abandon_stage)
		for abandon_context: String in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
			var wrong_context := abandon_args.duplicate()
			wrong_context.append("--in-world-interruption-context=" + abandon_context)
			_check(not StartupLoaderType.in_world_probe_request(wrong_context, "headless", "Dummy").accepted,
				"ember-abandon refuses unsupported context %s" % abandon_context)
		for abandon_display: String in ["X11", "x11", "wayland", ""]:
			_check(not StartupLoaderType.in_world_probe_request(abandon_args, abandon_display, "Dummy").accepted,
				"ember-abandon refuses display %s" % abandon_display)
		for abandon_audio: String in ["", "WASAPI", "PulseAudio"]:
			_check(not StartupLoaderType.in_world_probe_request(abandon_args, "headless", abandon_audio).accepted,
				"ember-abandon refuses non-Dummy audio %s" % abandon_audio)
		_check(not StartupLoaderType.in_world_probe_request(abandon_args, "headless", "Dummy", true).accepted,
			"ember-abandon cannot inherit private engineer input ownership")
		for abandon_conflict: String in ["--startup-check", "--frame-capture", "--version", "--help", "--support-info", "--support-export"]:
			var conflicting_abandon := abandon_args.duplicate()
			conflicting_abandon.append(abandon_conflict)
			_check(not StartupLoaderType.in_world_probe_request(conflicting_abandon, "headless", "Dummy").accepted,
				"ember-abandon refuses conflicting early command %s" % abandon_conflict)
	for malformed_abandon: PackedStringArray in [
		PackedStringArray(["--in-world-interruption-activity=ember-abandon"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-stage=resume", "--in-world-interruption-activity=ember-abandon"]),
		PackedStringArray(["--in-world-interruption-stage=arm-extra", "--in-world-interruption-activity=ember-abandon"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=ember-abandon", "--in-world-interruption-activity=ember"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "ember-abandon"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity="]),
	]:
		_check(not StartupLoaderType.in_world_probe_request(malformed_abandon, "headless", "Dummy").accepted,
			"ember-abandon refuses missing, malformed or duplicate selectors")
	var defense_args := PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=stationdefense"])
	_check(StartupLoaderType.in_world_probe_request(defense_args, "headless", "Dummy").accepted,
		"station-defense interruption admits only its supported pilot recovery")
	for context in ["cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]:
		var unsupported := defense_args.duplicate()
		unsupported.append("--in-world-interruption-context=" + context)
		_check(not StartupLoaderType.in_world_probe_request(unsupported, "headless", "Dummy").accepted,
			"station defense refuses unsupported context before Main loading: %s" % context)
	_check(not StartupLoaderType.in_world_probe_request(defense_args, "x11", "Dummy").accepted
		and not StartupLoaderType.in_world_probe_request(defense_args, "headless", "PulseAudio").accepted,
		"station defense refuses active display and audible input before Main loading")
	for context in ["pilot", "cabin", "rest", "crew", "on_foot"]:
		var selected := probe_args.duplicate()
		selected.append("--in-world-interruption-context=" + context)
		var request := StartupLoaderType.in_world_probe_request(selected, "headless", "Dummy")
		_check(bool(request.accepted) and request.recovery_context == context,
			"the Boot selector admits and preserves exact context %s" % context)
	for stage in ["arm", "resume"]:
		var foot_args := PackedStringArray(["--in-world-interruption-stage=" + stage,
			"--in-world-interruption-context=on_foot", "--in-world-interruption-activity=convoy"])
		_check(StartupLoaderType.in_world_probe_request(foot_args, "headless", "Dummy").accepted,
			"settled exterior convoy admits the explicit silent %s stage" % stage)
		for unsafe_display in ["X11", "wayland"]:
			_check(not StartupLoaderType.in_world_probe_request(foot_args, unsafe_display, "Dummy").accepted,
				"on-foot recovery stays isolated from rendered displays")
		_check(not StartupLoaderType.in_world_probe_request(foot_args, "headless", "PulseAudio").accepted
			and not StartupLoaderType.in_world_probe_request(foot_args, "headless", "Dummy", true).accepted,
			"on-foot recovery requires actual Dummy and cannot inherit engineer input admission")
	for stage in ["arm", "resume"]:
		var docking_args := PackedStringArray(["--in-world-interruption-stage=" + stage,
			"--in-world-interruption-context=docking", "--in-world-interruption-activity=convoy"])
		var request := StartupLoaderType.in_world_probe_request(docking_args, "headless", "Dummy")
		_check(request.accepted and request.recovery_context == "docking" and request.activity == "convoy",
			"actual docking convoy admits only the explicit silent %s stage" % stage)
		for unsafe_display in ["X11", "wayland"]:
			_check(not StartupLoaderType.in_world_probe_request(docking_args, unsafe_display, "Dummy").accepted,
				"docking interruption remains isolated from rendered displays")
		for unsafe_audio in ["", "PulseAudio", "WASAPI"]:
			_check(not StartupLoaderType.in_world_probe_request(docking_args, "headless", unsafe_audio).accepted,
				"docking interruption requires the actual Dummy driver")
		_check(not StartupLoaderType.in_world_probe_request(docking_args, "headless", "Dummy", true).accepted,
			"docking cannot inherit private engineer input admission")
		for conflict in ["--startup-check", "--frame-capture", "--version", "--support-info", "--support-export"]:
			var conflicting := docking_args.duplicate()
			conflicting.append(conflict)
			_check(not StartupLoaderType.in_world_probe_request(conflicting, "headless", "Dummy").accepted,
				"docking refuses competing exit modes before Main loading")
	for context in ["exit", "exit_refused"]:
		for exit_stage in ["arm", "resume"]:
			var exit_args := PackedStringArray(["--in-world-interruption-stage=" + exit_stage,
				"--in-world-interruption-context=" + context, "--in-world-interruption-activity=convoy"])
			var exit_request := StartupLoaderType.in_world_probe_request(exit_args, "headless", "Dummy")
			_check(exit_request.accepted and exit_request.recovery_context == context,
				"busy exterior cut preserves its exact silent selector")
			for display in ["X11", "wayland"]:
				_check(not StartupLoaderType.in_world_probe_request(exit_args, display, "Dummy").accepted,
					"busy exterior cut rejects rendered displays")
			for audio_driver in ["", "PulseAudio", "WASAPI"]:
				_check(not StartupLoaderType.in_world_probe_request(exit_args, "headless", audio_driver).accepted,
					"busy exterior cut requires actual Dummy audio")
			_check(not StartupLoaderType.in_world_probe_request(exit_args, "headless", "Dummy", true).accepted,
				"busy exterior cut cannot inherit engineer input admission")
			for conflict in ["--startup-check", "--frame-capture", "--version", "--support-info", "--support-export",
				"--in-world-interruption-context=" + context]:
				var conflicting := exit_args.duplicate()
				conflicting.append(conflict)
				_check(not StartupLoaderType.in_world_probe_request(conflicting, "headless", "Dummy").accepted,
					"busy exterior cut rejects conflicting or duplicate modes")
		_check(not StartupLoaderType.in_world_probe_request(PackedStringArray([
			"--in-world-interruption-context=" + context]), "headless", "Dummy").accepted,
			"busy exterior selector requires an explicit stage")
	var engineer_args := PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=engineer"])
	_check(StartupLoaderType.in_world_probe_request(engineer_args, "X11", "Dummy", true).accepted,
		"engineer admits only the explicitly owned private X11 Dummy input path")
	for display in ["headless", "wayland", ""]:
		_check(not StartupLoaderType.in_world_probe_request(engineer_args, display, "Dummy", true).accepted,
			"engineer refuses unsupported private display %s" % display)
	_check(not StartupLoaderType.in_world_probe_request(engineer_args, "X11", "Dummy").accepted
		and not StartupLoaderType.in_world_probe_request(engineer_args, "X11", "PulseAudio", true).accepted,
		"engineer refuses unowned X11 and audible input")
	_check(not StartupLoaderType.in_world_probe_request(probe_args, "headless", "Dummy", true).accepted,
		"private engineer input marker cannot broaden other contexts")
	for other_activity in ["beacon", "mining", "stationdefense", "scan", "hulk", "ember", "ember-abandon", "breach"]:
		var incompatible := engineer_args.duplicate()
		incompatible.append("--in-world-interruption-activity=" + other_activity)
		_check(not StartupLoaderType.in_world_probe_request(incompatible, "X11", "Dummy", true).accepted,
			"private engineer input cannot broaden activity %s" % other_activity)
	probe_args[0] = "--in-world-interruption-stage=resume"
	_check(bool(StartupLoaderType.in_world_probe_request(probe_args, "headless", "Dummy").accepted),
		"one explicit headless Dummy resume stage is admitted")
	_check(not bool(StartupLoaderType.in_world_probe_request(probe_args, "x11", "Dummy").accepted),
		"the fixture cannot run on a rendered display")
	for audio_driver in ["", "WASAPI", "PulseAudio"]:
		_check(not bool(StartupLoaderType.in_world_probe_request(probe_args, "headless", audio_driver).accepted),
			"the fixture requires the actual Dummy driver: %s" % audio_driver)
	for unsafe in [
		PackedStringArray(["--in-world-interruption-activity=breach"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "breach"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=breach", "--in-world-interruption-activity=breach"]),
		PackedStringArray(["--in-world-interruption-activity=hulk"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "hulk"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=hulk", "--in-world-interruption-activity=hulk"]),
		PackedStringArray(["--in-world-interruption-activity=scan"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "scan"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=scan", "--in-world-interruption-activity=scan"]),
		PackedStringArray(["--in-world-interruption-activity=stationdefense"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "stationdefense"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=stationdefense", "--in-world-interruption-activity=stationdefense"]),
		PackedStringArray(["--in-world-interruption-activity=mining"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "mining"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=mining", "--in-world-interruption-activity=mining"]),
		PackedStringArray(["--in-world-interruption-activity=beacon"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=unknown"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity", "beacon"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-activity=beacon", "--in-world-interruption-activity=beacon"]),
		PackedStringArray(["--in-world-interruption-context=docking"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context", "docking"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=docking", "--in-world-interruption-context=docking"]),
		PackedStringArray(["--in-world-interruption-context=on_foot"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=on_foot", "--in-world-interruption-context=on_foot"]),
		PackedStringArray(["--in-world-interruption-context=cabin"]),
		PackedStringArray(["--in-world-interruption-context=crew"]),
		PackedStringArray(["--in-world-interruption-context=engineer"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=engineer", "--in-world-interruption-context=engineer"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=crew", "--in-world-interruption-context=crew"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=invalid"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context", "rest"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-context=cabin", "--in-world-interruption-context=rest"]),
		PackedStringArray(["--in-world-interruption-stage=invalid"]),
		PackedStringArray(["--in-world-interruption-stage", "arm"]),
		PackedStringArray(["--in-world-interruption-stage=arm", "--in-world-interruption-stage=resume"]),
	]:
		_check(not bool(StartupLoaderType.in_world_probe_request(unsafe, "headless", "Dummy").accepted),
			"unsafe or ambiguous in-world stage is rejected: %s" % str(unsafe))
	for conflicting in ["--startup-check", "--frame-capture", "--version", "--support-info", "--support-export"]:
		var conflicting_args := probe_args.duplicate()
		conflicting_args.append(conflicting)
		_check(not bool(StartupLoaderType.in_world_probe_request(conflicting_args, "headless", "Dummy").accepted),
			"in-world entry rejects competing exit mode %s" % conflicting)
	_check(StartupLoaderType.cli_mode(PackedStringArray(["--startup-check"])) == &"", "package startup check follows the real boot path")
	var menu := Control.new()
	var button := Button.new()
	button.text = "BEGIN SHIFT"
	menu.add_child(button)
	_check(not StartupLoaderType.is_title_menu_ready(menu), "detached menu cannot pass the package check")
	root.add_child(menu)
	button.disabled = true
	_check(not StartupLoaderType.is_title_menu_ready(menu), "disabled menu cannot pass the package check")
	button.disabled = false
	menu.hide()
	_check(not StartupLoaderType.is_title_menu_ready(menu), "hidden menu cannot pass the package check")
	menu.show()
	_check(StartupLoaderType.is_title_menu_ready(menu), "visible enabled menu passes the package check")
	menu.free()
	var main := Control.new()
	var hud := TitleHUD.new()
	hud.name = "HUD"
	main.add_child(hud)
	root.add_child(main)
	var start := Button.new()
	start.text = "BEGIN SHIFT   [ E ]"
	hud.add_child(start)
	hud._intro_start_button = start
	var decoy := Button.new()
	decoy.text = "BEGIN SHIFT"
	main.add_child(decoy)
	_check(StartupLoaderType.is_title_menu_ready(main), "production HUD uses its actual live Begin Shift button")
	start.disabled = true
	_check(not StartupLoaderType.is_title_menu_ready(main), "visible decoy cannot override disabled actual Begin Shift")
	start.disabled = false
	hud.hide()
	_check(not StartupLoaderType.is_title_menu_ready(main), "hidden production HUD cannot pass readiness")
	hud.show()
	start.text = "OTHER ACTION"
	_check(not StartupLoaderType.is_title_menu_ready(main), "retained control must still be the Begin Shift action")
	start.text = "BEGIN SHIFT   [ R ]"
	hud.remove_child(start)
	_check(not StartupLoaderType.is_title_menu_ready(main), "detached retained Begin Shift cannot pass readiness")
	main.add_child(start)
	_check(not StartupLoaderType.is_title_menu_ready(main), "reparented retained button cannot impersonate the HUD action")
	main.remove_child(start)
	hud.add_child(start)
	_check(StartupLoaderType.is_title_menu_ready(main), "remapped reattached actual Begin Shift is checked afresh")
	start.free()
	_check(not StartupLoaderType.is_title_menu_ready(main), "freed production button cannot fall back to a visible decoy")
	main.free()
	_check(
		StartupLoaderType.cli_mode(PackedStringArray(["--version"])) == &"version",
		"version flag selects the early version path"
	)
	_check(
		StartupLoaderType.cli_mode(PackedStringArray(["--support-info"])) == &"support_info",
		"support-info flag selects the early support path"
	)
	_check(
		StartupLoaderType.cli_mode(PackedStringArray(["--support-info", "--version"])) == &"support_info",
		"support-info deterministically wins when both information flags are present"
	)
	_check(
		StartupLoaderType.cli_mode(PackedStringArray(["--support-export", "user://diagnostics/exports"])) == &"support_export",
		"support-export selects the early export path"
	)
	_check(
		StartupLoaderType.cli_support_export_path(PackedStringArray(["--support-export", "user://diagnostics/exports"])) == "user://diagnostics/exports",
		"support-export reads one explicit destination argument"
	)
	_check(
		StartupLoaderType.cli_support_export_path(PackedStringArray(["--support-export"])) == "",
		"support-export rejects a missing destination argument"
	)
	var version := StartupLoaderType.format_cli_output(&"version")
	_check(version == "Mudds Shipyards 0.12.0", "version output is stable project identity only")
	var support := StartupLoaderType.format_cli_output(&"support_info")
	for required in ["Project: Mudds Shipyards", "Version: 0.12.0", "Godot: ", "OS: ", "Architecture: ", "Renderer: ", "Display: "]:
		_check(support.contains(required), "support output includes %s" % required.trim_suffix(": "))
	for forbidden in ["user://", "res://", "/root/", "\\Users\\", "token", "save"]:
		_check(not support.to_lower().contains(forbidden.to_lower()), "support output omits %s" % forbidden)
	_check(
		StartupLoaderType.format_cli_output(&"unknown") == "",
		"unsupported output mode remains empty"
	)
	# Keep the early Boot cache guards above uncontaminated by this late compile.
	var native_observer_script: Script = load("res://scripts/diagnostics/native_sortie_observer.gd") as Script
	_check(native_observer_script != null and native_observer_script.can_instantiate(),
		"admitted native observer compiles after lazy Boot privacy checks")
	if _failures.is_empty():
		print("STARTUP_CLI_PRIVACY_TEST_OK")
		quit(0)
		return
	print("STARTUP_CLI_PRIVACY_TEST_FAILED: ", "; ".join(_failures))
	quit(1)


func _test_dedicated_server_admission() -> void:
	var loader: Node = StartupLoaderType.new()
	loader.set("auto_start", false)
	# Dynamic dispatch keeps the pre-implementation RED a behavioral failure,
	# rather than a parser failure for a method that has not been introduced yet.
	if not loader.has_method(&"dedicated_server_request"):
		_check(false, "normal Boot must expose dedicated server argument admission")
		loader.free()
		return
	var valid: PackedStringArray = PackedStringArray(["--dedicated-server", "--network-port=29124", "--network-max-clients=2", "--exit-after-guests=2"])
	var request: Dictionary = loader.call(&"dedicated_server_request", valid, "headless", "Dummy")
	print("DEDICATED_CLI_TEST bounded=%s" % request)
	_check(request.get("accepted", false) and request.get("requested", false)
		and request.get("port") == 29124 and request.get("max_clients") == 2
		and request.get("exit_after_guests") == 2, "dedicated mode admits explicit bounded endpoint and lifecycle")
	var ordinary: Dictionary = loader.call(&"dedicated_server_request", PackedStringArray(), "headless", "Dummy")
	print("DEDICATED_CLI_TEST ordinary=%s" % ordinary)
	_check(not ordinary.get("requested", true), "ordinary offline Boot does not request a listener")
	var serving: Dictionary = loader.call(&"dedicated_server_request", PackedStringArray(["--dedicated-server", "--network-port=1", "--network-max-clients=32"]), "headless", "Dummy")
	print("DEDICATED_CLI_TEST keep_serving=%s" % serving)
	_check(serving.get("accepted", false) and serving.get("exit_after_guests", -1) == 0, "omitted guest exit keeps serving")
	var upper_port: Dictionary = loader.call(&"dedicated_server_request", PackedStringArray(["--dedicated-server", "--network-port=65535", "--network-max-clients=1", "--exit-after-guests=1"]), "headless", "Dummy")
	print("DEDICATED_CLI_TEST upper_port=%s" % upper_port)
	_check(upper_port.get("accepted", false) and upper_port.get("port") == 65535
		and upper_port.get("max_clients") == 1 and upper_port.get("exit_after_guests") == 1,
		"dedicated mode accepts exact upper port and minimum guest bounds")

	for arguments: Array in [
		["--dedicated-server"], ["--network-port=29124"],
		["--dedicated-server=true", "--network-port=29124", "--network-max-clients=2"],
		["--dedicated-server", "--network-port=29124"],
		["--dedicated-server", "--network-port=", "--network-max-clients=2"],
		["--dedicated-server", "--network-port=29124", "--network-max-clients=2=3"],
		["--dedicated-server", "--network-port=29124", "--network-max-clients=2.0"],
		["--dedicated-server", "--network-port=0", "--network-max-clients=2"],
		["--dedicated-server", "--network-port=65536", "--network-max-clients=2"],
		["--dedicated-server", "--network-port=+29124", "--network-max-clients=2"],
		["--dedicated-server", "--network-port=29124x", "--network-max-clients=2"],
		["--dedicated-server", "--network-port=29124", "--network-max-clients=0"],
		["--dedicated-server", "--network-port=29124", "--network-max-clients=33"],
		["--dedicated-server", "--network-port=29124", "--network-max-clients=2", "--exit-after-guests=0"],
		["--dedicated-server", "--network-port=29124", "--network-max-clients=2", "--exit-after-guests=3"],
	]:
		var rejected: Dictionary = loader.call(&"dedicated_server_request", PackedStringArray(arguments), "headless", "Dummy")
		print("DEDICATED_CLI_TEST malformed arguments=%s result=%s" % [arguments, rejected])
		_check(rejected.get("requested", false) and not rejected.get("accepted", true), "dedicated arguments reject missing or malformed bounds")
	for conflict: String in ["--dedicated-server", "--network-port=29125", "--network-max-clients=2", "--exit-after-guests=1", "--startup-check", "--frame-capture", "--reflection-reentry-check", "--native-sortie-observer", "--in-world-interruption-stage=arm", "--settings-restart-stage=writer", "--version", "--support-info", "--support-export", "--help"]:
		var arguments: PackedStringArray = valid.duplicate()
		arguments.append(conflict)
		var rejected: Dictionary = loader.call(&"dedicated_server_request", arguments, "headless", "Dummy")
		print("DEDICATED_CLI_TEST conflict=%s result=%s" % [conflict, rejected])
		_check(not rejected.get("accepted", true), "dedicated mode rejects duplicate or competing startup mode")
	for drivers: Array in [["X11", "Dummy"], ["headless", "PulseAudio"]]:
		var rejected: Dictionary = loader.call(&"dedicated_server_request", valid, drivers[0], drivers[1])
		print("DEDICATED_CLI_TEST drivers=%s result=%s" % [drivers, rejected])
		_check(not rejected.get("accepted", true), "dedicated mode requires actual headless display and Dummy audio")
	loader.free()


func _test_settings_restart_admission() -> void:
	var profile := "/tmp/mudds-settings-restart-private"
	var root_flag := "--settings-restart-private-root=" + profile
	_check(not StartupLoaderType.settings_restart_probe_request(PackedStringArray(), "headless", "Dummy", true).requested,
		"ordinary Boot leaves the settings restart caller unloaded")
	for stage: String in ["writer", "reader", "reset-reader"]:
		var args := PackedStringArray(["--settings-restart-stage=" + stage, root_flag])
		var admitted := StartupLoaderType.settings_restart_probe_request(args, "headless", "Dummy", true)
		_check(admitted.requested and admitted.accepted and admitted.stage == stage and admitted.private_root == profile,
			"settings restart admits exact owned headless/Dummy " + stage)
		_check(not StartupLoaderType.settings_restart_probe_request(args, "headless", "Dummy").accepted,
			"settings restart defaults to refusing an unproved private profile")
		for actual: Array in [["headless", "Dummy", false], ["X11", "Dummy", true],
			["wayland", "Dummy", true], ["headless", "PulseAudio", true]]:
			_check(not StartupLoaderType.settings_restart_probe_request(args, actual[0], actual[1], actual[2]).accepted,
				"settings restart requires actual silent headless owned inputs for " + stage)
		for conflict: String in ["--startup-check", "--version", "--support-info", "--support-export",
			"--support-export=/tmp/support", "--help", "--frame-capture", "--reflection-reentry-check",
			"--in-world-interruption-stage=arm", "--in-world-interruption-context=pilot",
			"--native-sortie-observer", "--native-sortie-observer=sandbox",
			"--script", "--script=res://tests/other.gd", "-s", "-s=res://tests/other.gd",
			"--path", "--path=/tmp/other", "--main-pack", "--main-pack=/tmp/other.pck"]:
			var conflicting := args.duplicate()
			conflicting.append(conflict)
			_check(not StartupLoaderType.settings_restart_probe_request(conflicting, "headless", "Dummy", true).accepted,
				"settings restart rejects competing mode or external override " + conflict)
	var valid := PackedStringArray(["--settings-restart-stage=writer", root_flag])
	for malformed: PackedStringArray in [
		PackedStringArray(["--settings-restart-stage=writer"]),
		PackedStringArray([root_flag]),
		PackedStringArray(["--settings-restart-stage=writer", "--settings-restart-stage=writer", root_flag]),
		PackedStringArray(["--settings-restart-stage=writer", "--settings-restart-stage=reader", root_flag]),
		PackedStringArray(["--settings-restart-stage=writer", root_flag, root_flag]),
		PackedStringArray(["--settings-restart-stage=", root_flag]),
		PackedStringArray(["--settings-restart-stage=Writer", root_flag]),
		PackedStringArray(["--settings-restart-stage=writer-extra", root_flag]),
		PackedStringArray(["--settings-restart-stage writer", root_flag]),
		PackedStringArray(["--settings-restart-stage", "writer", root_flag]),
		PackedStringArray(["--settings-restart-stage=writer", "--settings-restart-private-root"]),
		PackedStringArray(["--settings-restart-stage=writer", "--settings-restart-private-root="]),
		PackedStringArray(["--settings-restart-stage=writer", root_flag, "--settings-restart"]),
		PackedStringArray(["--settings-restart-stage=writer", root_flag, "--settings-restart-unknown=writer"]),
	]:
		var rejected := StartupLoaderType.settings_restart_probe_request(malformed, "headless", "Dummy", true)
		_check(rejected.requested and not rejected.accepted,
			"settings restart refuses missing, duplicate or malformed owned namespace " + str(malformed))
	for unsafe_root: String in ["/", "relative/profile", "/tmp/profile/", "/tmp/../profile", "/tmp//profile", "/tmp/./profile"]:
		var unsafe := PackedStringArray(["--settings-restart-stage=writer", "--settings-restart-private-root=" + unsafe_root])
		_check(not StartupLoaderType.settings_restart_probe_request(unsafe, "headless", "Dummy", true).accepted,
			"settings restart refuses an unnormalised or unsafe root " + unsafe_root)
	var observer := valid.duplicate()
	observer.append("--native-sortie-observer")
	_check(not StartupLoaderType.native_sortie_request(observer, "X11", "Dummy", true).accepted,
		"existing native observer reciprocally rejects settings restart mode")
	var interruption := valid.duplicate()
	interruption.append("--in-world-interruption-stage=arm")
	_check(not StartupLoaderType.in_world_probe_request(interruption, "headless", "Dummy").accepted,
		"existing interruption caller reciprocally rejects settings restart mode")
	var reflection := valid.duplicate()
	reflection.append("--reflection-reentry-check")
	_check(not StartupLoaderType.reflection_reentry_probe_request(reflection, "X11", "Dummy", "forward_plus", true, 4096).accepted,
		"existing reflection caller reciprocally rejects settings restart mode")
	# The mismatch fails before directory inspection or any Main/tree/file work.
	var environment_name := "MUDDS_PRIVATE_SETTINGS_RESTART_ROOT"
	var had_environment := OS.has_environment(environment_name)
	var previous_environment := OS.get_environment(environment_name)
	OS.set_environment(environment_name, profile + "-other")
	var loader := StartupLoaderType.new()
	_check(not bool(loader.call("_has_private_settings_restart_profile", valid)),
		"runtime settings restart ownership rejects CLI/environment-root mismatch before startup")
	loader.free()
	if had_environment:
		OS.set_environment(environment_name, previous_environment)
	else:
		OS.unset_environment(environment_name)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)
