extends Node3D

## A render target for tools/screenshot.sh --view / --world: a contact sheet of the view model or of a watcher's
## view of a person holding the weapon, at fixed 60 fps steps. Not headless. Usage: -- --weapon zz_m4 --shot out.png [--world]
## [--fit zz_red_dot,zz_suppressor]: those attachments fitted; a scope adds an aimed-in frame through gs-weapon's overlay.
## [--no-arms]: the view model without its placeholder arms.

const _ScopeOverlay := preload("res://addons/gs_weapon/view/gs_weapon_scope_overlay.gd")

const STEP := 1.0 / 60.0
const CELL := Vector2i(400, 225)

var _cam := Camera3D.new()
var _frames: Array[Image] = []
var _labels: Array[String] = []
var _fit: PackedStringArray = []
var _overlay: Control = null


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var id := &"zz_m4"
	var shot := ""
	var world := args.has("--world")
	for i in args.size():
		if args[i] == "--weapon" and i + 1 < args.size():
			id = StringName(args[i + 1] if args[i + 1].begins_with("zz_") else "zz_" + args[i + 1])
		elif args[i] == "--shot" and i + 1 < args.size():
			shot = args[i + 1]
		elif args[i] == "--fit" and i + 1 < args.size():
			_fit = args[i + 1].split(",", false)
	# Not a suite: headless never emits frame_post_draw (the first _snap would wait forever), and without --shot
	# nothing would quit, so either idles until the queue's cap.
	if DisplayServer.get_name() == "headless" or shot == "":
		push_error("zz_view: a render target for tools/screenshot.sh, not a suite: needs a GPU display and --shot <png>")
		get_tree().quit(2)
		return
	_scenery()
	if world:
		await _world_sheet(id)
	else:
		await _view_sheet(id)
	_save_sheet(shot)
	get_tree().quit()


func _scenery() -> void:
	# --probe: a flat-colour world with no sky, lit only by the view model's own reflection probe.
	var env := ZzReflectionSource.sky_environment()
	if OS.get_cmdline_user_args().has("--probe"):
		env = Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.55, 0.65, 0.75)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.6, 0.6, 0.65)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	for spec in [[Vector3(0, -0.05, 0), Vector3(40, 0.1, 40), Color(0.35, 0.45, 0.3)], [Vector3(0, 2, -8), Vector3(12, 4, 0.3), Color(0.6, 0.55, 0.5)]]:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = spec[1]
		cs.shape = shape
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = spec[1]
		mi.mesh = box
		var mat := StandardMaterial3D.new()
		mat.albedo_color = spec[2]
		mi.material_override = mat
		body.add_child(mi)
		body.position = spec[0]
		add_child(body)
	add_child(_cam)
	_cam.current = true
	_cam.fov = 75.0


func _snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	# A real GPU hands back RGB8, llvmpipe RGBA8; blit_rect refuses a mix and the sheet stays black.
	img.convert(Image.FORMAT_RGBA8)
	img.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
	_frames.append(img)
	_labels.append(label)


func _run(vm: Object, seconds: float) -> void:
	var n := int(round(seconds / STEP))
	for i in n:
		vm.step(STEP)
	if vm is ZzViewModel:
		_cam.fov = 75.0 * (vm as ZzViewModel).aim_fov_scale()
		if _overlay != null:
			_overlay.call(&"follow", vm)


## The --fit attachments as a fitting for [param id] (an id that is not in the catalogue is skipped).
func _fitting(id: StringName, catalogue: GSWeaponAttachments) -> GSWeaponFitting:
	var out := GSWeaponFitting.make(id)
	for att_id in _fit:
		var att := catalogue.get_attachment(StringName(att_id.strip_edges()))
		if att != null:
			out.fit(att.mount, att.id)
	return out


