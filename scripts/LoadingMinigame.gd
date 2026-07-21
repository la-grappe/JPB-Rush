class_name LoadingMinigame
extends Control

# Mini-jeu de chargement — puzzle de rangement. Le joueur place une file de caisses aux
# formes variées (voir CrateShapes) dans la grille du volume camion. Les premières caisses
# (order.crates_required) sont OBLIGATOIRES ; les suivantes sont des BONUS qui augmentent le
# remplissage — donc le score. Aucune physique : maths entières sur grille.
#
# Contrôles : joystick = déplacer le curseur (ancre) ; B3 = tourner ; B2 = poser ;
# B6 = annuler la dernière ; B1 = FAIRE PARTIR le camion (dès que les obligatoires sont posées).

signal finished(success, fill_ratio)

var _order = null
var cols: int = 6
var rows: int = 4
var mandatory: int = 3             # nb de caisses obligatoires (= order.crates_required)
var _queue: Array = []             # ids de formes à poser, dans l'ordre

var _occupied := []                # bool par cellule, index = y*cols + x
var _cell_color := []              # Color par cellule (rendu des pièces posées)
var _placed := []                  # pile : Array[Array[Vector2i]] cellules absolues posées
var _cursor := Vector2i(0, 0)
var _rot: int = 0                  # rotations 90° horaire de la pièce courante
var _i: int = 0                    # index de la pièce courante dans _queue
var _done: bool = false

var _cell_px: float = 64.0
var _grid_origin := Vector2.ZERO

var _title_label: Label
var _info_label: Label
var _bonus_label: Label
var _fill_label: Label
var _timer_label: Label

func setup(order) -> void:
	_order = order
	var grid: Vector2i = order.truck_grid()
	cols = grid.x
	rows = grid.y
	mandatory = order.crates_required
	_queue = order.crate_shapes.duplicate()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_occupied.resize(cols * rows)
	_occupied.fill(false)
	_cell_color.resize(cols * rows)
	_cell_color.fill(Color(0, 0, 0, 0))
	_compute_layout()
	_spawn_cursor()

	_title_label = _make_label(-120, 28)
	_title_label.text = "CHARGEMENT — %s" % _order.vehicle_name()
	_info_label = _make_label(-88, 18)
	_bonus_label = _make_label(-64, 18)
	_fill_label = _make_label(-40, 18)
	_timer_label = _make_label(-16, 18)

	var hint := _make_label(rows * _cell_px + 16, 16)
	hint.text = "Joystick: déplacer   L: tourner   J: déposer   H: annuler   K: faire partir (obligatoires OK)"

func _make_label(dy: float, fs: int) -> Label:
	var l := Label.new()
	l.position = Vector2(_grid_origin.x, _grid_origin.y + dy)
	l.add_theme_font_size_override("font_size", fs)
	add_child(l)
	return l

func _compute_layout() -> void:
	var max_w := 720.0
	var max_h := 440.0
	_cell_px = minf(max_w / float(cols), max_h / float(rows))
	var grid_size := Vector2(cols, rows) * _cell_px
	_grid_origin = Vector2(1280, 720) * 0.5 - grid_size * 0.5

func _process(delta: float) -> void:
	if _done:
		return
	_order.time_left -= delta
	if _order.time_left <= 0.0:
		# Timer écoulé : succès seulement si les obligatoires sont posées.
		_finish(_mandatory_done())
		return
	_handle_input()
	_update_labels()
	queue_redraw()

func _mandatory_done() -> bool:
	return _i >= mandatory

# --- Entrées ---------------------------------------------------------------

func _handle_input() -> void:
	if _i >= _queue.size():
		_finish(true)            # file épuisée : toutes les caisses sont posées
		return
	if Input.is_action_just_pressed("move_left"):
		_cursor.x -= 1
	elif Input.is_action_just_pressed("move_right"):
		_cursor.x += 1
	elif Input.is_action_just_pressed("move_up"):
		_cursor.y -= 1
	elif Input.is_action_just_pressed("move_down"):
		_cursor.y += 1
	if Input.is_action_just_pressed("action"):
		_rot = (_rot + 1) % 4    # L (option) = tourner la pièce
	_clamp_cursor()
	if Input.is_action_just_pressed("pick"):
		_try_place()             # J (action) = déposer la caisse
	if Input.is_action_just_pressed("cancel"):
		_undo_last()
	if Input.is_action_just_pressed("drop") and _mandatory_done():
		_finish(true)            # K = « faire partir le camion » avec le chargement actuel

# --- Pièce courante --------------------------------------------------------

func _current_offsets() -> Array:
	if _i < 0 or _i >= _queue.size():
		return []
	return CrateShapes.rotated(CrateShapes.SHAPES[_queue[_i]], _rot)

func _clamp_cursor() -> void:
	var offs := _current_offsets()
	if offs.is_empty():
		return
	var bb := CrateShapes.size_of(offs)
	_cursor.x = clampi(_cursor.x, 0, maxi(0, cols - bb.x))
	_cursor.y = clampi(_cursor.y, 0, maxi(0, rows - bb.y))

