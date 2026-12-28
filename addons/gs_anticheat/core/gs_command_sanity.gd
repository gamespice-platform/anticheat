class_name GSCommandSanity
extends RefCounted

## Pure checks on what a client claims, run on the server. Each returns the detection kind it matched, or an empty string when the claim is possible. GameSpice Sim's [code]GSSimCommandSanity[/code] does the checks; without that library nothing is checked, and the log says so. It keeps no state except the command-rate window, and trusts nothing: a NaN, an infinity or a value out of range is a finding, not a crash. The kinds use the same strings as GameSpice Server Security's detectors so a score can mix both.

const SPEED := "cheat.speed"
const TELEPORT := "cheat.teleport"
const TURN := "cheat.aim_snap"
const RATE := "cheat.timing"
const RANGE := "cheat.out_of_range"
const MALFORMED := "cheat.malformed"

var config: GSSuspicionConfig

var _native: RefCounted


func _init(p_config: GSSuspicionConfig = null) -> void:
	config = p_config if p_config != null else GSSuspicionConfig.new()
	_native = GSNativeHooks.make(&"GSSimCommandSanity", "client commands are not checked")


# native-twin: GSSimCommandSanity.check_move
## [param from] to [param to] in [param dt] seconds. A finite step longer than the speed limit allows is SPEED; a non-finite one is MALFORMED.
func check_move(from: Vector3, to: Vector3, dt: float) -> String:
	return "" if _native == null else _native.check_move(config, from, to, dt)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimCommandSanity.check_range
## A position outside the world. With `world_extent` 0 only a non-finite one is refused.
func check_range(pos: Vector3) -> String:
	return "" if _native == null else _native.check_range(config, pos)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimCommandSanity.check_look
## A view change of [param yaw_delta] and [param pitch_delta] degrees in [param dt] seconds.
func check_look(yaw_delta: float, pitch_delta: float, dt: float) -> String:
	return "" if _native == null else _native.check_look(config, yaw_delta, pitch_delta, dt)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimCommandSanity.check_command
## One command arriving from [param player_id] at [param now] seconds. Counts commands in the last second and answers RATE once the limit is passed.
func check_command(player_id: Variant, now: float) -> String:
	return "" if _native == null else _native.check_command(config, player_id, now)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimCommandSanity.forget
func forget(player_id: Variant) -> void:
	if _native != null:
		_native.forget(player_id)  # perf-lint: allow dynamic_call (gs-sim is asked by name)
