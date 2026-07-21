class_name Station
extends Area2D

# Zone d'interaction réutilisable (commandes / stock / quai). Détecte l'avatar par
# recouvrement physique et expose `player_in_range`. Construit son propre visuel en code.

enum Kind { ORDERS, STOCK, QUAI, SAV }

const KIND_COLORS := {
	Kind.ORDERS: Color("2d3b55"),
	Kind.STOCK: Color("3a5a40"),
	Kind.QUAI: Color("5a4632"),
	Kind.SAV: Color("6b3a3a"),
}
const KIND_TITLES := {
	Kind.ORDERS: "COMMANDES",
	Kind.STOCK: "STOCK",
	Kind.QUAI: "QUAI",
	Kind.SAV: "SAV",
}

var kind: int = Kind.STOCK
var box: Vector2 = Vector2(180, 140)
var player_in_range: bool = false

func setup(p_kind: int, p_box: Vector2) -> void:
	kind = p_kind
	box = p_box

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1          # détecte le joueur (layer 1)
	monitoring = true

	var bg := ColorRect.new()
	bg.color = KIND_COLORS.get(kind, Color("333333"))
	bg.size = box
	bg.position = -box * 0.5
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = box
	shape.shape = rect
	add_child(shape)

	var label := Label.new()
	label.text = KIND_TITLES.get(kind, "")
	label.position = -box * 0.5 + Vector2(10, 8)
	label.add_theme_font_size_override("font_size", 20)
	add_child(label)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body is Player:
		player_in_range = true

func _on_body_exited(body: Node) -> void:
	if body is Player:
		player_in_range = false
