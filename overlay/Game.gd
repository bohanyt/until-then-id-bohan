extends Node

signal paused_changed(paused: bool)
signal playthrough_changed(playthrough: int)
signal ng_plus_changed(ng_plus: bool)
signal will_change_scene()

const LAUNCH_SCENE_PATH = "res://scenes/_cutscenes/pre_opening/PreOpening.tscn"
const SCENE_DIR_PATH_BASE = "res://assets/databases/scene_directory.json"
const SCENE_DIR_PATH_RDVT = "res://assets/databases/scene_directory_red_velvet.json"
const DEBUG_USER_CONFIG_PATH = "res://debug_user_config.tres"

const FIRST_SCENE_KEY = "1.1a"
const FLAG_VERBOSE = "verbose"
const INITIAL_UNLOCKED_SCENES = [FIRST_SCENE_KEY, "rdvt.1.1a", "rdvt.2.1a"]

const SceneDirectory = preload("res://data/SceneDirectory.gd")
const SettingsConfig = preload("res://data/SettingsConfig.gd")
const Savegame = preload("res://data/Savegame.gd")
const DistPlatform = preload("res://components/DistPlatform/DistPlatform.gd")
const DebugUserConfig = preload("res://data/DebugUserConfig.gd")

const MainMenuScreen = preload("res://ui/screens/Game/MainMenu/MainMenuScreen.tscn")
const LoadingScreen = preload("res://ui/screens/Game/LoadingScreen/LoadingScreen.tscn")
const BlankScreen = preload("res://ui/screens/Game/BlankScreen.tscn")

const SCREEN_RES_ITEMS = [
	{"name": "1280 x 720", "value": Vector2i(1280, 720)},
	{"name": "1366 x 768", "value": Vector2i(1366, 768)},
	{"name": "1600 x 900", "value": Vector2i(1600, 900)},
	{"name": "1920 x 1080", "value": Vector2i(1920, 1080)},
	{"name": "2560 x 1440", "value": Vector2i(2560, 1440)},
	{"name": "3840 x 2160", "value": Vector2i(3840, 2160)},
	{"name": "2048 x 1152", "value": Vector2i(2048, 1152)},
	{"name": "3200 x 1800", "value": Vector2i(3200, 1800)},
	{"name": "5120 x 2880", "value": Vector2i(5120, 2880)},
	{"name": "7680 x 4320", "value": Vector2i(7680, 4320)},
]

# List of scenes requiring preset adjustments on PS5
const prospero_high_glow = ["1.1c", "4.2a", "6.1c", "lo.1.1b"]
const prospero_ultra_shadows = ["1.4", "6.4", "lo.1.3"]
const prospero_medium_shadows = ["1.8", "3.1", "3.2b", "4.2b", "4.4a", "5.10a", "6.8", "9.2a", "10.10a"]
const prospero_medium_godrays = ["4.2b"]
const prospero_no_msaa = ["5.3", "5.5", "5.6", "5.8", "5.10a", "5.10b", "5.12", "7.4a", "9.3b", "10.1b",
	"10.5", "10.8", "lo.1.1a", "lo.4.2b", "lo.5.3", "lo.6.2", "lo.7.2a", "lo.7.3", "lo.ep", "rdvt.2.9a"]
const prospero_msaa_2x = ["1.1a", "1.4", "1.5a", "1.7e", "1.8", "2.2c", "2.4", "2.5b", "3.1", "3.3b", "3.4d",
	"4.2a", "4.3b", "5.2", "5.9", "5.11", "6.4", "6.5", "6.7b", "6.8", "7.2a", "7.2c", "7.3", "8.1", "8.2b",
	"8.3b", "9.2a", "10.1c", "10.1d", "10.2", "10.3", "10.7", "10.9", "10.10a", "10.11a", "lo.1.3", "lo.1.4",
	"lo.1.5", "lo.1.6", "lo.2.1", "lo.2.4", "lo.2.5", "lo.3.2b", "lo.6.3", "lo.7.1", "lo.8.2", "lo.11",
	"rdvt.2.1b", "rdvt.2.1a", "rdvt.2.2", "rdvt.2.4", "rdvt.2.5"]

