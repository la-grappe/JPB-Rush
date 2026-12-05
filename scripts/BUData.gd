class_name BUData
extends RefCounted

# Définition des Business Units : couleur de commande + catégorie de matériel.
# Le vertical slice n'active qu'Event Services ; les autres BU sont déclarées ici
# pour être branchées sans refonte dans les phases ultérieures.

const EVENT_SERVICES := "event_services"

const BUS := {
	"event_services": {"label": "Event Services", "color": Color("00c8d7"), "material": "son"},
	# --- Phases suivantes (hors slice) ---
	"av_management": {"label": "AV Management", "color": Color("f2b134"), "material": "lumiere"},
	"corporate": {"label": "Corporate", "color": Color("4f9d69"), "material": "video"},
	"corporate_spear_it": {"label": "Corporate Spear IT", "color": Color("8a5cf6"), "material": "it"},
	"set_design": {"label": "Set Design", "color": Color("e0553b"), "material": "decors"},
}

static func label(bu_id: String) -> String:
	return BUS.get(bu_id, {}).get("label", bu_id)

static func color(bu_id: String) -> Color:
	return BUS.get(bu_id, {}).get("color", Color.WHITE)

static func material(bu_id: String) -> String:
	return BUS.get(bu_id, {}).get("material", "")
