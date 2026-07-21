class_name HUD
extends CanvasLayer

# Interface : score, compteur de camions ratés, file des commandes actives (avec temps
# restant), et écran Game Over. Les valeurs sont relues chaque frame depuis GameState
# (source de vérité unique) ; l'écran Game Over s'appuie sur `GameState.is_game_over`.

var _score_label: Label
var _missed_label: Label
var _orders_label: Label
var _hint_label: Label
var _notice_label: Label
var _notice_t: float = 0.0
var _gameover_panel: Control
var _gameover_label: Label

func _ready() -> void:
	_score_label = _make_label(Vector2(24, 20), 26)
	_missed_label = _make_label(Vector2(24, 56), 22)

	var orders_title := _make_label(Vector2(430, 16), 18)
	orders_title.text = "COMMANDES EN COURS"
	_orders_label = _make_label(Vector2(430, 44), 18)

	_hint_label = _make_label(Vector2(24, 680), 16)
	_hint_label.text = "J = action : STOCK prendre   •   SAV réparer   •   QUAI charger / déposer   —   L = option (tourner)"

	_notice_label = _make_label(Vector2(430, 96), 22)
	_notice_label.add_theme_color_override("font_color", Color("ff5a5a"))

	_build_gameover_panel()

# Message d'alerte transitoire (ex. tentative de charger une caisse en panne).
func notify(text: String) -> void:
	_notice_label.text = text
	_notice_t = 1.4

func _make_label(pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	add_child(l)
	return l

func _build_gameover_panel() -> void:
	_gameover_panel = Control.new()
	_gameover_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gameover_panel.visible = false
	add_child(_gameover_panel)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameover_panel.add_child(dim)

	_gameover_label = Label.new()
	_gameover_label.position = Vector2(400, 300)
	_gameover_label.add_theme_font_size_override("font_size", 40)
	_gameover_panel.add_child(_gameover_label)

func _process(delta: float) -> void:
	_score_label.text = "Score : %d" % GameState.score
	_missed_label.text = "Camions ratés : %d / %d" % [GameState.trucks_missed, GameState.MAX_MISSED]
	_orders_label.text = _orders_text()
	if _notice_t > 0.0:
		_notice_t -= delta
		if _notice_t <= 0.0:
			_notice_label.text = ""
	_gameover_panel.visible = GameState.is_game_over
	if GameState.is_game_over:
		_gameover_label.text = "GAME OVER\nScore : %d\n\nB1 / B3 / Entrée : rejouer" % GameState.score

func _orders_text() -> String:
	if GameState.active_orders.is_empty():
		return "(en attente…)"
	var lines := []
	for order in GameState.active_orders:
		var tag := "  [SAV]" if order.needs_repair else ""
		lines.append("#%d  %s  %s x%d   %4.1f s%s" % [
			order.id, order.vehicle_name(), order.material(),
			order.crates_required, maxf(order.time_left, 0.0), tag])
	return "\n".join(lines)