# List of scenes requiring preset adjustments on XSX
const scarlett_low_glow = ["1.8", "5.3", "5.5", "5.6", "5.12", "lo.6.2"]
const scarlett_high_bokeh = ["1.8", "2.3", "3.1", "3.3b", "5.2", "5.3", "5.4", "5.5", "5.6", "5.8", "5.9",
	"5.10a", "5.10b", "5.12", "6.8", "7.3", "7.4a", "8.1", "8.3b", "9.2b", "9.3b", "10.1a", "10.1b", "10.1c",
	"10.3", "10.5", "10.8", "10.9", "10.10b", "lo.1.5", "lo.1.6", "lo.2.1", "lo.2.5", "lo.3.4", "lo.5.3",
	"lo.6.2", "lo.6.3", "lo.7.1", "lo.7.3", "lo.11", "lo.ep", "rdvt.1.1a", "rdvt.1.2a"]
const scarlett_no_msaa = ["5.3", "5.10b", "5.12", "9.3b", "10.1b", "10.10b", "lo.6.2"]
const scarlett_msaa_2x = ["rdvt.2.1a"]
const scarlett_medium_volumetrics = ["5.6"]
const scarlett_high_shadows = ["5.6"]
const scarlett_low_bokeh = ["lo.1.1a"]
const scarlett_low_gi = ["lo.6.2"]
const scarlett_medium_ssao = ["lo.6.2"]

# List of scenes requiring preset adjustments on XSS
const lockhart_high_shadows = ["1.8", "5.10b", "lo.6.3", "lo.7.3"]
const lockhart_no_msaa = ["5.5", "5.6", "5.7", "5.10a", "10.5", "10.8", "lo.4.2b", "lo.5.3", "lo.6.3",
	"lo.7.2a", "lo.7.3", "lo.8.2", "lo.9", "lo.ep"]
const lockhart_low_gi = ["5.5", "10.5", "10.8", "lo.4.2b", "lo.5.3", "lo.6.3", "lo.ep"]
const lockhart_no_gi = ["lo.7.3"]
const lockhart_no_ssao = ["5.10b", "lo.7.3"]
const lockhart_low_ssao = ["lo.6.3", "lo.ep"]
const lockhart_no_reflections = ["5.10b"]
const lockhart_low_volumetrics = ["5.10b", "lo.4.2b", "lo.ep"]

var is_restartable = true

# Function used by XSX to switch between Quality and Performance presets
var current_scene = ""
func refresh_preset():
	# XSX/XSS base presets
	if is_xss:
		print("Setting XSS graphics presets")
		_config.reflections_quality = 1 # Enabled
		_config.volumetrics = 3 # Medium
		_config.aa = 3 # MSAA 2x
		_config.gi_quality = 2 # Medium
		_config.shadow_quality = 5 # Ultra
		_config.bokeh_quality = 4 # High
		_config.ssao_quality = 5 # Ultra
		_config.glow_quality = 1 # Medium
	elif is_xsx:
		print("Setting XSX graphics presets")
		_config.reflections_quality = 1 # Enabled
		_config.volumetrics = 4 # High
		_config.aa = 4 # MSAA 4x
		_config.gi_quality = 3 # High
		_config.shadow_quality = 5 # Ultra
		_config.bokeh_quality = 5 # Ultra
		_config.ssao_quality = 5 # Ultra
		_config.glow_quality = 2 # High
		
	if current_scene in scarlett_high_bokeh:
		_config.bokeh_quality = 4
	elif current_scene in scarlett_low_bokeh:
		_config.bokeh_quality = 1

	if current_scene in scarlett_low_glow:
		_config.glow_quality = 1

	if current_scene in scarlett_no_msaa:
		_config.aa = 0
	elif is_xss and current_scene in lockhart_no_msaa:
		_config.aa = 0
	elif is_xsx and current_scene in scarlett_msaa_2x:
		_config.aa = 3

	if current_scene in scarlett_medium_volumetrics:
		_config.volumetrics = 3
	elif is_xss and current_scene in lockhart_low_volumetrics:
		_config.volumetrics = 2

	if is_xss and current_scene in lockhart_high_shadows:
		_config.shadow_quality = 4
	elif current_scene in scarlett_high_shadows:
		_config.shadow_quality = 4

	if current_scene in scarlett_low_gi:
		_config.gi_quality = 1
	elif is_xss and current_scene in lockhart_no_gi:
		_config.gi_quality = 0
	elif is_xss and current_scene in lockhart_low_gi:
		_config.gi_quality = 1

	if current_scene in scarlett_medium_ssao:
		_config.ssao_quality = 3
	elif is_xss and current_scene in lockhart_no_ssao:
		_config.ssao_quality = 0
	elif is_xss and current_scene in lockhart_low_ssao:
		_config.ssao_quality = 1

	if is_xss and current_scene in lockhart_no_reflections:
		_config.reflections_quality = 0


