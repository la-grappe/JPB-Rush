class_name LoadingMinigame
extends Control

# Mini-jeu de chargement — VERSION SIMPLIFIÉE (itérable vers un vrai Tetris ensuite).
# Le joueur place chaque caisse (footprint 2×1, orientable) dans la grille du volume
# camion. Toutes les caisses requises posées avant l'expiration du timer = succès ;
# le taux de remplissage donne un bonus. Aucune physique : maths entières sur grille.

signal finished(success, fill_ratio)

var _order = null
var cols: int = 6
var rows: int = 4
var crates_required: int = 3

var _occupied := []                # bool par cellule, index = y*cols + x
var _pieces := []                  # Array[Array[Vector2i]] — pour annuler la dernière
var _cursor := Vector2i(0, 0)
var _orient: int = 0               # 0 = 2 large (horizontal), 1 = 2 haut (vertical)
var _done: bool = false

var _cell_px: float = 64.0
var _grid_origin := Vector2.ZERO

var _timer_label: Label
var _info_label: Label

func setup(order) -> void:
	_order = order
	var grid: Vector2i = order.truck_grid()
	cols = grid.x
	rows = grid.y
	crates_required = order.crates_required

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_occupied.resize(cols * rows)
	_occupied.fill(false)
	_compute_layout()

	var title := Label.new()
	title.text = "CHARGEMENT — %s" % _order.vehicle_name()
	title.position = Vector2(_grid_origin.x, _grid_origin.y - 96)
	title.add_theme_font_size_override("font_size", 28)
	add_child(title)

	_info_label = Label.new()
	_info_label.position = Vector2(_grid_origin.x, _grid_origin.y - 60)
	_info_label.add_theme_font_size_override("font_size", 18)
	add_child(_info_label)

	_timer_label = Label.new()
	_timer_label.position = Vector2(_grid_origin.x, _grid_origin.y - 34)
	_timer_label.add_theme_font_size_override("font_size", 18)
	add_child(_timer_label)

	var hint := Label.new()
	hint.text = "Joystick: déplacer   B3: tourner   B2: poser   B6: annuler"
	hint.position = Vector2(_grid_origin.x, _grid_origin.y + rows * _cell_px + 16)
	hint.add_theme_font_size_override("font_size", 16)
	add_child(hint)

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
		_finish(false)
		return
	_handle_input()
	_update_labels()
	queue_redraw()

func _handle_input() -> void:
	var fw := _footprint_size()
	if Input.is_action_just_pressed("move_left"):
		_cursor.x -= 1
	elif Input.is_action_just_pressed("move_right"):
		_cursor.x += 1
	elif Input.is_action_just_pressed("move_up"):
		_cursor.y -= 1
	elif Input.is_action_just_pressed("move_down"):
		_cursor.y += 1
	if Input.is_action_just_pressed("action"):
		_orient = 1 - _orient
		fw = _footprint_size()
	_cursor.x = clampi(_cursor.x, 0, cols - fw.x)
	_cursor.y = clampi(_cursor.y, 0, rows - fw.y)
	if Input.is_action_just_pressed("drop"):
		_try_place()
	if Input.is_action_just_pressed("cancel"):
		_undo_last()

func _footprint_size() -> Vector2i:
	return Vector2i(2, 1) if _orient == 0 else Vector2i(1, 2)

func _footprint_cells(origin: Vector2i) -> Array:
	var cells := []
	var fw := _footprint_size()
	for dx in range(fw.x):
		for dy in range(fw.y):
			cells.append(Vector2i(origin.x + dx, origin.y + dy))
	return cells

func _is_valid(cells: Array) -> bool:
	for c in cells:
		if c.x < 0 or c.y < 0 or c.x >= cols or c.y >= rows:
			return false
		if _occupied[c.y * cols + c.x]:
			return false
	return true

func _try_place() -> void:
	var cells := _footprint_cells(_cursor)
	if not _is_valid(cells):
		return
	for c in cells:
		_occupied[c.y * cols + c.x] = true
	_pieces.append(cells)
	if _pieces.size() >= crates_required:
		_finish(true)

func _undo_last() -> void:
	if _pieces.is_empty():
		return
	var cells: Array = _pieces.pop_back()
	for c in cells:
		_occupied[c.y * cols + c.x] = false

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
	_info_label.text = "Caisses posées : %d / %d" % [_pieces.size(), crates_required]
	_timer_label.text = "Temps : %4.1f s" % maxf(_order.time_left, 0.0)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	var bu_color: Color = _order.color()
	# Cellules de la grille
	for y in range(rows):
		for x in range(cols):
			var cell_pos := _grid_origin + Vector2(x, y) * _cell_px
			var r := Rect2(cell_pos, Vector2(_cell_px, _cell_px))
			if _occupied[y * cols + x]:
				draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), bu_color)
			draw_rect(r, Color(1, 1, 1, 0.25), false, 2.0)
	# Fantôme de la caisse en cours
	var cells := _footprint_cells(_cursor)
	var ghost := Color(0.6, 1.0, 0.6, 0.55) if _is_valid(cells) else Color(1.0, 0.4, 0.4, 0.55)
	for c in cells:
		var gp := _grid_origin + Vector2(c.x, c.y) * _cell_px
		draw_rect(Rect2(gp + Vector2(2, 2), Vector2(_cell_px, _cell_px) - Vector2(4, 4)), ghost)
