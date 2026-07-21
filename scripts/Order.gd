class_name Order
extends RefCounted

# Modèle de données d'une commande commerciale. C'est LUI qui pilote la logique de jeu :
# enrichir une mécanique (SAV, audit, retour, urgence…) = ajouter des champs ici,
# pas réécrire le moteur (Main.gd) ni le HUD.

enum Vehicle { VL, PL }

var id: int
var bu_id: String = BUData.EVENT_SERVICES
var vehicle: int = Vehicle.VL
var crates_required: int = 3        # nombre de caisses OBLIGATOIRES à ramasser puis charger
var deadline: float = 30.0          # secondes accordées à la commande
var time_left: float = 30.0         # décompté par Main.gd

# Caisse défectueuse : détour SAV obligatoire (réparation) avant de pouvoir charger au quai.
# Passe à false une fois la réparation réussie.
var needs_repair: bool = false

# File des formes de caisses à charger (ids de CrateShapes.SHAPE_IDS), dans l'ordre.
# Les `crates_required` premières sont OBLIGATOIRES ; les suivantes sont des caisses BONUS
# (remplissage facultatif qui gonfle le score). Renseignée par Main via set_shapes().
var crate_shapes: Array = []

func _init(p_id: int, p_bu_id: String, p_vehicle: int, p_crates: int, p_deadline: float) -> void:
	id = p_id
	bu_id = p_bu_id
	vehicle = p_vehicle
	crates_required = p_crates
	deadline = p_deadline
	time_left = p_deadline

func set_shapes(ids: Array) -> void:
	crate_shapes = ids.duplicate()

func color() -> Color:
	return BUData.color(bu_id)

func material() -> String:
	return BUData.material(bu_id)

func vehicle_name() -> String:
	return "PL" if vehicle == Vehicle.PL else "VL"

# Volume du camion pour le mini-jeu de chargement : (colonnes, rangées).
# Grille orientée verticalement (plus haute que large) : on empile les caisses du haut
# vers le bas, façon Tetris.
func truck_grid() -> Vector2i:
	return Vector2i(6, 8) if vehicle == Vehicle.PL else Vector2i(4, 6)
