extends Node2D

# Racine du jeu : machine à états, spawner de commandes, décompte des timers, et
# construction de tout l'arbre (joueur, stations, HUD) en code — la scène .tscn ne
# contient que ce nœud. Ajouter une station (SAV, audit…) = l'instancier ici.

enum State { OVERWORLD, LOADING, GAMEOVER }

const SCREEN := Vector2(1280, 720)
const PLAYER_BOUNDS := Rect2(Vector2(30, 30), Vector2(1220, 660))
const MAX_ACTIVE := 3
const SPAWN_INTERVAL := 6.0
const FIRST_SPAWN_DELAY := 1.0

var state: int = State.OVERWORLD

var player: Player
var _stock: Station
var _quai: Station
var _hud: HUD
var _overlay: CanvasLayer          # calque où vit le mini-jeu de chargement

var _minigame: LoadingMinigame = null
var _carried_order = null          # Order en cours de transport / chargement
var _order_counter: int = 0
var _spawn_timer: float = FIRST_SPAWN_DELAY

func _ready() -> void:
	GameState.reset()
	GameState.game_over.connect(_on_game_over)
	_build_world()

func _build_world() -> void:
	# Stations (layout du README : haut = commandes, gauche = stock, droite = quai).
	var orders_station := Station.new()
	orders_station.setup(Station.Kind.ORDERS, Vector2(620, 120))
	orders_station.position = Vector2(SCREEN.x * 0.5, 90)
	add_child(orders_station)

	_stock = Station.new()
	_stock.setup(Station.Kind.STOCK, Vector2(200, 300))
	_stock.position = Vector2(150, 410)
	add_child(_stock)

	_quai = Station.new()
	_quai.setup(Station.Kind.QUAI, Vector2(200, 300))
	_quai.position = Vector2(1130, 410)
	add_child(_quai)

	player = Player.new()
	player.bounds = PLAYER_BOUNDS
	player.position = SCREEN * 0.5
	add_child(player)

	_overlay = CanvasLayer.new()
	_overlay.layer = 10
	add_child(_overlay)

	_hud = HUD.new()
	add_child(_hud)

func _process(delta: float) -> void:
	match state:
		State.OVERWORLD:
			_tick_spawner(delta)
			_tick_order_timers(delta)
			_handle_overworld_input()
		State.GAMEOVER:
			_handle_gameover_input()

# --- Spawner ---------------------------------------------------------------

func _tick_spawner(delta: float) -> void:
	if GameState.active_orders.size() >= MAX_ACTIVE:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = SPAWN_INTERVAL
		_spawn_order()

func _spawn_order() -> void:
	_order_counter += 1
	var crates := randi_range(2, 4)
	var vehicle := Order.Vehicle.PL if randf() < 0.25 else Order.Vehicle.VL
	var deadline := 30.0
	var order := Order.new(_order_counter, BUData.EVENT_SERVICES, vehicle, crates, deadline)
	GameState.add_order(order)

# --- Timers des commandes (overworld uniquement) ---------------------------

func _tick_order_timers(delta: float) -> void:
	for order in GameState.active_orders.duplicate():
		if order == _carried_order:
			continue                     # la commande portée décompte quand même
		order.time_left -= delta
		if order.time_left <= 0.0:
			GameState.fail_order(order)
	# La commande portée décompte aussi tant qu'on est en overworld.
	if _carried_order != null:
		_carried_order.time_left -= delta
		if _carried_order.time_left <= 0.0:
			var lost = _carried_order
			player.clear_crates()
			_carried_order = null
			GameState.fail_order(lost)

# --- Entrées overworld -----------------------------------------------------

func _handle_overworld_input() -> void:
	if Input.is_action_just_pressed("pick") and _stock.player_in_range and not player.is_carrying():
		var order = _next_pickable_order()
		if order != null:
			player.pick_crates(order.crates_required, order.color())
			_carried_order = order
	elif (Input.is_action_just_pressed("drop") or Input.is_action_just_pressed("action")) \
			and _quai.player_in_range and player.is_carrying() and _carried_order != null:
		_start_loading(_carried_order)

func _next_pickable_order():
	for order in GameState.active_orders:
		if order != _carried_order:
			return order
	return null

# --- Mini-jeu de chargement ------------------------------------------------

func _start_loading(order) -> void:
	state = State.LOADING
	player.set_physics_process(false)      # overworld figé pendant le chargement
	_minigame = LoadingMinigame.new()
	_minigame.setup(order)
	_minigame.finished.connect(_on_loading_finished)
	_overlay.add_child(_minigame)

func _on_loading_finished(success: bool, fill_ratio: float) -> void:
	if _minigame != null:
		_minigame.queue_free()
		_minigame = null
	var order = _carried_order
	player.clear_crates()
	player.set_physics_process(true)
	_carried_order = null
	state = State.OVERWORLD
	if order == null:
		return
	if success:
		var gained := 100 + int(fill_ratio * 150.0) + int(maxf(order.time_left, 0.0) * 5.0)
		GameState.complete_order(order, gained)
	else:
		GameState.fail_order(order)

# --- Game over / relance ---------------------------------------------------

func _on_game_over(_final: int) -> void:
	state = State.GAMEOVER
	if _minigame != null:
		_minigame.queue_free()
		_minigame = null
		_carried_order = null

func _handle_gameover_input() -> void:
	if Input.is_action_just_pressed("action") or Input.is_action_just_pressed("pick") \
			or Input.is_action_just_pressed("ui_accept"):
		GameState.reset()
		get_tree().reload_current_scene()
