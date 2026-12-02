extends GSGameVisualQaCapture

## The visual QA capture of the modern weapons, on gs-game's shared tool (gs-game docs/visual-qa.md): each weapon's clips from the
## first-person camera (the [ZzViewModel] and its arms), behind-right and an opponent in front (a plain person holding the same
## weapon as a [ZzWorldModel], as everybody else sees it). Run through tools/visual_qa_shot.sh.
##
## Layers: the view model draws on 1 << 17 (hidden from the outside cameras by the shared views), the person and its weapon on
## BODY_LAYER, which the first-person camera does not draw.

const BODY_LAYER := 1 << 18
const VIEW_LAYER := 1 << 17
const IDS: Array[StringName] = [
	ZzWeaponIds.M4, ZzWeaponIds.SNIPER, ZzWeaponIds.KNIFE, ZzWeaponIds.PISTOL, ZzWeaponIds.SHOTGUN, ZzWeaponIds.SMG,
	ZzWeaponIds.FRAG, ZzWeaponIds.VSS, ZzWeaponIds.REVOLVER, ZzWeaponIds.MP5, ZzWeaponIds.SPAS, ZzWeaponIds.LMG,
	ZzWeaponIds.DMR, ZzWeaponIds.M79, ZzWeaponIds.AK, ZzWeaponIds.SCAR, ZzWeaponIds.BREN, ZzWeaponIds.GLOCK,
	ZzWeaponIds.DEAGLE, ZzWeaponIds.P90, ZzWeaponIds.AA12, ZzWeaponIds.RPG, ZzWeaponIds.MACHETE, ZzWeaponIds.BAT,
	ZzWeaponIds.CROWBAR, ZzWeaponIds.AXE, ZzWeaponIds.SLEDGE, ZzWeaponIds.HUNTING,
]

var _view: ZzViewModel = null
var _world: ZzWorldModel = null
var _person: Node3D = null
var _figure: GSHumanoidFigure = null
var _net: ZzFakeNet = null
var _id: StringName = &""
var _done: Dictionary = {}
var _primed := false


func _items() -> PackedStringArray:
	var ids := PackedStringArray()
	for id in IDS:
		ids.append(String(id))
	return ids


func _clips(item: String) -> PackedStringArray:
	var motion := ZzWeaponArt.motion_of(StringName(item))
	if motion == &"gun":
		return PackedStringArray(["fire", "reload", "aim", "inspect", "holster"])
	return PackedStringArray(["use", "inspect", "holster"])


func _build() -> void:
	build_stage()
	first_person.cull_mask = 0xFFFFF & ~BODY_LAYER
	# The game's view camera has a tight near plane; the stage default clips the upper arm into an orange blob.
	first_person.near = 0.01
	_view = ZzViewModel.new()
	_view.auto_process = false
	first_person.add_child(_view)
	_view.set_process(false)
	_tune_arms()
	_person = Node3D.new()
	_person.name = "Person"
	stage.add_child(_person)
	_figure = GSHumanoidFigure.new()
	_figure.name = "Figure"
	_figure.auto_animate = false
	_person.add_child(_figure)
	_figure.build(GSHumanoidLook.stock(0), 1.8)
	_figure.hold = GSHumanoidFigure.Hold.GUN


func _subject(_item: String) -> Node3D:
	return _person


func _seconds(_item: String, clip: String) -> float:
	match clip:
		"fire":
			return 2.2
		"reload":
			return 3.0
		"aim":
			return 2.4
		"inspect":
			return 3.0
		"holster":
			return 3.0
	return 2.4


func _warmup_frames(_item: String, _clip: String) -> int:
	return 6


