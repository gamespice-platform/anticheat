class_name GSSuspicion
extends RefCounted

## A decaying suspicion score per player. Detectors (GameSpice Server Security ships speed, teleport and aim-snap ones) report what they saw; this adds it up, forgives it over time, and says which level the player has reached. It never acts: the game kicks or bans, so a wrong score costs a log line, not a good player's account.
## The scores live in GameSpice Sim's [code]GSSimSuspicion[/code]; without that library nobody is scored, and [method observe] fails with the reason.

enum Level { NONE, WARN, KICK, BAN }

var config: GSSuspicionConfig
## Players forgotten to stay inside `max_players`.
var evicted: int:
	get:
		return 0 if _native == null else _native.evicted()  # perf-lint: allow dynamic_call (gs-sim is asked by name)

var _native: RefCounted


func _init(p_config: GSSuspicionConfig = null) -> void:
	config = p_config if p_config != null else GSSuspicionConfig.new()
	_native = GSNativeHooks.make(&"GSSimSuspicion", "players are not scored")
	if _native != null:
		_native.set_weights(config.weight_table())


static func level_name(level: int) -> String:
	return String(Level.keys()[level]).to_lower()


# native-twin: GSSimSuspicion.observe
## Adds one detection for [param player_id] at [param now] (seconds). The argument order matches the detected signal of GameSpice Server Security, so it can be connected straight to a handler. Returns a GSResult whose value is {score, level, changed}.
func observe(player_id: Variant, kind: StringName, impossible: bool = false, now: float = -1.0) -> GSResult:
	if _native == null:
		return GSResult.fail(GSError.CODE_STATE, "GameSpice Sim's library is not loaded, so nobody is scored")
	var seen: Dictionary[String, Variant] = _native.observe(config, player_id, kind, impossible, now)  # perf-lint: allow dynamic_call (gs-sim is asked by name)
	return GSResult.fail(GSError.CODE_INVALID, "suspicion needs a player id") if seen.is_empty() else GSResult.success(seen)


# native-twin: GSSimSuspicion.score
## The score after decay; 0 for a player never seen.
func score(player_id: Variant, now: float = -1.0) -> float:
	return 0.0 if _native == null else _native.score(config, player_id, now)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimSuspicion.level
func level(player_id: Variant, now: float = -1.0) -> int:
	return Level.NONE if _native == null else _native.level(config, player_id, now)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimSuspicion.events
## Detections counted for a player since they were first seen.
func events(player_id: Variant) -> int:
	return 0 if _native == null else _native.events(player_id)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimSuspicion.history
## The newest detections of a player, oldest first, as [{kind, impossible, at}]: what a person reads before acting on a score. Bounded by `history_per_player`.
func history(player_id: Variant) -> Array:
	var none: Array[Dictionary]
	return none if _native == null else _native.history(player_id)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


## Clears a player's score and history after a person reviewed them (the detection count is kept).
func reset(player_id: Variant) -> void:
	if _native != null:
		_native.reset(player_id)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


## Everything tracked, as plain data a game can store: {id: {score, at, level, events, recent}}. Times are the clock's own, so only reload it where the same clock runs.
func to_dict() -> Dictionary:
	return {} if _native == null else _native.to_dict()  # perf-lint: allow dynamic_call (gs-sim is asked by name)


## Replaces what is tracked with [param data] from [method to_dict]. Entries with the wrong shape are skipped; the value is how many.
func load_dict(data: Dictionary) -> GSResult:
	if _native == null:
		return GSResult.fail(GSError.CODE_STATE, "GameSpice Sim's library is not loaded, so nothing is tracked")
	return GSResult.success(_native.load_dict(data))  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimSuspicion.forget
func forget(player_id: Variant) -> void:
	if _native != null:
		_native.forget(player_id)  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimSuspicion.size
func size() -> int:
	return 0 if _native == null else _native.size()  # perf-lint: allow dynamic_call (gs-sim is asked by name)


# native-twin: GSSimSuspicion.top
## The [param n] highest scores, as [{id, score, level}], worst first. [param n] of 0 returns everyone.
func top(n: int = 10, now: float = -1.0) -> Array:
	var none: Array[Dictionary]
	return none if _native == null else _native.top(config, n, now)  # perf-lint: allow dynamic_call (gs-sim is asked by name)