var is_prospero = false
var is_xsx = false
var is_xss = false
var save_source = false
var is_in_2d_cam = false
var was_scene_completed = false
var is_main_game = true

func sync_res() -> void:
	if is_in_2d_cam:
		print("Entering 2D scene")
		get_viewport().disable_3d = true
	else:
		print("Entering 3D scene")
		get_viewport().disable_3d = false

var lock_ui_backing_out = false

var global_cursor_pos = Vector2(-1, -1)

var paused: bool:
	set(value):
		get_tree().paused = value
		paused_changed.emit(value)
	get:
		return get_tree().paused

var playthrough: int:
	set(value):
		if value == playthrough:
			return

		assert(value >= 1 && value <= Constants.PLAYTHROUGH_COUNT)
		savegame.playthrough = value
		save_savegame()
		playthrough_changed.emit(playthrough)
	get:
		return savegame.playthrough

var time: int:
	set(value):
		time = value
		_time_pivot = int(Time.get_unix_time_from_system())
	get:
		return time + int(Time.get_unix_time_from_system()) - _time_pivot

var has_internet = true  # TODO relocate this state somewhere else appropriate

var scene_directories: Array[SceneDirectory] = []
var first_run: bool:
	set(value):
		savegame.first_run = value
		save_savegame()
	get:
		return savegame.first_run

var ng_plus: bool:
	set(value):
		if savegame.ng_plus != value:
			savegame.ng_plus = value
			save_savegame()
			ng_plus_changed.emit(value)
	get:
		return savegame.ng_plus

var savegame: Savegame: #readonly
	get:
		return savegame

var _config: SettingsConfig
var config: SettingsConfig: #readonly
	get:
		return _config

var _debug_user_config: DebugUserConfig
var debug_user_config: DebugUserConfig:
	get:
		return _debug_user_config

var dist_platform: DistPlatform:
	get:
		return dist_platform

var _time_pivot := 0
var _cmd_user_args := {} # Map<String, String>
var _scene_params := {}
var corrupted_flag := false
var skip_demo_save_flag := false

func _enter_tree():
	self.time = 1415950200


func _exit_tree():
	print("Until then...")


func _ready():
	is_prospero = OS.get_name() == "Prospero"
	is_xsx = OS.get_name() == "xsx"
	save_source = ProjectSettings.get_setting("rendering/shader_compiler/shader_cache/save_source")

	seed(42069)

	_read_cmd_user_args()
	_setup_debug_user_config()
	_setup_dist_platform()
	_setup_indonesian_ui_translation()
	_setup_settings_config()

	_load_savegame()
	_load_scene_directories()
	

func _load_scene_directories():
	var SCENE_DIR_PATHS = [SCENE_DIR_PATH_BASE, SCENE_DIR_PATH_RDVT]
	for path in SCENE_DIR_PATHS:
		var scene_directory = SceneDirectory.new(Utils.read_json_file(path))
		scene_directories.append(scene_directory)
	

func _read_cmd_user_args():
	for arg in OS.get_cmdline_user_args():
		if arg.find("=") > -1:
			var key_value = arg.split("=")
			_cmd_user_args[key_value[0].lstrip("--")] = key_value[1]
		else:
			_cmd_user_args[arg.lstrip("--")] = ""


