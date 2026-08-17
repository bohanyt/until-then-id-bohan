extends RefCounted
class_name IndonesianTranslationLoader
## Standalone Godot 4.1 helper: load a JSON key→Indonesian map into TranslationServer.
## Missing, empty, or omitted keys intentionally fall back to English (no message added).

const DEFAULT_RUNTIME_PATH := "res://assets/locales/ui-runtime-id.json"
const LOCALE_ID := "id"


## Load JSON and register an `id` Translation. Returns the Translation on success.
## Fails clearly via push_error + returned error code; never invents strings.
static func load_and_register(path: String = DEFAULT_RUNTIME_PATH) -> Error:
	var result = _load_translation(path)
	if typeof(result) == TYPE_INT:
		return result as Error
	var translation: Translation = result
	TranslationServer.add_translation(translation)
	return OK


## Same as load_and_register but returns the Translation (or null on failure).
static func load_translation(path: String = DEFAULT_RUNTIME_PATH) -> Translation:
	var result = _load_translation(path)
	if typeof(result) == TYPE_INT:
		return null
	return result as Translation


static func _load_translation(path: String):
	if path == null or path.is_empty():
		push_error("IndonesianTranslationLoader: path is empty")
		return ERR_INVALID_PARAMETER

	if not FileAccess.file_exists(path):
		push_error("IndonesianTranslationLoader: file not found: %s" % path)
		return ERR_FILE_NOT_FOUND

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error(
			"IndonesianTranslationLoader: cannot open %s (error %s)"
			% [path, FileAccess.get_open_error()]
		)
		return FileAccess.get_open_error()

	var text := file.get_as_text()
	file.close()

	var data = JSON.parse_string(text)
	if data == null or typeof(data) != TYPE_DICTIONARY:
		push_error("IndonesianTranslationLoader: invalid JSON object in %s" % path)
		return ERR_PARSE_ERROR

	var dict: Dictionary = data
	if dict.has("incomplete") and bool(dict["incomplete"]):
		push_warning(
			"IndonesianTranslationLoader: loading incomplete catalog from %s (English fallback for gaps)"
			% path
		)

	var messages = dict.get("messages", null)
	if messages == null or typeof(messages) != TYPE_DICTIONARY:
		push_error("IndonesianTranslationLoader: missing messages object in %s" % path)
		return ERR_PARSE_ERROR

	var translation := Translation.new()
	translation.locale = LOCALE_ID

	var added := 0
	var skipped := 0
	for key in messages.keys():
		var key_str := str(key)
		if key_str.is_empty() or key_str.begins_with("UNRESOLVED_"):
			skipped += 1
			continue
		var value = messages[key]
		if value == null:
			skipped += 1
			continue
		var value_str := str(value)
		if value_str.strip_edges().is_empty():
			# Preserve English fallback: do not register empty messages.
			skipped += 1
			continue
		translation.add_message(key_str, value_str)
		added += 1

	if added == 0:
		push_error(
			"IndonesianTranslationLoader: no usable messages in %s (skipped=%d)"
			% [path, skipped]
		)
		return ERR_DOES_NOT_EXIST

	print(
		"IndonesianTranslationLoader: registered locale '%s' with %d messages (skipped=%d) from %s"
		% [LOCALE_ID, added, skipped, path]
	)
	return translation