# Fait réapparaître la pièce courante en haut de la grille, centrée horizontalement —
# le joueur la descend ensuite façon Tetris.
func _spawn_cursor() -> void:
	var offs := _current_offsets()
	_cursor = Vector2i(0, 0)
	if not offs.is_empty():
		var bb := CrateShapes.size_of(offs)
		_cursor.x = maxi(0, (cols - bb.x) / 2)
	_clamp_cursor()

func _abs_cells(anchor: Vector2i) -> Array:
	var cells := []
	for o in _current_offsets():
		cells.append(anchor + o)
	return cells

func _is_valid(cells: Array) -> bool:
	if cells.is_empty():
		return false
	for c in cells:
		if c.x < 0 or c.y < 0 or c.x >= cols or c.y >= rows:
			return false
		if _occupied[c.y * cols + c.x]:
			return false
	return true

func _try_place() -> void:
	var cells := _abs_cells(_cursor)
	if not _is_valid(cells):
		return
	var col := _piece_color(_i)
	for c in cells:
		var idx: int = c.y * cols + c.x
		_occupied[idx] = true
		_cell_color[idx] = col
	_placed.append(cells)
	_i += 1
	_rot = 0
	_spawn_cursor()
	if _i >= _queue.size():
		_finish(true)

func _undo_last() -> void:
	if _placed.is_empty():
		return
	var cells: Array = _placed.pop_back()
	for c in cells:
		var idx: int = c.y * cols + c.x
		_occupied[idx] = false
		_cell_color[idx] = Color(0, 0, 0, 0)
	_i -= 1
	_rot = 0
	_spawn_cursor()

# Couleur BU, légèrement teintée par forme ; les caisses BONUS tirent vers le blanc pour
# se distinguer visuellement des obligatoires.
func _piece_color(queue_index: int) -> Color:
	var base: Color = _order.color()
	var shape_id: String = _queue[queue_index]
	var tint := float(CrateShapes.SHAPE_IDS.find(shape_id)) * 0.04
	var c := base.lightened(tint)
	if queue_index >= mandatory:
		c = c.lerp(Color(1, 1, 1), 0.35)
	return c

func _fill_ratio() -> float:
	var filled := 0
	for v in _occupied:
		if v:
			filled += 1
	return float(filled) / float(cols * rows)

func _finish(success: bool) -> void:
	if _done:
		return
	_done = true
	finished.emit(success, _fill_ratio())

func _update_labels() -> void:
	var mand_placed := mini(_i, mandatory)
	var bonus_placed := maxi(_i - mandatory, 0)
	_info_label.text = "Obligatoires : %d / %d" % [mand_placed, mandatory]
	_bonus_label.text = "Bonus posées : %d" % bonus_placed
	_fill_label.text = "Remplissage : %d %%" % int(round(_fill_ratio() * 100.0))
	_timer_label.text = "Temps : %4.1f s" % maxf(_order.time_left, 0.0)

# --- Rendu -----------------------------------------------------------------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	# Grille + cellules occupées
	for y in range(rows):
		for x in range(cols):
			var idx := y * cols + x
			var cell_pos := _grid_origin + Vector2(x, y) * _cell_px
			var r := Rect2(cell_pos, Vector2(_cell_px, _cell_px))
			if _occupied[idx]:
				draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), _cell_color[idx])
			draw_rect(r, Color(1, 1, 1, 0.25), false, 2.0)
	# Fantôme de la pièce courante (vert = posable, rouge = non)
	var cells := _abs_cells(_cursor)
	if not cells.is_empty():
		var ghost := Color(0.6, 1.0, 0.6, 0.55) if _is_valid(cells) else Color(1.0, 0.4, 0.4, 0.55)
		for c in cells:
			var gp := _grid_origin + Vector2(c.x, c.y) * _cell_px
			draw_rect(Rect2(gp + Vector2(2, 2), Vector2(_cell_px, _cell_px) - Vector2(4, 4)), ghost)
	_draw_preview()

# Aperçu des 2-3 prochaines formes à droite de la grille.
func _draw_preview() -> void:
	var font := ThemeDB.fallback_font
	var px := _grid_origin.x + cols * _cell_px + 28.0
	var py := _grid_origin.y
	var pcell := _cell_px * 0.5
	draw_string(font, Vector2(px, py - 10), "À VENIR", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.85))
	var shown := 0
	var k := _i + 1
	while k < _queue.size() and shown < 3:
		var offs: Array = CrateShapes.SHAPES[_queue[k]]
		var col := _piece_color(k)
		var row_y := py + shown * (pcell * 3.0)
		for o in offs:
			var cp := Vector2(px, row_y) + Vector2(o.x, o.y) * pcell
			draw_rect(Rect2(cp + Vector2(1, 1), Vector2(pcell, pcell) - Vector2(2, 2)), col)
		shown += 1
		k += 1
