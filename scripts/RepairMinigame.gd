class_name RepairMinigame
extends Control

# Mini-jeu de réparation SAV — barre de timing. Un curseur balaie une barre en va-et-vient ;
# le joueur appuie B3 quand il passe sur la zone verte. Réussite = caisse réparée. Raté = la
# zone verte se déplace et on retente. Le timer de la commande (order.time_left) continue de
# décompter ici, comme au chargement ; l'overworld reste figé (géré par Main).

signal finished(success)

const SPEED := 0.95                 # aller-retours par seconde (fraction 0→1 par seconde)
const ZONE_WIDTH := 0.22           # largeur de la zone verte (fraction de la barre)

var _order = null
var _cursor_t: float = 0.0         # position du curseur sur la barre, 0..1
var _dir: float = 1.0
var _zone_start: float = 0.4       # début de la zone verte, 0..1
var _done: bool = false
var _miss_flash: float = 0.0

var _bar_pos := Vector2.ZERO
var _bar_size := Vector2(560, 46)

var _title_label: Label
var _timer_label: Label
var _hint_label: Label

func setup(order) -> void:
	_order = order

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bar_pos = Vector2(1280, 720) * 0.5 - _bar_size * 0.5
	_randomize_zone()

	_title_label = _make_label(_bar_pos + Vector2(0, -96), 28)
	_title_label.text = "RÉPARATION SAV — %s" % _order.material()
	_timer_label = _make_label(_bar_pos + Vector2(0, -56), 18)
	_hint_label = _make_label(_bar_pos + Vector2(0, _bar_size.y + 16), 18)
	_hint_label.text = "B3 quand le curseur est dans la zone verte"

func _make_label(pos: Vector2, fs: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", fs)
	add_child(l)
	return l

func _randomize_zone() -> void:
	_zone_start = randf_range(0.08, 0.92 - ZONE_WIDTH)

func _process(delta: float) -> void:
	if _done:
		return
	_order.time_left -= delta
	if _order.time_left <= 0.0:
		_finish(false)
		return

	_cursor_t += _dir * SPEED * delta
	if _cursor_t >= 1.0:
		_cursor_t = 1.0
		_dir = -1.0
	elif _cursor_t <= 0.0:
		_cursor_t = 0.0
		_dir = 1.0

	if _miss_flash > 0.0:
		_miss_flash -= delta

	if Input.is_action_just_pressed("action"):
		if _cursor_t >= _zone_start and _cursor_t <= _zone_start + ZONE_WIDTH:
			_finish(true)
			return
		else:
			_miss_flash = 0.3
			_randomize_zone()          # on déplace la cible : le martelage ne suffit pas

	_timer_label.text = "Temps : %4.1f s" % maxf(_order.time_left, 0.0)
	queue_redraw()

func _finish(success: bool) -> void:
	if _done:
		return
	_done = true
	finished.emit(success)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	# Fond de barre
	draw_rect(Rect2(_bar_pos, _bar_size), Color(0.15, 0.15, 0.18, 1.0))
	# Zone verte
	var zone_x := _bar_pos.x + _zone_start * _bar_size.x
	var zone_w := ZONE_WIDTH * _bar_size.x
	draw_rect(Rect2(Vector2(zone_x, _bar_pos.y), Vector2(zone_w, _bar_size.y)), Color(0.30, 0.80, 0.35, 0.9))
	# Curseur
	var cx := _bar_pos.x + _cursor_t * _bar_size.x
	var cursor_col := Color(1, 0.4, 0.4) if _miss_flash > 0.0 else Color(1, 1, 1)
	draw_rect(Rect2(Vector2(cx - 3.0, _bar_pos.y - 8.0), Vector2(6.0, _bar_size.y + 16.0)), cursor_col)
	# Contour
	draw_rect(Rect2(_bar_pos, _bar_size), Color(1, 1, 1, 0.35), false, 2.0)
	if _miss_flash > 0.0:
		draw_string(ThemeDB.fallback_font, _bar_pos + Vector2(0, _bar_size.y + 48.0),
			"Raté !", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 0.4, 0.4))