func _setup_dist_platform():
	if Utils.has_feature("steam"):
		var SteamPlatform = load("res://components/DistPlatform/SteamPlatform.gd")
		dist_platform = SteamPlatform.new()
	elif OS.get_name() == "xsx":
		var XboxPlatform = load("res://components/DistPlatform/XboxPlatform.gd")
		dist_platform = XboxPlatform.new()
		is_xss = dist_platform.is_xss()
	elif Utils.has_feature("prospero"):
		var PSPlatform = load("res://components/DistPlatform/PlaystationPlatform.gd")
		dist_platform = PSPlatform.new()
	else:
		dist_platform = DistPlatform.new()
		print("No dist platform detected")

	add_child(dist_platform)

	var success = dist_platform.setup()
	if success:
		print("Dist platform setup success")
	else:
		print("Dist platform setup failed")
		get_tree().quit(1)


func _load_resource(path: String, default: Callable, save: bool = true):  # default: () -> Resource
	if ResourceLoader.exists(path):
		return load(path)
	else:
		var res = default.call()
		if save:
			ResourceSaver.save(res, path)
		return res

func _load_savegame():
	# Eliminate some indeterminism by always having empty savegame on record/replay
	if Game.record_replay_is_active():
		savegame = Savegame.new()
		return

	if not FileAccess.file_exists(Constants.SAVEGAME_PATH):
		#savegame is missing
		#fill it with a default save
		#this will trigger either new game or demo save check down the line
		savegame = Savegame.new()
		return

	if not _try_load_savegame(Constants.SAVEGAME_PATH):
		printerr("ERROR: Main save failed to load. Trying backup save...")
		
		if not _try_load_savegame(Constants.SAVEGAME_BAK_PATH):
			printerr("ERROR: Backup save failed to load.")
			#backup save failed to load
			#fill it with a default save for now
			savegame = Savegame.new()

func _try_load_savegame(path) -> bool:
	var save = _load_resource(path, func(): return null)

	if save == null:
		return false

	if save.md5 == Constants.OLD_SAVE_VERSION_MAGIC:
		#old version, migrate
		save.migrate()
		corrupted_flag = false
		savegame = save
		save_savegame()
		return true

	elif save.md5 != save.compute_md5():
		#something's not right
		#consider savegame corrupted
		printerr("ERROR: Save corruption detected.")
		corrupted_flag = true
		return false

	corrupted_flag = false
	savegame = save
	return true


func _setup_indonesian_ui_translation():
	# Register locale `id` UI strings before SettingsConfig applies TranslationServer.set_locale.
	# Use load() instead of class_name so patched PCK does not depend on global class cache.
	var loader_script = load("res://IndonesianTranslationLoader.gd")
	if loader_script == null:
		push_warning("Indonesian UI translation loader script missing; English UI fallback remains.")
		return
	var err: Error = loader_script.load_and_register("res://assets/locales/ui-runtime-id.json")
	if err != OK:
		push_warning("Indonesian UI translation failed to register (error %s); English UI fallback remains." % err)