func _stage(item: String, _clip: String) -> GSResult:
	_id = StringName(item)
	if ZzWeaponArt.instantiate(_id) == null:
		return GSResult.fail(GSError.CODE_UNSUPPORTED, "no art for %s" % item)
	if _world != null:
		_world.free()
	var hand := _figure.attachment(&"hand")
	_world = ZzWorldModel.new()
	hand.add_child(_world)
	_world.scale = Vector3.ONE * ZzWeaponArt.third_person_scale(_id)
	_world.set_process(false)
	_net = ZzFakeNet.new()
	_world.bind_carry(_figure.carry)
	_world.apply_net(_net, _id)
	_view.show_weapon(_id, false)
	# Let the arms and the body settle into the hold before frame 0, as they have in the game by the time anyone looks. The figure
	# is reused across clips, so its carry must also run out the last clip's fire hold and come back to the low ready, or the
	# clip ends in a different pose than it started in.
	for _i in 120:
		_view.step(1.0 / 60.0)
		_world.step(1.0 / 60.0)
		_figure.aim(0.0)
		_figure.set_support_grip(_world.support_grip())
		_figure.animate(0.0, 1.0 / 60.0)
	_done.clear()
	_primed = false
	return GSResult.success(0)


## Runs [param key] once when t passes [param at].
func _once(key: String, at: float, t: float) -> bool:
	if t >= at and not _done.has(key):
		_done[key] = true
		return true
	return false


func _fire() -> void:
	_view.play_shot(1.0)
	_net.net_fire_seq += 1
	_world.apply_net(_net, _id)


func _drive(_item: String, clip: String, t: float, frame: int) -> void:
	# The capture drives frame 0 twice (once to prime the outside views); step once.
	if frame == 0 and _primed:
		return
	_primed = true
	var dt := 1.0 / float(fps)
	if frame == 0:
		dt = 0.0
	match clip:
		"fire", "use":
			for k in 4:
				if _once("shot%d" % k, 0.2 + 0.45 * k, t):
					_fire()
		"reload":
			if _once("reload", 0.2, t):
				_view.pose.start_reload(1.6)
				_net.net_reloading = true
				_world.apply_net(_net, _id)
			if _once("done", 1.9, t):
				_net.net_reloading = false
				_world.apply_net(_net, _id)
		"aim":
			if _once("aim", 0.2, t):
				_view.aim(true)
				_net.net_pose = ZzWeaponNet.POSE_AIM
				_world.apply_net(_net, _id)
			if _once("shot", 1.2, t):
				_fire()
			if _once("unaim", 1.9, t):
				_view.aim(false)
				_net.net_pose = ZzWeaponNet.POSE_NONE
				_world.apply_net(_net, _id)
		"inspect":
			if _once("inspect", 0.2, t):
				_view.inspect()
				_net.net_pose = ZzWeaponNet.POSE_INSPECT
				_world.apply_net(_net, _id)
		"holster":
			if _once("holster", 0.2, t):
				_view.holster()
				_net.net_switching = true
				_world.apply_net(_net, _id)
			if _once("draw", 1.5, t):
				_view.pose.draw(0.4)
				_net.net_switching = false
				_world.apply_net(_net, _id)
	_view.step(dt)
	_world.step(dt)
	_figure.aim(0.0)
	_figure.set_support_grip(_world.support_grip())
	_figure.animate(0.0, dt)


func _before_draw(_item: String, _clip: String, _frame: int) -> void:
	var _a := GSGameVisualQaViews.tag_layers(_view, VIEW_LAYER)
	var _b := GSGameVisualQaViews.tag_layers(_person, BODY_LAYER)


## Eyes at 1.6 m, looking straight out: the view model hangs off this camera.
func _place_first_person(_item: String) -> void:
	first_person.global_position = _person.global_position + Vector3(0.0, 1.6, 0.0)
	first_person.global_rotation = Vector3.ZERO


## Tuning aid: `--pole x,y,z`, `--girth g`, `--depth d` set the arms' support elbow direction, support forearm girth and wrist depth floor for this run.
func _tune_arms() -> void:
	var args := OS.get_cmdline_user_args()
	var rig: GSPlayerViewArms = _view._arms.rig
	for i in range(args.size() - 1):
		match args[i]:
			"--pole":
				var p := args[i + 1].split_floats(",")
				rig.support_elbow_pole = Vector3(p[0], p[1], p[2])
			"--girth":
				rig.support_forearm_girth = float(args[i + 1])
			"--held":
				rig.held_scale = float(args[i + 1])
			"--forearm":
				rig.forearm_scale = float(args[i + 1])
			"--spread":
				rig.held_spread = float(args[i + 1])
			"--depth":
				rig.hand_min_depth = float(args[i + 1])
