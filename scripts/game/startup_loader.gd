class_name StartupLoader
extends Node3D

## Boot scene root: the packaged build's `run/main_scene`.
##
## The window used to open on `scenes/main.tscn`, which meant the engine had to
## load every resource the yard references and then run every `_ready()` in the
## Main subtree before a single frame could be presented. On the reference box
## that was ~1.5 s of resource loading followed by ~1.8 s of node construction,
## all of it inside one uninterrupted main-loop iteration, so Windows marked the
## window unresponsive and the cursor was already captured by the time the
## player could see anything at all.
##
## This scene is deliberately almost empty. It presents [LoadingScreen] on the
## first frames, then does the same work in two halves that both let the main
## loop breathe:
##
## 1. **Resources.** An explicitly owned worker calls `ResourceLoader.load()`
##    for `scenes/main.tscn`, so the import work happens off the main thread
##    while this scene keeps drawing and pumping input. A second owned worker
##    decodes the lazily loaded hull textures at the same time: script
##    compilation is serial inside the engine, so that decode is otherwise paid
##    after it, or on the main thread during construction. Both workers are
##    always joined before handoff. On cancellation the texture worker is
##    joined and a scene worker that is still loading is retired, then joined
##    from the main loop once its load returns.
## 2. **Construction.** Scene-tree mutation must stay on the main thread, so it
##    is chunked instead: [GameFlow] hands back its authored children before it
##    enters the tree and re-adds them a frame at a time, and [ShipyardWorld]
##    walks its procedural builders the same way. Both yield on a time budget
##    rather than blindly per item, so no chunk is the whole freeze and cheap
##    ones do not each cost a drawn frame.
##
## Staged construction is strictly opt-in and lives only on this path. Anything
## that instantiates `scenes/main.tscn` directly - every test suite, and every
## detach/re-add cycle - gets the original synchronous `_ready()`, unchanged.

const LoadingScreenType := preload("res://scripts/ui/loading_screen.gd")
## Loaded on demand: only `--support-export` uses it, and a preload would compile
## the diagnostic sink and its record types before the first frame of every boot.
const SESSION_DIAGNOSTIC_FILE_SINK_PATH := "res://scripts/diagnostics/session_diagnostic_file_sink.gd"

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
## These three lazy Torrent hull loads account for its cold material stall.
## Warm only the ordinary Boot path; variant-only scene loads remain unchanged.
const STARTUP_TEXTURE_PATHS := [
	"res://assets/materials/torrent-hull-albedo-v1.png",
	"res://assets/materials/torrent-hull-normal-v1.png",
	"res://assets/materials/torrent-hull-roughness-v1.png",
]
## The other lossless textures construction would otherwise decode on the main
## thread through a lazy `load()`. They are data only - no script, no scene - so
## the texture worker can decode them while the scene worker compiles. A path
## that no longer exists is skipped, and its consumer simply loads lazily again.
const STARTUP_PREWARM_TEXTURE_PATHS := [
	"res://assets/materials/arrow-hull-albedo-v1.png",
	"res://assets/materials/arrow-hull-normal-v1.png",
	"res://assets/materials/arrow-hull-roughness-v1.png",
	"res://assets/signage/station_wayfinding_atlas.svg",
	"res://assets/materials/manufactured-paint-orm.png",
]

const CLI_VERSION := &"--version"
const CLI_SUPPORT_INFO := &"--support-info"
const CLI_SUPPORT_EXPORT := &"--support-export"
const CLI_STARTUP_CHECK := &"--startup-check"
const CLI_REFLECTION_REENTRY := &"--reflection-reentry-check"
const CLI_IN_WORLD_STAGE := "--in-world-interruption-stage="
const CLI_IN_WORLD_CONTEXT := "--in-world-interruption-context="
const CLI_IN_WORLD_ACTIVITY := "--in-world-interruption-activity="
const CLI_SETTINGS_STAGE := "--settings-restart-stage="
const CLI_SETTINGS_ROOT := "--settings-restart-private-root="

## Frames to present before any expensive work starts. Two, because the first
## one is where the loading screen's Controls take their layout.
const PRESENT_FRAMES := 2

## Share of the progress bar each startup phase owns. These are the measured
## proportions on the reference box, not guesses: resource loading really is
## about 45% of a cold boot and construction the rest. Inside every phase the
## bar is driven by work that has actually completed.
const PHASE_RESOURCES := 0.45
const PHASE_CONSTRUCTION := 0.52
const PHASE_HANDOFF := 0.03

## Longest the opaque loading screen goes unpresented while Main is under
## construction, measured from the end of one present to the start of the next.
## With a 60 Hz vsync wait on top that is still more than ten repaints a second,
## so the bar reads as moving. A construction yield is a whole main-loop
## iteration, and with vsync every presented iteration also waits for the
## display. The staged builders yield about 160 times, most of them after a few
## milliseconds of work, so presenting each one spent more of the construction
## phase waiting on the display than building. See
## [method _pace_loading_presentation].
const LOADING_PRESENT_INTERVAL_USEC := 80_000
## Physics steps one construction iteration may run. The engine default lets the
## iteration after a long chunk run eight catch-up steps of a half-built yard
## nobody can see; measured, those steps were over a fifth of construction.
const LOADING_MAX_PHYSICS_STEPS_PER_FRAME := 1

signal startup_completed(main: Node)

## Set false to drive the loader by hand from a test.
@export var auto_start := true

var _screen: LoadingScreen
var _main: Node
var _running := false
## Every awaitable boot continuation is tied to this loader lifetime. Leaving
## the tree retires it before any pending resource or staged-construction yield
## can attach a Main beneath an orphaned boot root.
var _startup_generation := 0
var _boot_usec := 0
var _first_frame_usec := 0
var _resources_ready_usec := 0
var _interactive_usec := 0
var _stage_log: Array[Dictionary] = []
var _last_stage_usec := 0
var _mouse_was_free := true
var _worst_frame_ms := 0.0
var _last_frame_usec := 0
var _display_settings_report: Dictionary = {}
var _startup_graphics_profile := RuntimeSettings.DEFAULT_GRAPHICS_PROFILE
var _early_cli_exit_code := 0
var _reflection_reentry_requested := false
var _dedicated_server_requested: bool = false
## The scene resource load has one explicit owner. Keeping this handle on Boot
## lets `_exit_tree()` settle it when Boot is cancelled: a finished worker is
## joined there, and one still inside ResourceLoader is retired and joined from
## the main loop as soon as its load returns.
var _resource_worker: Thread
## Decodes the startup textures beside the scene worker. It has the same owner
## and the same join-before-handoff-or-cancellation lifetime.
var _texture_worker: Thread
## ResourceLoader's cache does not own these references. Keep the worker's
## textures alive until construction transfers ownership to ship materials.
var _startup_textures: Array[Texture2D] = []
var _prewarmed_textures: Array[Texture2D] = []
## True only for the scene worker this loader started itself. That worker ends
## inside `ResourceLoader.load()`, which cannot return on a user thread until
## the main loop has run again; see [method _retire_resource_worker].
var _scene_worker_needs_main_loop := false
## Construction-phase pacing. Engine state changed here is process-global, so
## every way out of startup - handoff, failure, cancellation - restores it.
var _loading_pacing_active := false
var _last_present_usec := 0
var _present_end_pending := false
var _paced_max_physics_steps := 0
var _construction_iterations := 0
var _construction_presented := 0
var _construction_physics_origin := 0
var _construction_physics_ticks := 0