func _setup_settings_config():
	if Game.record_replay_is_active():
		# Eliminate some indeterminism by always having default settings on record/replay
		# TODO: What about testing on other locales?
		_config = get_default_config()
	else:
		_config = _load_resource(Constants.SETTINGS_CONFIG_PATH, get_default_config)

	assert(config is SettingsConfig)

	if save_source && !is_prospero && !is_xsx:
		print("NOTE: Saving of shader source to shader cache enabled (for console shader generation).")
	
	if is_prospero:
		print("Setting Prospero resolution 2560x1440")
		_config.screen_res = Vector2i(2560, 1440)
		_config.fullscreen = true
		
	if is_xsx:
		if Game.dist_platform.is_xss():
			print("Setting XSS resolution 1920x1080")
			_config.screen_res = Vector2i(1920, 1080)
		else:
			print("Setting XSX resolution 2560x1440")
			_config.screen_res = Vector2i(2560, 1440)
		_config.fullscreen = true

	# PS5 base preset
	if is_prospero || save_source:
		print("Setting Prospero graphics presets:")
		print("Reflections: Enabled")
		_config.reflections_quality = 1 # Enabled
		print("Volumetric Lights: High")
		_config.volumetrics = 4 # High
		print("Anti-Aliasing: MSAA 4x")
		_config.aa = 4 # MSAA 4x
		print("Global Illumination: Medium")
		_config.gi_quality = 2 # Medium
		print("Shadows: High")
		_config.shadow_quality = 4 # High
		print("Bokeh: High")
		_config.bokeh_quality = 4 # High
		print("Ambient Occlusion: High")
		_config.ssao_quality = 4 # High
		print("Glow: Medium")
		_config.glow_quality = 1 # Medium
		
	# XSX/XSS base presets
	if is_xss:
		print("Setting XSS graphics presets:")
		print("Reflections: Enabled")
		_config.reflections_quality = 1 # Enabled
		print("Volumetric Lights: Medium")
		_config.volumetrics = 3 # Medium
		print("Anti-Aliasing: MSAA 2x")
		_config.aa = 3 # MSAA 2x
		print("Global Illumination: Medium")
		_config.gi_quality = 2 # Medium
		print("Shadows: Ultra")
		_config.shadow_quality = 5 # Ultra
		print("Bokeh: High")
		_config.bokeh_quality = 4 # High
		print("Ambient Occlusion: Ultra")
		_config.ssao_quality = 5 # Ultra
		print("Glow: Medium")
		_config.glow_quality = 1 # Medium
	elif is_xsx:
		print("Setting XSX graphics presets:")
		print("Reflections: Enabled")
		_config.reflections_quality = 1 # Enabled
		print("Volumetric Lights: High")
		_config.volumetrics = 4 # High
		print("Anti-Aliasing: MSAA 4x")
		_config.aa = 4 # MSAA 4x
		print("Global Illumination: High")
		_config.gi_quality = 3 # High
		print("Shadows: Ultra")
		_config.shadow_quality = 5 # Ultra
		print("Bokeh: Ultra")
		_config.bokeh_quality = 5 # Ultra
		print("Ambient Occlusion: Ultra")
		_config.ssao_quality = 5 # Ultra
		print("Glow: High")
		_config.glow_quality = 2 # High

	# Unlock all scenes by default in PS5 and XSX debug builds.
	if (is_prospero || is_xsx) && Utils.is_debug():
		_config.debug_unlock_all_scenes = true

	if _config.setup(get_viewport()):
		save_config()
	_config.apply()


func get_default_config():
	var config = SettingsConfig.new()
	config.locale = Utils.get_best_available_locale_from_os()
	if not (is_xsx or is_prospero):
		var screen_size = DisplayServer.screen_get_size()
		var res_set = false
		for _res in SCREEN_RES_ITEMS:
			if _res.value.y == screen_size.y:
				config.screen_res = _res.value
				res_set = true
				break
		if not res_set:
			screen_size = Vector2(1280, 720)
	if not (is_xsx or is_prospero):
		config.framecap_ext = 3 # Default to 60 FPS
	return config


func _setup_debug_user_config():
	_debug_user_config = _load_resource(
		DEBUG_USER_CONFIG_PATH, func(): return DebugUserConfig.new(), false
	)


func save_savegame():
	if Game.record_replay_is_active():
		return

	if FileAccess.file_exists(Constants.SAVEGAME_PATH):
		var dir = DirAccess.open(Constants.SAVEGAME_PATH.get_base_dir())
		dir.copy(Constants.SAVEGAME_PATH, Constants.SAVEGAME_BAK_PATH)

	ResourceSaver.save(savegame, Constants.SAVEGAME_PATH)

func save_config():
	ResourceSaver.save(_config, Constants.SETTINGS_CONFIG_PATH)


func start():
	if not is_new_game():
		to_scene_key(savegame.current_scene_key)

func is_pausable():
	return not Game.paused

