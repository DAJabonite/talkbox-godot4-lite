class_name TalkBoxRunner
extends Node
## JSON-driven branching dialogue runner with flags, inventory conditions, and signals.

signal line_started(node_id: String, speaker: String, text: String, mood: String)
signal choices_ready(choices: Array)
signal dialogue_finished()
signal state_changed(flags: Dictionary, items: Array)

var graph: Dictionary = {}
var current_id: String = ""
var flags: Dictionary = {}
var items: Array[String] = []

func load_json_file(res_path: String) -> bool:
	if not FileAccess.file_exists(res_path):
		push_error("TalkBoxRunner: missing dialogue file: " + res_path)
		return false
	var raw := FileAccess.get_file_as_string(res_path)
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("nodes"):
		push_error("TalkBoxRunner: invalid dialogue JSON schema")
		return false
	graph = parsed
	return true

func start(entry_id: String = "") -> void:
	var target := entry_id if entry_id != "" else str(graph.get("start", ""))
	_enter_node(target)

func _enter_node(node_id: String) -> void:
	var nodes: Dictionary = graph.get("nodes", {})
	if node_id == "" or not nodes.has(node_id):
		current_id = ""
		dialogue_finished.emit()
		return
	current_id = node_id
	var node: Dictionary = nodes[node_id]

	var flag_name := str(node.get("set_flag", ""))
	if flag_name != "":
		flags[flag_name] = true
	var item_name := str(node.get("give_item", ""))
	if item_name != "" and not items.has(item_name):
		items.append(item_name)
	if flag_name != "" or item_name != "":
		state_changed.emit(flags, items)

	line_started.emit(
		node_id,
		str(node.get("speaker", "")),
		str(node.get("text", "")),
		str(node.get("mood", "neutral"))
	)
	var visible_choices := _filter_choices(node.get("choices", []))
	if visible_choices.size() > 0:
		choices_ready.emit(visible_choices)

func advance() -> void:
	var nodes: Dictionary = graph.get("nodes", {})
	if current_id == "" or not nodes.has(current_id):
		return
	var node: Dictionary = nodes[current_id]
	if _filter_choices(node.get("choices", [])).size() > 0:
		return
	_enter_node(str(node.get("next", "")))

func select_choice(choice: Dictionary) -> void:
	_enter_node(str(choice.get("next", "")))

func _filter_choices(raw_choices: Array) -> Array:
	var out: Array = []
	for ch in raw_choices:
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var req_item := str(ch.get("require_item", ""))
		if req_item != "" and not items.has(req_item):
			continue
		var hide_item := str(ch.get("hide_if_item", ""))
		if hide_item != "" and items.has(hide_item):
			continue
		var req_flag := str(ch.get("require_flag", ""))
		if req_flag != "" and not bool(flags.get(req_flag, false)):
			continue
		out.append(ch)
	return out

func export_state() -> Dictionary:
	return {
		"current_id": current_id,
		"flags": flags.duplicate(true),
		"items": items.duplicate(),
	}

func import_state(state: Dictionary) -> void:
	flags = state.get("flags", {}).duplicate(true)
	items.clear()
	for it in state.get("items", []):
		items.append(str(it))
	state_changed.emit(flags, items)
	var saved_id := str(state.get("current_id", ""))
	if saved_id != "":
		_enter_node(saved_id)