func _ready() -> void:
	var command_line: PackedStringArray = startup_command_line()
	# Terminal information remains independent of every gameplay launch mode.
	var early_cli_mode: StringName = cli_mode(command_line)
	if early_cli_mode == &"support_export":
		_run_early_support_export(cli_support_export_path(command_line))
		return
	if not early_cli_mode.is_empty():
		print(format_cli_output(early_cli_mode))
		call_deferred("_quit_after_cli_output")
		return
	var dedicated: Dictionary = dedicated_server_request(command_line,
		DisplayServer.get_name(), AudioServer.get_driver_name())
	if bool(dedicated.requested):
		if not bool(dedicated.accepted):
			print("DEDICATED_SERVER_REJECTED: explicit bounded arguments, headless display and Dummy audio required")
			_early_cli_exit_code = 2
			call_deferred("_quit_after_cli_output")
			return
		_dedicated_server_requested = true
		var dedicated_script: GDScript = load("res://scripts/network/dedicated_server_runtime.gd") as GDScript
		if dedicated_script == null or not dedicated_script.can_instantiate():
			print("DEDICATED_SERVER_FAILED: runtime unavailable")
			_early_cli_exit_code = 1
			call_deferred("_quit_after_cli_output")
			return
		var dedicated_runtime: Node = dedicated_script.new() as Node
		dedicated_runtime.name = "DedicatedServerRuntime"
		dedicated_runtime.set(&"port", int(dedicated.port))
		dedicated_runtime.set(&"max_clients", int(dedicated.max_clients))
		dedicated_runtime.set(&"exit_after_guests", int(dedicated.exit_after_guests))
		add_child(dedicated_runtime)
		startup_completed.connect(Callable(dedicated_runtime, &"on_startup_completed"))
	var preferences := settings_restart_probe_request(command_line, DisplayServer.get_name(),
		AudioServer.get_driver_name(), _has_private_settings_restart_profile(command_line))
	if bool(preferences.requested):
		if not bool(preferences.accepted):
			print("SETTINGS_RESTART_REJECTED: " + str(preferences.reason))
			_early_cli_exit_code = 2
			call_deferred("_quit_after_cli_output")
			return
		# Admit before any normal Boot/Main settings load or persistence. The
		# native game executes its own packaged probe; no external script is used.
		var preferences_probe := load("res://scripts/diagnostics/runtime_settings_restart_probe.gd").new() as Node
		preferences_probe.name = "RuntimeSettingsRestartProbe"
		preferences_probe.set("stage", preferences.stage)
		preferences_probe.set("private_root", preferences.private_root)
		add_child(preferences_probe)
		startup_completed.connect(preferences_probe.on_startup_completed)
	var reflection := reflection_reentry_probe_request(command_line, DisplayServer.get_name(),
		AudioServer.get_driver_name(), RenderingServer.get_current_rendering_method(),
		_has_private_reflection_profile(), int(ProjectSettings.get_setting_with_override("debug/settings/profiler/max_timestamp_query_elements")))
	if bool(reflection.requested):
		if not bool(reflection.accepted):
			print("REFLECTION_RELEASE_REENTRY_FAILED: private X11/Dummy/4096-query diagnostic inputs required")
			_early_cli_exit_code = 2
			call_deferred("_quit_after_cli_output")
			return
		_reflection_reentry_requested = true
	var interruption := in_world_probe_request(command_line, DisplayServer.get_name(), AudioServer.get_driver_name(),
		OS.get_environment("MUDDS_PRIVATE_PROBE_INPUT") == "engineer-x11")
	if bool(interruption.requested):
		if not bool(interruption.accepted):
			print("IN_WORLD_RECOVERY_FAILED: " + str(interruption.reason))
			_early_cli_exit_code = 2
			call_deferred("_quit_after_cli_output")
			return
		# Lazy loading preserves Boot's early CLI/Main worker resource boundary.
		var probe := load("res://scripts/diagnostics/in_world_interruption_probe.gd").new() as Node
		probe.name = "InWorldInterruptionProbe"
		probe.set("stage", interruption.stage)
		probe.set("recovery_context", interruption.recovery_context)
		probe.set("activity", interruption.activity)
		add_child(probe)
		startup_completed.connect(probe.on_startup_completed)
	var native_sortie := native_sortie_request(command_line, DisplayServer.get_name(),
		AudioServer.get_driver_name(), OS.get_environment("MUDDS_PRIVATE_PROBE_INPUT") == "native-sortie-x11")
	if bool(native_sortie.requested):
		if not bool(native_sortie.accepted):
			print("NATIVE_SORTIE_REJECTED: private X11/Dummy observer inputs required")
			_early_cli_exit_code = 2
			call_deferred("_quit_after_cli_output")
			return
		var observer := load("res://scripts/diagnostics/native_sortie_observer.gd").new() as Node
		observer.name = "NativeSortieObserver"
		observer.set("_ember", "--native-sortie-observer=ember" in command_line)
		add_child(observer)
		startup_completed.connect(observer.on_startup_completed)
	if "--frame-capture" in command_line:
		var capture := load("res://scripts/diagnostics/frame_capture.gd").new() as Node
		capture.name = "FrameCapture"
		add_child(capture)
		startup_completed.connect(capture.on_startup_completed)
		capture.start_capture()
	_apply_display_stretch_policy()
	_boot_usec = Time.get_ticks_usec()
	print("STARTUP begin: renderer=%s device=%s" % [
		RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()
	])
	# Nothing is playable yet, so nothing may own the cursor. This is also the
	# backstop for a reloaded scene: `reload_current_scene()` returns here with
	# whatever mouse mode gameplay left behind.
	_release_mouse()
	_screen = LoadingScreenType.new()
	_screen.name = "LoadingScreen"
	_screen.configure(_read_accessibility_descriptor())
	add_child(_screen)
	_screen.set_stage(
		"Starting up", 0.0, "Preparing station manifest",
		"MUDDS SHIPYARDS", "Station data", 1, 3
	)
	if auto_start:
		run_startup()


## The project pins `display/window/stretch/aspect` at the engine default,
## `keep`, which pillarboxes every 21:9, 32:9 and 4:3 display to a 16:9 image.
## Real displays expand to the window aspect so the HUD's
## `UltrawideSafeAreaContract` and the KEEP_HEIGHT cameras do their work; the
## headless runner keeps the default because its 64 x 64 window would otherwise
## turn the 1600 x 900 test viewport square.
static func stretch_aspect_for_display(display_name: String) -> Window.ContentScaleAspect:
	if display_name == "headless":
		return Window.CONTENT_SCALE_ASPECT_KEEP
	return Window.CONTENT_SCALE_ASPECT_EXPAND


func _apply_display_stretch_policy() -> void:
	get_tree().root.content_scale_aspect = stretch_aspect_for_display(DisplayServer.get_name())


func _quit_after_cli_output() -> void:
	get_tree().quit(_early_cli_exit_code)


## Godot keeps arguments following `--` in a separate array. Both forms remain
## supported for existing startup checks and the exported dedicated interface.
static func startup_command_line() -> PackedStringArray:
	var arguments: PackedStringArray = OS.get_cmdline_args()
	arguments.append_array(OS.get_cmdline_user_args())
	return arguments