func is_new_game() -> bool:
	return savegame.current_scene_key == FIRST_SCENE_KEY and not savegame.ng_plus


func is_scene_key_valid(scene_key: String) -> bool:
	for sd in scene_directories:
		if sd.scene_exists(scene_key):
			return true
	return false 


func get_scene_param(key: String, default = null):
	return _scene_params.get(key, default)


func has_scene_param(key: String) -> bool:
	return _scene_params.has(key)


# Use this instead of `get_tree().change_scene_to_file()`
func change_scene(path: String, params: Dictionary = {}):
	change_scene_to(load(path), params)


# Use this instead of `get_tree().change_scene_to_packed()`
func change_scene_to(packed_scene: PackedScene, params: Dictionary = {}):
	will_change_scene.emit()
	_scene_params = params
	
	# AT: Free any cached conversation
	Utils.cached_conversations.clear()

	# AT: Explicitly freeing the current scene prior loading the new one to avoid mem spikes
	get_tree().current_scene.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	
	get_tree().change_scene_to_packed(packed_scene)

func _use_threaded_loading() -> bool:
	return false


func to_scene_key(key: String, params: Dictionary = {}, no_load_screen: bool = false):
	assert(is_scene_key_valid(key))

	if Utils.is_debug():
		print("Loading scene: ", key)
		StatsMonitor.set_scene_id_label(key)

	var last_scene = Utils.get_root_scene()
	var last_key = ""
	var new_chapter_text = ""

	if last_scene is Scene:
		last_key = last_scene.key
		await last_scene.exit_scene()

	#TODO: Reimplement
#	if not no_load_screen and scene_directory.is_from_different_chapters(key, last_key):
#		var chapter_index = scene_directory.get_scene_info(key).chapter_index
#		new_chapter_text = scene_directory.get_chapter_name(chapter_index)

	if not key in ["pre_opening", "credits", "lo.post"]:
		savegame.current_scene_key = key
		savegame.unlock_scene(key)

	save_savegame()

	var intermediate_screen = BlankScreen if no_load_screen else LoadingScreen
	if no_load_screen:
		change_scene_to(BlankScreen)
	else:
		change_scene_to(LoadingScreen, { "chapter_text": new_chapter_text })

	Story.clear_cache()
	FocusManager.clear()

	# Prevent getting stuck in main menu after choosing/continuing
	# 	 a scene that takes very long to load
	await Utils.wait_frames(2)
	
	var path
	for sd in scene_directories:
		if sd.scene_exists(key):
			var scene_info = sd.get_scene_info(key)
			path = scene_info.path
			if Utils.has_feature("steam"):
				if key == "lo.post" or key == "credits":
					dist_platform.set_custom_state("#Status_Credits", "")
				elif key == "pre_opening":
					dist_platform.set_custom_state("", "")
				else:
					dist_platform.set_custom_state("#Status_Playing", TranslationServer.translate(scene_info.master_name))

	var scene = null
	var t0 = Time.get_ticks_msec()

	if _use_threaded_loading():
		assert(ResourceLoader.load_threaded_request(path) == OK)

		while true:
			var status = ResourceLoader.load_threaded_get_status(path)

			if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await Utils.wait(0.5)
			else:
				assert(status == ResourceLoader.THREAD_LOAD_LOADED)
				scene = ResourceLoader.load_threaded_get(path)
				break
	else:
		scene = load(path)
		await Utils.wait(1)

	# João H.: Track some state for the text skip logic
	is_main_game = true
	if "rdvt" in key:
		is_main_game = false

	was_scene_completed = is_next_scene_unlocked(key)

	is_in_2d_cam = false
	sync_res()

	# Reset the virtual cursor state.
	Utils.is_virtual_cursor_active = false

	if scene != null and scene is PackedScene:
		
		# MaxEnt: Adjust PS5/XSX presets in specific scenes to fix artifacts or performances
		if is_prospero || save_source:
			if key in prospero_high_glow:
				_config.glow_quality = 2
			else:
				_config.glow_quality = 1
			if  key in prospero_ultra_shadows:
				_config.shadow_quality = 5
			elif key in prospero_medium_shadows:
				_config.shadow_quality = 3
			else:
				_config.shadow_quality = 4
			if key in prospero_medium_godrays:
				_config.volumetrics = 1
			else:
				_config.volumetrics = 4
			if key in prospero_no_msaa:
				_config.aa = 0
			elif key in prospero_msaa_2x:
				_config.aa = 3
			else:
				_config.aa = 4
		elif is_xsx:
			current_scene = key
			refresh_preset()
	
		params["scene_key"] = key
		await change_scene_to(scene, params)
	else:
		print("Tried to change scene to '%s' but failed miserably" % path)
		get_tree().quit(1)


