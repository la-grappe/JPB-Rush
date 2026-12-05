extends Node

# Autoload singleton — état global de la partie, accessible partout via `GameState`.
# IMPORTANT : ce script ne porte PAS de `class_name` (il entrerait en collision avec
# le nom de l'autoload déclaré dans project.godot).

signal order_spawned(order)
signal order_completed(order, gained)
signal order_failed(order)
signal score_changed(score)
signal game_over(final_score)

const MAX_MISSED := 3

var score: int = 0
var trucks_missed: int = 0
var active_orders: Array = []          # Array[Order]
var is_game_over: bool = false

func reset() -> void:
	score = 0
	trucks_missed = 0
	active_orders.clear()
	is_game_over = false

func add_order(order) -> void:
	active_orders.append(order)
	order_spawned.emit(order)

func complete_order(order, gained: int) -> void:
	if not active_orders.has(order):
		return
	active_orders.erase(order)
	score += gained
	score_changed.emit(score)
	order_completed.emit(order, gained)

func fail_order(order) -> void:
	if not active_orders.has(order):
		return
	active_orders.erase(order)
	trucks_missed += 1
	order_failed.emit(order)
	if trucks_missed >= MAX_MISSED and not is_game_over:
		is_game_over = true
		game_over.emit(score)
