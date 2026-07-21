class_name Player
extends CharacterBody2D

# Avatar top-down à déplacement libre, borné à l'écran. Transporte une « charge » de
# caisses (nombre + couleur BU) entre le stock et le quai. Visuel = placeholder ColorRect.

const SPEED := 260.0
const SPRINT_MULT := 1.7
const BODY_SIZE := Vector2(36, 36)

var carried: int = 0
var carried_color: Color = Color("f4d35e")
var carried_broken: bool = false        # charge en panne → réparation SAV requise
var bounds: Rect2 = Rect2(Vector2.ZERO, Vector2(1280, 720))

var _body: ColorRect
var _count_label: Label
var _broken_label: Label

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0          # mouvement purement cinématique, pas de collision solide

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = BODY_SIZE
	shape.shape = rect
	add_child(shape)

	_body = ColorRect.new()
	_body.size = BODY_SIZE
	_body.position = -BODY_SIZE * 0.5
	_body.color = Color("f4d35e")
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)

	_count_label = Label.new()
	_count_label.position = Vector2(-BODY_SIZE.x * 0.5, -BODY_SIZE.y)
	_count_label.add_theme_font_size_override("font_size", 16)
	add_child(_count_label)

	_broken_label = Label.new()
	_broken_label.text = "SAV !"
	_broken_label.position = Vector2(-BODY_SIZE.x * 0.5, -BODY_SIZE.y * 2.0)
	_broken_label.add_theme_font_size_override("font_size", 16)
	_broken_label.add_theme_color_override("font_color", Color("ff5a5a"))
	add_child(_broken_label)
	_update_visual()

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := SPEED * (SPRINT_MULT if Input.is_action_pressed("sprint") else 1.0)
	velocity = dir * speed
	move_and_slide()
	global_position.x = clampf(global_position.x, bounds.position.x, bounds.end.x)
	global_position.y = clampf(global_position.y, bounds.position.y, bounds.end.y)

func is_carrying() -> bool:
	return carried > 0

func pick_crates(count: int, color: Color) -> void:
	carried = count
	carried_color = color
	_update_visual()

func clear_crates() -> void:
	carried = 0
	carried_broken = false
	_update_visual()

func set_broken(broken: bool) -> void:
	carried_broken = broken
	_update_visual()

func _update_visual() -> void:
	_count_label.text = "x%d" % carried if carried > 0 else ""
	_body.color = carried_color if carried > 0 else Color("f4d35e")
	_broken_label.visible = carried_broken and carried > 0