func to_next_scene(params: Dictionary = {}, no_load_screen: bool = false):
	var next_scene_key = ""
	var scene_key = ""
	var scene = Utils.get_root_scene()

	if scene is Scene:
		scene_key = scene.key
	
	for sd in scene_directories:
		if sd.scene_exists(scene_key):
			next_scene_key = sd.get_next_scene_key_of(scene_key)

	if next_scene_key != "":
		for sd in scene_directories:
			if sd.scene_exists(next_scene_key) and sd.get_scene_info(next_scene_key).is_hidden():
				no_load_screen = true

		to_scene_key(next_scene_key, params, no_load_screen)
	else:
		print("Tried to go to next scene of '%s' but failed miserably" % scene_key)
		get_tree().quit(1)

func is_next_scene_unlocked(scene_key):
	var next_scene_key = ""
	
	for sd in scene_directories:
		if sd.scene_exists(scene_key):
			next_scene_key = sd.get_next_scene_key_of(scene_key)

	if next_scene_key != "":
		if savegame.is_scene_unlocked(next_scene_key):
			return true
	return false

func test_scene_and_quit(key: String, duration: float):
	await to_scene_key(key)
	await Utils.wait(duration)
	get_tree().quit()


func launch():
	change_scene(LAUNCH_SCENE_PATH)


func go_to_main_menu():
	AudioUtils.stop_all_persists()
	FocusManager.clear()

	# MaxEnt: Always reset back to default values when going to main menu on PS5
	if is_prospero || save_source:
		_config.glow_quality = 1
		_config.shadow_quality = 4
		_config.volumetrics = 4

	is_in_2d_cam = false
	sync_res()

	if savegame.ng_plus and not savegame.ng_plus_shown_post:
		savegame.ng_plus_shown_post = true
		to_scene_key("lo.post")
	elif is_new_game():
		to_scene_key(FIRST_SCENE_KEY, {"with_main_menu": true})
	else:
		change_scene_to(MainMenuScreen)


func get_cmd_user_arg(name: String, default = null):
	if _cmd_user_args.has(name):
		return _cmd_user_args.get(name)
	else:
		return default


func is_verbose() -> bool:
	return OS.get_cmdline_args().has(FLAG_VERBOSE)


func has_demo_save() -> bool:
	if OS.get_name() == "Prospero" or OS.get_name() == "nx" or OS.get_name() == "xsx":
		return false
	return FileAccess.file_exists(get_demo_save_path())


func get_demo_base_path():
	var s_file = "savegame.res"
	var base_dir = ProjectSettings.globalize_path("user://")
	base_dir = base_dir.replace("Until Then/", "Until Then Demo/")

	return base_dir


func get_demo_save_path():
	return get_demo_base_path() + "savegame.res"


func record_replay_is_active() -> bool:
	return is_instance_valid(RecordReplay) and not RecordReplay.is_queued_for_deletion()


func record_replay_pause() -> void:
	if record_replay_is_active():
		# This is not an encapsulation violation. (More like autoload abuse)
		# This is intentionally named with an underscore to discourage and hopefully prevent
		#   direct use of this method. See its definition.
		RecordReplay._pause()


func record_replay_resume() -> void:
	if record_replay_is_active():
		# This is not an encapsulation violation. (More like autoload abuse)
		# This is intentionally named with an underscore to discourage and hopefully prevent
		#   direct use of this method. See its definition.
		RecordReplay._resume()
