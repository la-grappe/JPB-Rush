class_name CrateShapes
extends RefCounted

# Bibliothèque des formes de caisses du mini-jeu de chargement. Chaque forme est un
# Array[Vector2i] d'offsets de cellules, NORMALISÉE (min x = min y = 0). Tout est en maths
# entières sur grille — aucune physique. Ajouter une forme = une entrée dans SHAPES + son id
# dans SHAPE_IDS.

const SHAPES := {
	"dot":    [Vector2i(0, 0)],
	"duo":    [Vector2i(0, 0), Vector2i(1, 0)],
	"line3":  [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	"square": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	"ell":    [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],           # L-tromino
	"tee":    [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],  # T-tétromino
}

# Ordre stable des ids (tirage, aperçu « À VENIR », teinte par forme).
const SHAPE_IDS := ["dot", "duo", "line3", "square", "ell", "tee"]

# Applique `times` rotations 90° horaire : (x, y) -> (y, -x), puis renormalise à chaque pas.
static func rotated(cells: Array, times: int) -> Array:
	var out: Array = cells.duplicate()
	var t := ((times % 4) + 4) % 4
	for _r in range(t):
		var rot: Array = []
		for c in out:
			rot.append(Vector2i(c.y, -c.x))
		out = _normalize(rot)
	return out

static func _normalize(cells: Array) -> Array:
	var min_x := 1 << 30
	var min_y := 1 << 30
	for c in cells:
		min_x = mini(min_x, c.x)
		min_y = mini(min_y, c.y)
	var out: Array = []
	for c in cells:
		out.append(Vector2i(c.x - min_x, c.y - min_y))
	return out

# Bounding box (largeur, hauteur) en cellules.
static func size_of(cells: Array) -> Vector2i:
	var max_x := 0
	var max_y := 0
	for c in cells:
		max_x = maxi(max_x, c.x)
		max_y = maxi(max_y, c.y)
	return Vector2i(max_x + 1, max_y + 1)

static func cell_count(cells: Array) -> int:
	return cells.size()
