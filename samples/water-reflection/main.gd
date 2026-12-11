# Ludo.ai sample: a 2D water reflection (Godot 4). A keeper walks a pier at dusk; the water mirrors the level.
# Play:  Left/Right walk, 1 flip, 2 tint and fade, 3 ripple (each toggles a step of water.gdshader), S switches art style.
# Video: godot --path . -- demo <pixel|flat> <t_on> <t_flip> <t_tint> <t_ripple> <t_stop>   (seconds, for the Reel)
extends Node2D

const S := 4                    # screen pixels per world unit: the pixel art is drawn at a whole 4x, nearest filter
const W := 270.0                # world width (1080 / 4)
const WATERLINE := 236.0        # world y of the water's surface
const WALK_FPS := 8.0           # both walk and idle sheets are 4 x 4 frames
const SPEED := 30.0             # world units a second: one art pixel a frame at 30 fps

# Each style is the same scene with other pictures. k = picture pixels per world unit.
# feet = the feet row in a hero frame, pier = [deck top, bottom of the posts], lamp = [post centre x, base y] (picture px)
const STYLES := {
	"pixel": {"k": 1.0, "feet": 121.0, "pier": [26.0, 56.0], "lamp": [73.0, 126.0], "filter": TEXTURE_FILTER_NEAREST},
	"flat": {"k": 4.0, "feet": 496.0, "pier": [148.0, 268.0], "lamp": [104.0, 534.0], "filter": TEXTURE_FILTER_LINEAR_WITH_MIPMAPS},
}

var style := "pixel"
var steps := [1.0, 1.0, 1.0]    # flip, tint, ripple
var demo := []                  # [t_on, t_flip, t_tint, t_ripple, t_stop] when filming
var t := 0.0
var hero_x := 40.0
var facing := 1.0
var walking := true
var world: Node2D
var hero: Sprite2D
var water: ColorRect
var tex := {}

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() >= 7 and a[0] == "demo":
		style = a[1]
		for i in range(2, 7):
			demo.append(float(a[i]))
	build()

func pic(name: String) -> Texture2D:
	return load("res://art/%s/%s.png" % [style, name])

func sprite(name: String, region := Rect2()) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = pic(name)
	s.centered = false
	s.scale = Vector2.ONE / STYLES[style]["k"]
	if region.size != Vector2.ZERO:
		s.region_enabled = true
		s.region_rect = region
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	world.add_child(s)
	return s

func build() -> void:
	if world:
		world.queue_free()
	var st: Dictionary = STYLES[style]
	var k: float = st["k"]
	world = Node2D.new()
	world.scale = Vector2(S, S)
	world.texture_filter = st["filter"]
	add_child(world)
	# background: its bottom on the waterline; its top row stretched up to fill the sky
	var bg := pic("background")
	var bx := (W - bg.get_width() / k) / 2.0
	var sky := sprite("background", Rect2(0, 0, bg.get_width(), 1))
	sky.position = Vector2(bx, 0)
	sky.scale.y = (WATERLINE - bg.get_height() / k)
	sprite("background").position = Vector2(bx, WATERLINE - bg.get_height() / k)
	# pier: repeats sideways, posts end on the waterline
	var pier := sprite("pier", Rect2(0, 0, ceil(W * k), pic("pier").get_height()))
	pier.position = Vector2(0, WATERLINE - st["pier"][1] / k)
	var floor_y: float = WATERLINE - (st["pier"][1] - st["pier"][0]) / k + 2.0
	var lamp := sprite("lamp")
	lamp.position = Vector2(250, floor_y)
	lamp.offset = -Vector2(st["lamp"][0], st["lamp"][1])
	# hero: feet on the deck
	hero = sprite("walk")
	hero.hframes = 4
	hero.vframes = 4
	hero.position.y = floor_y
	# water: drawn last, reads the screen behind it
	water = ColorRect.new()
	water.position = Vector2(0, WATERLINE)
	water.size = Vector2(W, 480.0 - WATERLINE)
	var m := ShaderMaterial.new()
	m.shader = load("res://water.gdshader")
	m.set_shader_parameter("water_tex", pic("water"))
	m.set_shader_parameter("water_tiles", water.size / 128.0)
	m.set_shader_parameter("waterline", WATERLINE / 480.0)
	m.set_shader_parameter("snap_px", float(S) if style == "pixel" else 1.0)
	water.material = m
	world.add_child(water)

func _unhandled_input(e: InputEvent) -> void:
	if demo.size() or not (e is InputEventKey and e.pressed):
		return
	var i := [KEY_1, KEY_2, KEY_3].find(e.keycode)
	if i >= 0:
		steps[i] = 1.0 - steps[i]
	if e.keycode == KEY_S:
		style = "flat" if style == "pixel" else "pixel"
		build()

# 0 to 1 over d seconds from t0, eased
func ramp(t0: float, d: float) -> float:
	return smoothstep(0.0, 1.0, clamp((t - t0) / d, 0.0, 1.0))

func _process(delta: float) -> void:
	t += delta
	var move := 0.0
	if demo.size():
		var on: float = demo[0]; var fl: float = demo[1]; var ti: float = demo[2]; var ri: float = demo[3]
		if t < fl:
			steps = [ramp(on, 0.35), 1.0 if t >= on else 0.0, 1.0 if t >= on else 0.0]
		else:
			steps = [ramp(fl, 0.6), ramp(ti, 0.4), ramp(ri, 0.4)]
		walking = t < demo[4]
		move = facing if walking else 0.0
		if hero_x > 200.0 and facing > 0 or hero_x < 36.0 and facing < 0:
			facing = -facing
	else:
		move = Input.get_axis("ui_left", "ui_right")
		walking = move != 0.0
		if walking:
			facing = sign(move)
	hero_x = clamp(hero_x + move * SPEED * delta, 20.0, 250.0)
	var tx := pic("walk") if walking else pic("idle")
	if hero.texture != tx:
		hero.texture = tx
	var fw := tx.get_width() / 4.0
	hero.offset = Vector2(-fw / 2.0, -STYLES[style]["feet"])
	hero.flip_h = facing < 0
	hero.frame = int(t * WALK_FPS) % 16
	hero.position.x = round(hero_x) if style == "pixel" else hero_x   # pixel art stays on whole art pixels
	var m: ShaderMaterial = water.material
	m.set_shader_parameter("flip", steps[0])
	m.set_shader_parameter("tint", steps[1])
	m.set_shader_parameter("ripple", steps[2])