static func dedicated_server_request(
		args: PackedStringArray, display_name: String, audio_name: String
	) -> Dictionary:
	var requested: bool = false
	var selectors: int = 0
	var values: Dictionary = {}
	var malformed: bool = false
	var conflicting: bool = false
	for argument: String in args:
		if argument.begins_with("--dedicated-server"):
			requested = true
			selectors += 1
			malformed = malformed or argument != "--dedicated-server"
		elif argument.begins_with("--network-port") or argument.begins_with("--network-max-clients") \
				or argument.begins_with("--exit-after-guests"):
			requested = true
			var key: String = argument.get_slice("=", 0)
			if key not in ["--network-port", "--network-max-clients", "--exit-after-guests"] \
					or argument.count("=") != 1 or values.has(key):
				malformed = true
				continue
			var digits: String = argument.get_slice("=", 1)
			if digits.is_empty() or digits.lstrip("0").length() > 5:
				malformed = true
				continue
			for index: int in digits.length():
				if digits.unicode_at(index) < 48 or digits.unicode_at(index) > 57:
					malformed = true
			values[key] = digits.to_int()
		elif argument in [CLI_STARTUP_CHECK, CLI_VERSION, CLI_SUPPORT_INFO, CLI_SUPPORT_EXPORT,
				"--help", "-h"] or argument.begins_with("--frame-capture") \
				or argument.begins_with("--reflection-reentry") \
				or argument.begins_with("--native-sortie") \
				or argument.begins_with("--in-world-interruption") \
				or argument.begins_with("--settings-restart"):
			conflicting = true
	if not requested:
		return {"requested": false, "accepted": false}
	var selected_port: int = int(values.get("--network-port", 0))
	var capacity: int = int(values.get("--network-max-clients", 0))
	var guests: int = int(values.get("--exit-after-guests", 0))
	var accepted: bool = not malformed and not conflicting and selectors == 1 \
		and selected_port >= 1 and selected_port <= 65535 and capacity >= 1 and capacity <= 32 \
		and (not values.has("--exit-after-guests") or (guests >= 1 and guests <= capacity)) \
		and display_name == "headless" and audio_name == "Dummy"
	return {"requested": true, "accepted": accepted,
		"port": selected_port, "max_clients": capacity, "exit_after_guests": guests}


func _finish_checked_startup_failure(reason: String) -> void:
	if _dedicated_server_requested:
		print("DEDICATED_SERVER_FAILED: " + reason)
		get_tree().quit(1)
	elif CLI_STARTUP_CHECK in startup_command_line():
		print("STARTUP_MENU_READY_FAILED: " + reason)
		get_tree().quit(1)


## Returns the one supported early-start information mode, or an empty name.
## Unknown arguments remain the ordinary game startup path. If both supported
## flags are present, the more detailed support report wins deterministically.
static func cli_mode(args: PackedStringArray) -> StringName:
	if CLI_SUPPORT_EXPORT in args:
		return &"support_export"
	if CLI_SUPPORT_INFO in args:
		return &"support_info"
	if CLI_VERSION in args:
		return &"version"
	return &""


## Read-only telemetry is lazy and available only to the owned silent X11 driver.
## Shared preference qualification is an opt-in native release capability.
## The parser is pure; the runtime caller supplies the checked private profile.
static func settings_restart_probe_request(
		args: PackedStringArray, display_name: String, audio_name: String,
		private_profile: bool = false
	) -> Dictionary:
	var requested := false
	var stages: Array[String] = []
	var roots: Array[String] = []
	var malformed := false
	for argument in args:
		if not argument.begins_with("--settings-restart"):
			continue
		requested = true
		if argument.begins_with(CLI_SETTINGS_STAGE):
			stages.append(argument.trim_prefix(CLI_SETTINGS_STAGE))
		elif argument.begins_with(CLI_SETTINGS_ROOT):
			roots.append(argument.trim_prefix(CLI_SETTINGS_ROOT))
		else:
			malformed = true
	if not requested:
		return {"requested": false, "accepted": false}
	var rejected := {"requested": true, "accepted": false, "reason": &"unsafe_settings_restart_probe"}
	if (
		malformed or stages.size() != 1 or roots.size() != 1
		or stages[0] not in ["writer", "reader", "reset-reader"]
		or display_name != "headless" or audio_name != "Dummy" or not private_profile
	):
		return rejected
	var profile := roots[0]
	if (
		not profile.is_absolute_path() or profile == "/" or profile.ends_with("/")
		or profile.simplify_path() != profile
	):
		return rejected
	for argument in args:
		if (
			argument in [CLI_STARTUP_CHECK, CLI_VERSION, CLI_SUPPORT_INFO, CLI_SUPPORT_EXPORT,
				CLI_REFLECTION_REENTRY, "--frame-capture", "--help", "--script", "-s", "--path", "--main-pack"]
			or argument.begins_with("--support-export=")
			or argument.begins_with("--in-world-interruption")
			or argument.begins_with("--native-sortie-observer")
			or argument.begins_with("--script=") or argument.begins_with("-s=")
			or argument.begins_with("--path=") or argument.begins_with("--main-pack=")
		):
			return rejected
	return {"requested": true, "accepted": true, "stage": stages[0], "private_root": profile}