func _view_sheet(id: StringName) -> void:
	_cam.position = Vector3(0, 1.6, 0)
	var vm := ZzViewModel.new()
	vm.auto_process = false
	vm.provide_reflections = OS.get_cmdline_user_args().has("--probe")
	# --no-arms: the weapon alone, as a host that brings its own rigged arms shows it.
	vm.show_arms = not OS.get_cmdline_user_args().has("--no-arms")
	_cam.add_child(vm)
	vm.show_weapon(id, false)
	if not _fit.is_empty():
		var catalogue := ZzAttachmentPack.catalogue()
		vm.show_fitting(catalogue, _fitting(id, catalogue))
		if vm.has_scope():
			var layer := CanvasLayer.new()
			add_child(layer)
			_overlay = _ScopeOverlay.new()
			layer.add_child(_overlay)
	_run(vm, 1.0)
	await _snap("hip")
	for t in [0.6, 1.2]:
		_run(vm, 0.6)
		await _snap("idle +%.1fs" % t)
	vm.pose.draw(0.4)
	for t in [0.06, 0.18, 0.3]:
		_run(vm, 0.06 if t == 0.06 else 0.12)
		await _snap("draw %.2fs" % t)
	_run(vm, 0.5)
	vm.aim(true)
	_run(vm, 0.3)
	await _snap("aim")
	if vm.has_scope():
		_run(vm, 0.5)
		await _snap("scoped")
	vm.aim(false)
	_run(vm, 0.3)
	vm.play_shot(1.0)
	_run(vm, 0.02)
	await _snap("fire +0.02s")
	_run(vm, 0.06)
	await _snap("recoil +0.08s")
	_run(vm, 1.0)
	vm.pose.start_reload(1.6)
	for t in [0.4, 0.8, 1.2]:
		_run(vm, 0.4)
		await _snap("reload %.1fs" % t)
	_run(vm, 1.0)
	vm.inspect()
	var at := 0.0
	for t in [0.4, 0.9, 1.5, 1.9]:
		_run(vm, t - at)
		at = t
		await _snap("inspect %.1fs" % t)
	_run(vm, 1.0)
	vm.pose.holster(0.4)
	for t in [0.1, 0.2, 0.3]:
		_run(vm, 0.1)
		await _snap("holster %.1fs" % t)


func _world_sheet(id: StringName) -> void:
	# Close in from the person's right, a little ahead, so the weapon fills the frame in profile.
	var focus := Vector3(0.28, 1.27, -5.15)
	_cam.fov = 40.0
	_cam.position = focus + Vector3(1.3, 0.12, 0.25)
	_cam.look_at(focus)
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.25
	cap.height = 1.7
	body.mesh = cap
	body.position = Vector3(0, 0.85, -4.5)
	add_child(body)
	var arm := MeshInstance3D.new()
	var abox := BoxMesh.new()
	abox.size = Vector3(0.1, 0.1, 0.55)
	arm.mesh = abox
	arm.position = Vector3(0.28, 1.25, -4.75)
	add_child(arm)
	var hand := Marker3D.new()
	hand.position = Vector3(0.28, 1.25, -5.0)
	add_child(hand)
	var wm := ZzWorldModel.new()
	hand.add_child(wm)
	var holder := ZzFakeNet.new()
	wm.apply_net(holder, id)
	if not _fit.is_empty():
		var catalogue := ZzAttachmentPack.catalogue()
		wm.set_fitting(catalogue, _fitting(id, catalogue))
	wm.step(1.0)
	await _snap("idle")
	holder.net_fire_seq = 1
	wm.apply_net(holder, id)
	wm.step(0.03)
	await _snap("fire +0.03s")
	wm.step(0.08)
	await _snap("recoil +0.1s")
	holder.net_reloading = true
	wm.apply_net(holder, id)
	for t in [0.4, 0.8, 1.2]:
		wm.step(0.4)
		await _snap("reload %.1fs" % t)
	holder.net_reloading = false
	holder.net_switching = true
	wm.apply_net(holder, id)
	holder.net_switching = false
	wm.apply_net(holder, id)
	wm.step(0.1)
	await _snap("draw 0.1s")
	wm.step(1.0)
	# Orbit the idle hold: front-left, left, over the right shoulder, from above.
	for spec in [[Vector3(-0.9, 0.2, -0.9), "orbit front-left"], [Vector3(-1.3, 0.1, 0.0), "orbit left"], [Vector3(0.45, 0.3, 0.75), "orbit rear-right"], [Vector3(0.3, 1.2, 0.1), "orbit above"]]:
		_cam.position = focus + spec[0]
		_cam.look_at(focus)
		await _snap(spec[1])


func _save_sheet(path: String) -> void:
	var cols := 4
	var rows := int(ceil(float(_frames.size()) / cols))
	var sheet := Image.create(CELL.x * cols, CELL.y * rows, false, Image.FORMAT_RGBA8)
	for i in _frames.size():
		sheet.blit_rect(_frames[i], Rect2i(Vector2i.ZERO, CELL), Vector2i((i % cols) * CELL.x, (i / cols) * CELL.y))
	sheet.save_png(path)
	print("frames: ", ", ".join(_labels))