func _has_private_settings_restart_profile(args: PackedStringArray) -> bool:
	var profile := OS.get_environment("MUDDS_PRIVATE_SETTINGS_RESTART_ROOT")
	var requested_roots: Array[String] = []
	for argument in args:
		if argument.begins_with(CLI_SETTINGS_ROOT):
			requested_roots.append(argument.trim_prefix(CLI_SETTINGS_ROOT))
	if requested_roots.size() != 1 or requested_roots[0] != profile:
		return false
	if (
		profile.is_empty() or not profile.is_absolute_path() or profile == "/"
		or profile.ends_with("/") or profile.simplify_path() != profile
	):
		return false
	# Directory access never creates a path. Reject symlinks before normal Boot
	# can load or initialize player data; the driver independently verifies uid,
	# mode0700 and canonical descendants when creating this owned profile.
	var paths: Array[String] = [profile, OS.get_user_data_dir()]
	for variable in ["XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "XDG_STATE_HOME", "XDG_RUNTIME_DIR", "TMPDIR"]:
		var path := OS.get_environment(variable)
		if (
			not path.is_absolute_path() or path.simplify_path() != path
			or not path.begins_with(profile + "/")
		):
			return false
		paths.append(path)
	if not OS.get_user_data_dir().simplify_path().begins_with(profile + "/"):
		return false
	for path in paths:
		var parent := "/"
		for component in path.trim_prefix("/").split("/", false):
			var directory := DirAccess.open(parent)
			if directory == null or directory.is_link(component):
				return false
			parent = parent.path_join(component)
	return true


static func native_sortie_request(args: PackedStringArray, display_name: String, audio_driver_name: String, private_input_owned: bool = false) -> Dictionary:
	var count := 0
	for argument in args:
		if argument.begins_with("--native-sortie-observer"):
			count += 1
	if count == 0:
		return {"requested": false, "accepted": false}
	var accepted := count == 1 and ("--native-sortie-observer=aurora-outbound" in args or "--native-sortie-observer=station-flash" in args or "--native-sortie-observer=crew-recovery" in args or "--native-sortie-observer=zenith-torrent-handback" in args or "--native-sortie-observer=zenith-return-reuse" in args or "--native-sortie-observer=patrol-relay-home" in args or "--native-sortie-observer=race-home" in args or "--native-sortie-observer=heavy-breach" in args or "--native-sortie-observer=courier-withdraw-distance" in args or "--native-sortie-observer=courier-escorted-withdrawal" in args or "--native-sortie-observer=courier-withdraw-phase" in args or "--native-sortie-observer=courier-escape" in args or "--native-sortie-observer=courier-intercept" in args or "--native-sortie-observer=hauler-supply" in args or "--native-sortie-observer=cinder-supply" in args or "--native-sortie-observer=arrow-return-reuse" in args or "--native-sortie-observer=torrent-return-reuse" in args or "--native-sortie-observer=torrent-damaged-return" in args or "--native-sortie-observer=torrent-arrow-handoff" in args or "--native-sortie-observer" in args or "--native-sortie-observer=sandbox-walk" in args or "--native-sortie-observer=sandbox" in args or "--native-sortie-observer=hulk-arrival" in args or "--native-sortie-observer=hulk-breaker" in args or "--native-sortie-observer=hulk-home" in args or "--native-sortie-observer=ember" in args or "--native-sortie-observer=habitat-loop" in args or "--native-sortie-observer=habitat-restart" in args or "--native-sortie-observer=life-tow" in args or "--native-sortie-observer=life-gantry" in args or "--native-sortie-observer=life-arm" in args or "--native-sortie-observer=life-patrol" in args or "--native-sortie-observer=beacon-entry" in args or "--native-sortie-observer=beacon-settlement" in args or "--native-sortie-observer=beacon-home" in args) \
		and display_name.to_lower() == "x11" and audio_driver_name == "Dummy" and private_input_owned
	for argument in args:
		if argument in ["--version", "--help", "--support-info", "--support-export", "--startup-check", "--frame-capture", "--reflection-reentry-check"] \
				or argument.begins_with("--in-world-interruption-") \
			or argument.begins_with("--settings-restart"):
			accepted = false
	return {"requested": true, "accepted": accepted}


## Only the silent release driver may use headless or its private engineer X11 input.
## Ordinary startup and early information commands never load its Main types.
static func in_world_probe_request(args: PackedStringArray, display_name: String, audio_driver_name: String, private_input_owned: bool = false) -> Dictionary:
	var stages: Array[String] = []
	var contexts: Array[String] = []
	var activities: Array[String] = []
	for argument in args:
		if argument.begins_with("--in-world-interruption-stage"):
			stages.append(argument.trim_prefix(CLI_IN_WORLD_STAGE) if argument.begins_with(CLI_IN_WORLD_STAGE) else "")
		if argument.begins_with("--in-world-interruption-context"):
			contexts.append(argument.trim_prefix(CLI_IN_WORLD_CONTEXT) if argument.begins_with(CLI_IN_WORLD_CONTEXT) else "")
		if argument.begins_with("--in-world-interruption-activity"):
			activities.append(argument.trim_prefix(CLI_IN_WORLD_ACTIVITY) if argument.begins_with(CLI_IN_WORLD_ACTIVITY) else "")
	if stages.is_empty() and contexts.is_empty() and activities.is_empty():
		return {"requested": false, "accepted": false}
	var rejected := {"requested": true, "accepted": false, "reason": &"unsafe_in_world_probe"}
	if stages.size() != 1 or stages[0] not in ["arm", "resume"] \
			or contexts.size() > 1 or (not contexts.is_empty() and contexts[0] not in ["pilot", "cabin", "rest", "crew", "engineer", "on_foot", "docking", "exit", "exit_refused"]) \
			or activities.size() > 1 or (not activities.is_empty() and activities[0] not in ["convoy", "beacon", "mining", "stationdefense", "scan", "hulk", "ember", "ember-abandon", "breach"]):
		return rejected
	var activity := activities[0] if not activities.is_empty() else "convoy"
	var context := contexts[0] if not contexts.is_empty() else "pilot"
	if activity in ["beacon", "mining", "stationdefense", "scan", "hulk", "ember", "ember-abandon", "breach"] and context != "pilot":
		return rejected
	if context == "engineer":
		if display_name != "X11" and display_name != "x11":
			return rejected
		if not private_input_owned:
			return rejected
	elif display_name != "headless" or private_input_owned:
		return rejected
	# Engine options are consumed before OS.get_cmdline_args(). Inspect the
	# actual driver rather than accepting a user argument claiming Dummy audio.
	if audio_driver_name != "Dummy" or CLI_STARTUP_CHECK in args or "--frame-capture" in args or "--help" in args or not cli_mode(args).is_empty():
		return rejected
	for argument in args:
		if argument.begins_with("--settings-restart"):
			return rejected
	return {"requested": true, "accepted": true, "stage": stages[0], "recovery_context": context, "activity": activity}


## The release template executes this packaged path itself; no --script override.
static func reflection_reentry_probe_request(args: PackedStringArray, display_name: String, audio_name: String, renderer: String, private_profile: bool, capacity: int) -> Dictionary:
	if CLI_REFLECTION_REENTRY not in args:
		return {"requested": false, "accepted": false}
	var accepted := args.count(CLI_REFLECTION_REENTRY) == 1 and display_name.to_lower() == "x11" \
		and audio_name == "Dummy" and renderer == "forward_plus" and private_profile and capacity == 4096
	for argument in args:
		if argument in [CLI_STARTUP_CHECK, "--frame-capture", CLI_VERSION, CLI_SUPPORT_INFO, CLI_SUPPORT_EXPORT] \
			or argument.begins_with("--in-world-interruption-") \
			or argument.begins_with("--settings-restart"):
			accepted = false
	return {"requested": true, "accepted": accepted}


func _has_private_reflection_profile() -> bool:
	var isolated := OS.get_environment("XDG_DATA_HOME").simplify_path()
	return OS.get_environment("MUDDS_PRIVATE_PROBE_INPUT") == "reflection-x11" \
		and OS.get_environment("DISPLAY").begins_with("127.0.0.1:") \
		and FileAccess.file_exists(OS.get_environment("XAUTHORITY")) \
		and isolated.is_absolute_path() and isolated != "/" \
		and isolated != (OS.get_environment("HOME") + "/.local/share").simplify_path() \
		and OS.get_user_data_dir().simplify_path().begins_with(isolated + "/")


static func cli_support_export_path(args: PackedStringArray) -> String:
	var flag_index := args.find(CLI_SUPPORT_EXPORT)
	if flag_index < 0 or flag_index + 1 >= args.size():
		return ""
	return args[flag_index + 1]


func _run_early_support_export(export_root: String) -> void:
	var result: Dictionary
	if export_root.is_empty():
		result = {"accepted": false, "reason": &"support_export_path_missing"}
	else:
		var sink_script := load(SESSION_DIAGNOSTIC_FILE_SINK_PATH) as GDScript
		if sink_script == null or not sink_script.can_instantiate():
			result = {"accepted": false, "reason": &"support_export_unavailable"}
		else:
			var sink: RefCounted = sink_script.new("user://diagnostics")
			result = sink.call(&"export_support_bundle_next_generation", export_root)
	_early_cli_exit_code = 0 if bool(result.get("accepted", false)) else 1
	print("Support export: %s" % ("completed" if _early_cli_exit_code == 0 else "rejected"))
	call_deferred("_quit_after_cli_output")


## Produces only stable build/runtime facts. This intentionally omits paths,
## usernames, hardware identifiers, settings, saves, and environment values.
static func format_cli_output(mode: StringName) -> String:
	var project_name := str(ProjectSettings.get_setting("application/config/name", "Mudds Shipyards"))
	var project_version := str(ProjectSettings.get_setting("application/config/version", "unknown"))
	if mode == &"version":
		return "%s %s" % [project_name, project_version]
	if mode != &"support_info":
		return ""
	var engine_info := Engine.get_version_info()
	var engine_version := str(engine_info.get("string", "unknown"))
	return "\n".join([
		"Project: %s" % project_name,
		"Version: %s" % project_version,
		"Godot: %s" % engine_version,
		"OS: %s" % OS.get_name(),
		"Architecture: %s" % Engine.get_architecture_name(),
		"Renderer: %s" % RenderingServer.get_current_rendering_method(),
		"Display: %s" % DisplayServer.get_name(),
	])


func _exit_tree() -> void:
	# Retire continuations before joining. The worker callable is static and never
	# touches this node, so the join only waits for ResourceLoader; it cannot run
	# stale scene-tree work while this callback is blocked.
	var interrupted_startup := _running
	_startup_generation += 1
	_running = false
	_end_loading_pacing()
	_retire_resource_worker()
	_startup_textures.clear()
	_prewarmed_textures.clear()
	if interrupted_startup and is_instance_valid(_main):
		var incomplete_main := _main
		_main = null
		if incomplete_main.get_parent() == self:
			remove_child(incomplete_main)
		incomplete_main.queue_free()
	# During the explicit probe's quiet window Main is retained outside Boot.
	# Normal child destruction cannot own it if the executable is interrupted.
	if _reflection_reentry_requested and is_instance_valid(_main) and _main.get_parent() == null:
		_main.free()
		_main = null


## Loads and constructs Main behind the loading screen. Awaitable; also safe to
## call and forget, which is what `_ready()` does.
func run_startup() -> Node:
	if _running or is_instance_valid(_main) or not is_inside_tree():
		return _main
	_startup_generation += 1
	var startup_generation := _startup_generation
	_running = true
	var tree := get_tree()

	# Present before working. Until these frames have gone out there is nothing
	# on screen but the engine boot splash, and any long call made here would be
	# indistinguishable from the freeze this whole scene exists to remove.
	for _index in PRESENT_FRAMES:
		await tree.process_frame
		if not _is_startup_current(startup_generation):
			return null
	_first_frame_usec = Time.get_ticks_usec()
	_last_stage_usec = _first_frame_usec
	# The owned workers never touch this node or the scene tree, so they start
	# before the backdrop is decoded on this thread rather than waiting for it.
	var scene_worker_started := _start_resource_workers()
	_screen.attach_backdrop()

	var packed := await _load_main_scene(startup_generation, scene_worker_started)
	if not _is_startup_current(startup_generation):
		return null
	_resources_ready_usec = Time.get_ticks_usec()
	if packed == null:
		_screen.set_stage(
			"Startup failed", 1.0, "scenes/main.tscn could not be loaded",
			"MUDDS SHIPYARDS", "Startup interrupted", 1, 1
		)
		_finish_startup(startup_generation)
		# Like the other failure branches: a package check must fail, not hang
		# until the harness deadline.
		_finish_checked_startup_failure("main scene unavailable")
		return null

	_main = packed.instantiate()
	if not _is_startup_current(startup_generation):
		_main.queue_free()
		_main = null
		return null
	# The saved profile must shape the first environment and renderer work, not
	# arrive after the whole fleet has already warmed the authored High profile.
	var staged := _prepare_staged_main(_main, _startup_graphics_profile)
	if staged:
		_begin_loading_pacing()
	add_child(_main)
	if staged:
		var construction_completed: bool = await _main.call(&"run_staged_startup",
			func(label: String, ratio: float) -> void:
				_on_construction_stage(startup_generation, label, ratio)
		)
		if not _is_startup_current(startup_generation):
			return null
		if not construction_completed:
			var incomplete_main := _main
			_main = null
			if is_instance_valid(incomplete_main):
				if incomplete_main.get_parent() == self:
					remove_child(incomplete_main)
				incomplete_main.queue_free()
			_screen.set_stage(
				"Startup failed", _screen.get_progress(), "The shipyard could not finish loading.",
				"MUDDS SHIPYARDS", "Startup interrupted", 1, 1
			)
			_finish_startup(startup_generation)
			_finish_checked_startup_failure("incomplete shipyard construction")
			return null
		_note_stage("construction", "Shipyard ready")

	# Every frame from here to the end of the fade is presented.
	_end_loading_pacing()
	_startup_textures.clear()
	_prewarmed_textures.clear()

	# Suppressing 3D behind the opaque loading screen was measured and rejected:
	# it does not remove the renderer's one-time warm-up, it collects all of it -
	# including every deferred reflection-probe bake - into the single frame that
	# turns 3D back on, which is exactly the monolithic stall this scene exists to
	# break up. Letting each staged chunk draw spreads that warm-up over frames
	# the loading screen is already repainting between. Construction pacing keeps
	# that property: it never skips an iteration that has a current Camera3D.
	_screen.set_stage(
		"Entering the yard", PHASE_RESOURCES + PHASE_CONSTRUCTION, "Preparing player control",
		"MUDDS SHIPYARDS", "Handoff", 3, 3
	)
	await tree.process_frame
	if not _is_startup_current(startup_generation):
		return null
	_screen.set_stage(
		"Entering the yard", PHASE_RESOURCES + PHASE_CONSTRUCTION + PHASE_HANDOFF, "Yard ready",
		"MUDDS SHIPYARDS", "Handoff", 3, 3
	)
	_interactive_usec = Time.get_ticks_usec()
	_screen.dismiss()
	_note_stage("handoff", "Opening title menu")
	_finish_startup(startup_generation)
	startup_completed.emit(_main)
	if _reflection_reentry_requested:
		_check_retained_reflection_reentry.call_deferred(startup_generation)
	elif CLI_STARTUP_CHECK in startup_command_line():
		_check_presented_menu.call_deferred(startup_generation)
	return _main


## Export templates can disable external --script overrides. This explicit
## package check follows the ordinary boot and only succeeds after the actual
## title menu is presented. The launching harness still owns a wall-clock abort.
func _check_presented_menu(startup_generation: int) -> void:
	var tree := get_tree()
	# The loading overlay intercepts mouse input until its dismissal finishes.
	# A visible button behind that overlay is not an interactive menu yet.
	while is_instance_valid(_screen) and _screen.is_inside_tree():
		await tree.process_frame
		if not is_inside_tree() or startup_generation != _startup_generation:
			return
	await tree.process_frame
	if not is_inside_tree() or startup_generation != _startup_generation:
		return
	if not RenderingServer.get_video_adapter_name().is_empty():
		await RenderingServer.frame_post_draw
		if not is_inside_tree() or startup_generation != _startup_generation:
			return
	var ready := is_title_menu_ready(_main)
	print("STARTUP_MENU_READY_%s: %s" % ["OK" if ready else "FAILED", JSON.stringify(get_startup_report())])
	# A check run is an orderly exit; left open, the next launch on the same
	# profile would offer crash recovery for a session that never crashed.
	if is_instance_valid(_main) and _main.has_method(&"mark_orderly_shutdown"):
		_main.call(&"mark_orderly_shutdown")
	tree.quit(0 if ready else 1)


## Opt-in packaged release lifecycle check. Gameplay authority, preferences,
## geometry, quality and flight tuning remain with the actual loaded Main.
## External ownership still requires the original 300-second abort, zero errors
## and fresh native GPU postprocess steps after the detached quiet interval.
func _check_retained_reflection_reentry(generation: int) -> void:
	var tree := get_tree()
	while is_instance_valid(_screen) and _screen.is_inside_tree():
		await tree.process_frame
		if not _reflection_probe_current(generation):
			return
	if not is_title_menu_ready(_main):
		_reflection_probe_finish(false, "ordinary title menu is unavailable")
		return
	var original_main := _main.get_instance_id()
	var probes := _reflection_probe_ids(_main)
	var persistence: Dictionary = _main.call(&"get_runtime_settings_persistence_report")
	var settings := _main.call(&"get_runtime_settings") as Resource
	if probes.size() != 5 or bool(persistence.get("injected_authority", true)) or settings == null:
		_reflection_probe_finish(false, "five authored probes and the production settings owner are required")
		return
	var preferences: Dictionary = settings.call(&"to_dictionary")
	print("REFLECTION_PROFILE_TIMESTAMP_CAPACITY=%d" % int(ProjectSettings.get_setting_with_override("debug/settings/profiler/max_timestamp_query_elements")))
	# Prime fresh pending work through actual scenario re-entry, then cancel it
	# after one drawn frame. Do not wait for captures to settle before this case.
	remove_child(_main)
	await tree.process_frame
	await tree.process_frame
	if not _reflection_probe_current(generation):
		return
	add_child(_main)
	await tree.process_frame
	await RenderingServer.frame_post_draw
	if not _reflection_probe_current(generation):
		return
	remove_child(_main)
	print("REFLECTION_REENTRY_PENDING_CAPTURE_DETACHED")
	print("REFLECTION_REENTRY_DRAIN_BEGIN")
	if not await _reflection_probe_window(generation, 2200, 16):
		return
	print("REFLECTION_REENTRY_QUIET_BEGIN")
	if not await _reflection_probe_window(generation, 1200, 16):
		return
	print("REFLECTION_REENTRY_QUIET_END")
	print("REFLECTION_REENTRY_RECAPTURE_BEGIN")
	add_child(_main)
	if not await _reflection_probe_window(generation, 1200, 96):
		return
	print("REFLECTION_REENTRY_RECAPTURE_END")
	var restored: Dictionary = _main.call(&"get_runtime_settings_persistence_report")
	_reflection_probe_finish(_main.get_instance_id() == original_main and _main.get_parent() == self \
		and _reflection_probe_ids(_main) == probes and is_title_menu_ready(_main) \
		and settings.call(&"to_dictionary") == preferences \
		and restored.get("store_instance_id") == persistence.get("store_instance_id") \
		and not bool(restored.get("injected_authority", true)), "retained Main/probes/settings and interactive menu")


func _reflection_probe_current(generation: int) -> bool:
	return is_inside_tree() and not is_queued_for_deletion() \
		and generation == _startup_generation and is_instance_valid(_main)


func _reflection_probe_ids(main: Node) -> PackedInt64Array:
	var result := PackedInt64Array()
	for probe: Node in main.find_children("*", "ReflectionProbe", true, false):
		result.append(probe.get_instance_id())
	result.sort()
	return result


func _reflection_probe_window(generation: int, minimum_msec: int, minimum_frames: int) -> bool:
	var began := Time.get_ticks_msec()
	var frames := 0
	while frames < minimum_frames or Time.get_ticks_msec() - began < minimum_msec:
		await get_tree().process_frame
		if not _reflection_probe_current(generation):
			return false
		await RenderingServer.frame_post_draw
		if not _reflection_probe_current(generation):
			return false
		frames += 1
	return true


func _reflection_probe_finish(accepted: bool, reason: String) -> void:
	if is_instance_valid(_main):
		_main.call(&"mark_orderly_shutdown")
	_release_mouse()
	print("REFLECTION_RELEASE_REENTRY_%s: %s" % ["OK" if accepted else "FAILED", reason])
	get_tree().quit(0 if accepted else 1)


static func is_title_menu_ready(main: Node) -> bool:
	if not is_instance_valid(main) or not main.is_inside_tree():
		return false
	# The production HUD retains the actual Begin Shift control. Read its live
	# state without scanning the entire world on every diagnostic physics tick.
	var hud := main.get_node_or_null(^"HUD")
	if is_instance_valid(hud):
		var start: Variant = hud.get(&"_intro_start_button")
		if not is_instance_valid(start) or not start is Button:
			return false
		return hud.is_ancestor_of(start) \
			and start.text.begins_with("BEGIN SHIFT") \
			and start.is_visible_in_tree() and not start.disabled
	for button: Button in main.find_children("*", "Button", true, false):
		if button.text.begins_with("BEGIN SHIFT"):
			return button.is_visible_in_tree() and not button.disabled
	return false


func get_main() -> Node:
	return _main


func get_loading_screen() -> LoadingScreen:
	return _screen


## Honest startup timings, in milliseconds from the boot scene's `_ready()`.
##
## `time_to_first_frame_ms` is when the loading screen was on screen and the
## window was already pumping input. `time_to_interactive_ms` is when the title
## screen's "BEGIN SHIFT" became pressable. `worst_frame_ms` is the longest
## single main-loop iteration between those two, which is the number that decides
## whether the OS thinks the window has stopped responding - a phase that takes a
## second spread over sixty drawn frames costs the player nothing, and a single
## uninterrupted second costs them the window.
func get_startup_report() -> Dictionary:
	return {
		"time_to_first_frame_ms": _ms_since_boot(_first_frame_usec),
		"time_to_resources_ms": _ms_since_boot(_resources_ready_usec),
		"time_to_interactive_ms": _ms_since_boot(_interactive_usec),
		"worst_frame_ms": _worst_frame_ms,
		"construction_iterations": _construction_iterations,
		"construction_presented": _construction_presented,
		"construction_physics_ticks": _construction_physics_ticks,
		"stages": _stage_log.duplicate(true),
		"mouse_free_during_load": _mouse_was_free,
	}


func _ms_since_boot(usec: int) -> float:
	if usec <= 0 or _boot_usec <= 0:
		return 0.0
	return (usec - _boot_usec) / 1000.0


## Hands Main to its staged construction path without naming its types. A typed
## reference to GameFlow or ShipyardWorld here would compile them, and every
## ship they preload, before Boot could draw; resolving one from a separate
## script after the worker returns parses both again on the main thread instead.
## The scene root's own methods need neither.
static func _prepare_staged_main(main: Node, graphics_profile: int) -> bool:
	# The saved profile shapes the world's first construction frames.
	var world := main.get_node_or_null(^"ShipyardWorld")
	if world != null and &"visual_quality_level" in world:
		world.set(&"visual_quality_level", graphics_profile)
	return (
		main.has_method(&"prepare_staged_startup")
		and main.has_method(&"run_staged_startup")
		and bool(main.call(&"prepare_staged_startup"))
	)


## Starts the owned scene worker and, beside it, the texture worker. Returns
## whether the scene worker is running; a refused texture worker only means its
## textures are decoded lazily, exactly as they were before it existed.
func _start_resource_workers() -> bool:
	var worker := Thread.new()
	if worker.start(_load_main_scene_resource) != OK:
		return false
	_resource_worker = worker
	_scene_worker_needs_main_loop = true
	var texture_worker := Thread.new()
	if texture_worker.start(_load_startup_textures) == OK:
		_texture_worker = texture_worker
	return true


func _load_main_scene(startup_generation: int, scene_worker_started: bool) -> PackedScene:
	if not _is_startup_current(startup_generation):
		return null
	var tree := get_tree()
	_screen.set_stage(
		"Loading station data", 0.0, "Reading station scene in the background",
		"MUDDS SHIPYARDS", "Station data", 1, 3
	)
	var worker := _resource_worker
	if not scene_worker_started or worker == null:
		# A worker was refused. Fall back to the blocking load rather than
		# failing to boot; the loading screen is still up, it just stops moving.
		_screen.set_stage(
			"Loading station data", PHASE_RESOURCES, "Fallback resource load",
			"MUDDS SHIPYARDS", "Station data", 1, 3
		)
		var fallback := ResourceLoader.load(
			MAIN_SCENE_PATH,
			"PackedScene",
			ResourceLoader.CACHE_MODE_REUSE
		) as PackedScene
		_note_stage("resources", "Loading station data")
		return fallback
	var texture_worker := _texture_worker
	while worker.is_alive() or (texture_worker != null and texture_worker.is_alive()):
		# Yielding here is the point: the window repaints and pumps input while the
		# owned workers load. A cancelled Boot retires them in `_exit_tree()`;
		# this continuation then observes that its ownership was retired and
		# returns without a second join or a stale scene attachment.
		await tree.process_frame
		if _resource_worker != worker:
			return null
	if _resource_worker != worker:
		return null
	var loaded: Variant = worker.wait_to_finish()
	_resource_worker = null
	_scene_worker_needs_main_loop = false
	var warmed: Dictionary = {}
	if texture_worker != null:
		_texture_worker = null
		warmed = texture_worker.wait_to_finish() as Dictionary
	if not _is_startup_current(startup_generation):
		return null
	var resources := loaded as Dictionary
	if resources.get("scene") != null:
		_startup_textures.assign(warmed.get("textures", []))
		_prewarmed_textures.assign(warmed.get("prewarmed", []))
	_screen.set_stage(
		"Loading station data", PHASE_RESOURCES, "Station scene loaded",
		"MUDDS SHIPYARDS", "Station data", 1, 3
	)
	_note_stage("resources", "Loading station data")
	return resources.get("scene") as PackedScene


## ResourceLoader runs serially on this one owned worker. Keeping the callable
## static is the lifetime boundary: the worker holds no Callable back
## to Boot, and therefore cannot retain or touch a node after cancellation.
static func _load_main_scene_resource() -> Dictionary:
	var scene := ResourceLoader.load(
		MAIN_SCENE_PATH,
		"PackedScene",
		ResourceLoader.CACHE_MODE_REUSE
	) as PackedScene
	# The result retains the resource until the owning main thread joins. This
	# worker never instantiates scenes or changes a texture/material's state.
	return {"scene": scene}


## Runs on the texture worker, beside the scene worker rather than after it.
## The engine compiles scripts one at a time, so the scene worker cannot use a
## second core; decoding these images can. They carry no script, so this worker
## never needs the compiler the scene worker is holding, and a `preload()` of
## the same image on that worker simply waits for this decode to finish.
static func _load_startup_textures() -> Dictionary:
	var textures: Array[Texture2D] = []
	for path: String in STARTUP_TEXTURE_PATHS:
		var texture := ResourceLoader.load(
			path, "Texture2D", ResourceLoader.CACHE_MODE_REUSE
		) as Texture2D
		if texture != null:
			textures.append(texture)
	var prewarmed: Array[Texture2D] = []
	for path: String in STARTUP_PREWARM_TEXTURE_PATHS:
		if not ResourceLoader.exists(path, "Texture2D"):
			continue
		var texture := ResourceLoader.load(
			path, "Texture2D", ResourceLoader.CACHE_MODE_REUSE
		) as Texture2D
		if texture != null:
			prewarmed.append(texture)
	# The result retains the textures until the owning main thread joins.
	return {"textures": textures, "prewarmed": prewarmed}


func _retire_resource_worker() -> void:
	var scene_worker := _resource_worker
	var texture_worker := _texture_worker
	var scene_worker_needs_main_loop := _scene_worker_needs_main_loop
	_resource_worker = null
	_texture_worker = null
	_scene_worker_needs_main_loop = false
	# The texture worker only decodes images. Nothing it waits for is on this
	# thread, so it is always joined here.
	if texture_worker != null and texture_worker.is_started():
		texture_worker.wait_to_finish()
	if scene_worker == null or not scene_worker.is_started():
		return
	if not scene_worker_needs_main_loop or not scene_worker.is_alive():
		scene_worker.wait_to_finish()
		return
	# The scene worker is still inside `ResourceLoader.load()`, and it cannot be
	# joined from here. A load made on a user thread finishes by queueing the
	# scene's resource-changed hookups on the main message queue and waiting for
	# them to run; this thread, blocked in a join, would never run them. That was
	# the quit-during-load hang: each thread waiting for the other, forever.
	# The load cannot be interrupted either, so the worker is retired instead:
	# it keeps its own reference, touches no node, and is joined from the main
	# loop as soon as it has returned.
	_join_retired_scene_worker(get_tree(), scene_worker)


## Joins a retired scene worker once it has returned, polling from the main
## loop. Static, and bound only to the tree and the thread: the Boot that
## retired the worker is usually freed long before the load finishes. If the
## process is exiting instead, no timer fires again; engine shutdown fails the
## remaining loads, and the worker returns without ever having been waited on.
static func _join_retired_scene_worker(tree: SceneTree, worker: Thread) -> void:
	if worker.is_alive():
		tree.create_timer(0.05, true, false, true).timeout.connect(
			_join_retired_scene_worker.bind(tree, worker)
		)
		return
	# Drops the returned scene: nothing asked for it any more.
	worker.wait_to_finish()


## Progress sink handed to [method GameFlow.run_staged_startup]. `ratio` is the
## fraction of construction stages finished, weighted by nothing - it is a plain
## count of real stages that have run.
func _on_construction_stage(startup_generation: int, label: String, ratio: float) -> void:
	if not _is_startup_current(startup_generation) or not is_instance_valid(_screen):
		return
	_screen.set_stage(
		"Building the shipyard",
		PHASE_RESOURCES + PHASE_CONSTRUCTION * clampf(ratio, 0.0, 1.0),
		label,
		"MUDDS SHIPYARDS",
		"Yard construction",
		2,
		3
	)
	_note_stage("construction", label)


func _is_startup_current(startup_generation: int) -> bool:
	return (
		_running
		and startup_generation == _startup_generation
		and is_inside_tree()
		and not is_queued_for_deletion()
	)


func _finish_startup(startup_generation: int) -> void:
	_end_loading_pacing()
	if startup_generation == _startup_generation:
		_startup_textures.clear()
		_prewarmed_textures.clear()
		_running = false


func _note_stage(phase: String, label: String) -> void:
	var now := Time.get_ticks_usec()
	var elapsed := 0.0
	if _last_stage_usec > 0:
		elapsed = (now - _last_stage_usec) / 1000.0
	_last_stage_usec = now
	_stage_log.append({
		"phase": phase,
		"label": label,
		"elapsed_ms": elapsed,
		"at_ms": _ms_since_boot(now),
	})
	# Keep the last completed stage in the normal rotated engine log even if a
	# native graphics fault prevents graceful shutdown. Release stdout is flushed
	# by project.godot. These labels contain no saves, user paths or CLI arguments.
	print("STARTUP %.0f ms (+%.0f ms): %s" % [_ms_since_boot(now), elapsed, label])


## Starts construction pacing. Nothing here changes what is built or in which
## order; it only stops the main loop paying for frames nobody can tell apart.
func _begin_loading_pacing() -> void:
	if _loading_pacing_active:
		return
	_loading_pacing_active = true
	_last_present_usec = Time.get_ticks_usec()
	_present_end_pending = false
	var tree := get_tree()
	if not tree.process_frame.is_connected(_note_loading_iteration_begun):
		tree.process_frame.connect(_note_loading_iteration_begun)
	_construction_iterations = 0
	_construction_presented = 0
	_construction_physics_origin = Engine.get_physics_frames()
	_paced_max_physics_steps = Engine.max_physics_steps_per_frame
	Engine.max_physics_steps_per_frame = mini(
		_paced_max_physics_steps, LOADING_MAX_PHYSICS_STEPS_PER_FRAME
	)


## Idempotent, and safe on every exit path: a loader that never paced restores
## nothing, and one that did puts both engine settings back exactly once.
func _end_loading_pacing() -> void:
	if not _loading_pacing_active:
		return
	_loading_pacing_active = false
	_present_end_pending = false
	if is_inside_tree():
		var tree := get_tree()
		if tree.process_frame.is_connected(_note_loading_iteration_begun):
			tree.process_frame.disconnect(_note_loading_iteration_begun)
	_construction_physics_ticks = Engine.get_physics_frames() - _construction_physics_origin
	RenderingServer.render_loop_enabled = true
	# Leave a value some other owner chose in the meantime alone.
	if Engine.max_physics_steps_per_frame == mini(
			_paced_max_physics_steps, LOADING_MAX_PHYSICS_STEPS_PER_FRAME):
		Engine.max_physics_steps_per_frame = _paced_max_physics_steps


## Decides, once per main-loop iteration, whether this iteration is presented.
##
## Called from `_process`, which runs after the staged builders' continuation
## for this iteration and before the engine draws. With the render loop off the
## engine skips the draw and the swap - and therefore the vsync wait - while it
## goes on pumping window events, so the window stays responsive.
##
## An iteration with a current Camera3D is always presented. Those are the
## frames that draw the yard behind the loading screen, and they are how the
## renderer's one-time warm-up (pipelines, shadow atlases, the once-only
## reflection probe faces) is spread out instead of landing on the frame the
## player first sees the yard. Until a camera exists there is no 3D to warm, the
## only thing on screen is the loading screen, and it is repainted on a clock.
##
## That clock starts when a present has finished, not when it was requested, so
## a display that is slow to present gets the full interval of construction
## between presents instead of presenting on every iteration.
func _pace_loading_presentation(now_usec: int) -> void:
	_construction_iterations += 1
	var viewport := get_viewport()
	var present := (
		now_usec - _last_present_usec >= LOADING_PRESENT_INTERVAL_USEC
		or (viewport != null and viewport.get_camera_3d() != null)
	)
	if present:
		_last_present_usec = now_usec
		_present_end_pending = true
		_construction_presented += 1
	if RenderingServer.render_loop_enabled != present:
		RenderingServer.render_loop_enabled = present


## First signal of a main-loop iteration. If the previous iteration was
## presented, its draw has only just returned: restart the present clock here.
func _note_loading_iteration_begun() -> void:
	if _present_end_pending:
		_present_end_pending = false
		_last_present_usec = Time.get_ticks_usec()


func _release_mouse() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	if not _running:
		return
	# Wall clock between two `_process` calls, which is the length of the
	# main-loop iteration that just finished - the stall the player would have
	# felt. `delta` cannot be used for this: the engine clamps it, so a two-second
	# freeze and a 150 ms one arrive here looking identical.
	var now := Time.get_ticks_usec()
	if _last_frame_usec > 0:
		_worst_frame_ms = maxf(_worst_frame_ms, (now - _last_frame_usec) / 1000.0)
	_last_frame_usec = now
	if _loading_pacing_active:
		_pace_loading_presentation(now)
	if DisplayServer.get_name() == "headless":
		return
	# A regression here is invisible in a screenshot and obvious to a player, so
	# it is recorded rather than assumed: nothing may capture the cursor while
	# the loading screen owns the window.
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		_mouse_was_free = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Reads validated atomic settings (or the eligible legacy fallback) without
## writing user files. Display preferences shape the loading window, and the
## retained graphics profile shapes the world's first construction frames.
## GameFlow still owns the normal settings load and persistence lifecycle.
func _read_accessibility_descriptor() -> Dictionary:
	var settings := RuntimeSettings.new()
	var adapter := RuntimeSettingsStoreAdapter.new(settings)
	var loaded := adapter.load_read_only()
	_startup_graphics_profile = settings.graphics_profile
	print("STARTUP graphics profile=%s" % settings.get_graphics_profile_id())
	if not bool(loaded.get("accepted", false)) and not adapter.can_initialize_defaults(loaded):
		push_warning("Startup could not read stored settings: %s" % str(loaded.get("reason", &"unknown")))
		_display_settings_report = {"applied": false, "reason": &"settings_load_failed"}
		return {}
	var window_report := settings.apply_window_mode()
	var display_report := settings.apply_display_settings()
	_display_settings_report = {
		"applied": bool(window_report.get("applied", false)) or bool(display_report.get("applied", false)),
		"window": window_report,
		"display": display_report,
		"headless": display_report.get("reason", &"") == &"headless",
	}
	return settings.get_accessibility_descriptor()


func get_display_settings_report() -> Dictionary:
	return _display_settings_report.duplicate(true)


## Applies a validated snapshot at the startup boundary and retains only a
## detached report. Tests and alternate boot owners can provide their already
## loaded settings without coupling this loader to persistence.
func apply_runtime_settings(settings: RuntimeSettings) -> Dictionary:
	_startup_graphics_profile = settings.graphics_profile
	var window_report := settings.apply_window_mode()
	var display_report := settings.apply_display_settings()
	_display_settings_report = {
		"applied": bool(window_report.get("applied", false)) or bool(display_report.get("applied", false)),
		"window": window_report,
		"display": display_report,
		"headless": display_report.get("reason", &"") == &"headless",
	}
	return get_display_settings_report()
