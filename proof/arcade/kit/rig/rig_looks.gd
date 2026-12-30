class_name RigLooks
extends RefCounted
## Ten people of our own, different also as black shapes. A look is plain data; copy one and change it to make another person.
##
## Body: height (m), legs, arms, shoulders, hips, waist, bulk (muscle), limb, belly, bust, neck_wide, head, hands (shares, 1 = usual)
## Top: top none|tank|shirt|hoodie|jacket, top_color, top_trim, vee (open front, m), loose, waist_y, hem, sleeve (m from the shoulder), sleeve_loose, cuff
## Legs: legs_color, trouser (m from the hip, 0.80 = ankle), trouser_loose, boot (shaft, m), shoe_color, shoes "bare"
## Head: skin, hair short|spiky|tail|braid|topknot|crest|bob|swept|none, hair_color, hair_long, beard, stubble, age, jaw, brow, brow_tilt, nose, eyes, mask full|machine|half, hat wide|band
## Loose: belt_color, belt_ends, coat (tail length, m), scarf, cape.   Plates: pads, knee_pads, machine

static func _c(hex: String) -> Color:
	return Color.html(hex)


static var ALL: Dictionary = {
	# the all-round fighter: open teal jacket over dark wide trousers, copper hair, one long ochre sash end, wrapped arms, boots
	"ren_hale": {"name": "Ren Hale", "height": 1.80, "bulk": 1.10, "shoulders": 1.04, "hands": 1.06, "skin": _c("d9a07c"),
		"hair": "swept", "hair_color": _c("9a4a24"), "brow_color": _c("6b3219"), "eye_color": _c("3b5a48"),
		"top": "jacket", "top_color": _c("1f6f78"), "top_trim": _c("e8dcc0"), "vee": 0.34, "loose": 0.012, "sleeve": 0.12, "sleeve_loose": 0.026, "cuff": 0.004,
		"wrap": [0.30, 0.555, _c("d9a441"), 0.004], "glove_color": _c("d9a441"), "finger_color": _c("d9a07c"),
		"legs_color": _c("2b2f3d"), "trouser": 0.66, "trouser_loose": 0.046, "trouser_cuff": 0.003, "trouser_folds": 0.007, "boot": 0.16, "boot_loose": 0.010, "shoe_color": _c("5a3a28"), "shoe_trim": _c("d9a441"),
		"belt_color": _c("d9a441"), "belt_high": 0.030, "belt_ends": 0.46},
	# the wrestler: very wide, bald, great beard, bare chest with one strap
	"bruno_kaz": {"name": "Bruno Kaz", "height": 1.94, "legs": 0.95, "bulk": 1.55, "limb": 1.38, "shoulders": 1.28, "hips": 1.18, "waist": 1.30, "belly": 0.55, "neck_wide": 1.45, "arms": 1.03, "hands": 1.28, "head": 1.04,
		"skin": _c("b9805c"), "hair": "none", "beard": 0.13, "beard_color": _c("7a3a1c"), "brow_color": _c("5c2c16"), "brow": 1.5, "brow_tilt": 0.25, "jaw": 1.18, "nose": 1.25,
		"top": "none", "sash": _c("3a2a22"), "wrap": [0.36, 0.555, _c("3a2a22"), 0.007], "glove_color": _c("b9805c"),
		"legs_color": _c("5b2f6b"), "trouser": 0.42, "trouser_loose": 0.012, "boot": 0.30, "boot_loose": 0.008, "shoe_color": _c("2b2422"), "shoe_trim": _c("d6a63c"), "knee_pads": _c("2b2422"), "shoe_big": 1.15,
		"belt_color": _c("2b2422"), "belt_high": 0.040, "buckle": _c("d6a63c")},
	# the duellist: tall and slim, long dark coat, white pony tail
	"isolde_vane": {"name": "Isolde Vane", "height": 1.86, "legs": 1.07, "bulk": 0.86, "limb": 0.84, "shoulders": 0.92, "hips": 1.02, "waist": 0.84, "bust": 0.42, "neck_wide": 0.84, "head": 0.95, "hands": 0.95,
		"skin": _c("efcfb8"), "hair": "tail", "hair_color": _c("e6e3ea"), "hair_long": 0.52, "hair_tie": _c("8d1f36"), "brow_color": _c("8d8792"), "lips": _c("a3263f"), "jaw": 0.84, "chin": 0.8, "brow": 0.6, "nose": 0.85, "eyes": 1.18, "lash": 1.7, "eye_color": _c("5b2a7a"), "gaunt": 0.4,
		"top": "jacket", "top_color": _c("2a2740"), "top_trim": _c("a83246"), "vee": 0.13, "loose": 0.004, "collar": 1.35, "sleeve": 0.52, "sleeve_loose": 0.012, "cuff": 0.009,
		"glove_color": _c("a83246"), "legs_color": _c("191822"), "trouser": 0.60, "trouser_loose": 0.004, "boot": 0.36, "boot_loose": 0.006, "shoe_color": _c("3a2028"), "shoe_trim": _c("b99a5b"),
		"coat": 0.62, "coat_color": _c("2a2740"), "coat_trim": _c("a83246"), "belt_color": _c("b99a5b"), "belt_high": 0.014},
	# the young runner: small, big shoes, hood, spiky hair
	"pip_arlo": {"name": "Pip Arlo", "height": 1.62, "legs": 0.97, "bulk": 0.90, "limb": 0.86, "shoulders": 0.93, "waist": 0.95, "neck_wide": 0.82, "head": 1.10, "hands": 1.10,
		"skin": _c("8a5a3c"), "hair": "spiky", "hair_color": _c("f08a24"), "brow_color": _c("5a3014"), "eyes": 1.25, "jaw": 0.90, "chin": 0.8, "nose": 0.8, "brow": 0.8, "brow_tilt": 0.05, "eye_color": _c("2a1a10"), "gaunt": 0.0,
		"top": "hoodie", "top_color": _c("f2c230"), "top_trim": _c("d79a18"), "loose": 0.022, "waist_y": 0.97, "sleeve": 0.33, "sleeve_loose": 0.022, "cuff": 0.004,
		"glove_color": _c("24272e"), "finger_color": _c("8a5a3c"), "glove_fat": 1.12, "legs_color": _c("2f4a7d"), "trouser": 0.47, "trouser_loose": 0.036, "trouser_cuff": 0.003,
		"boot": 0.07, "boot_loose": 0.012, "shoe_color": _c("e8442e"), "shoe_trim": _c("f4f1e8"), "sole_color": _c("f4f1e8"), "shoe_big": 1.24},
	# the old master: bent brow, white beard to the chest, wide sleeves
	"oda_ferrin": {"name": "Oda Ferrin", "height": 1.67, "legs": 0.95, "bulk": 0.92, "limb": 0.88, "shoulders": 0.95, "waist": 1.05, "neck_wide": 0.9, "head": 1.05,
		"skin": _c("d8b08e"), "hair": "topknot", "hair_color": _c("d9d6cf"), "beard": 0.20, "age": 0.8, "brow": 1.8, "brow_tilt": -0.15, "nose": 1.15, "gaunt": 2.0, "eyes": 0.75, "eye_color": _c("3a3a44"),
		"top": "jacket", "top_color": _c("6d7f4a"), "top_trim": _c("2f3b2a"), "vee": 0.20, "loose": 0.022, "sleeve": 0.42, "sleeve_loose": 0.085, "cuff": 0.003, "folds": 0.008,
		"legs_color": _c("3b3f45"), "trouser": 0.775, "trouser_loose": 0.060, "trouser_folds": 0.008, "shoe_color": _c("22201e"),
		"belt_color": _c("2f3b2a"), "belt_high": 0.034, "belt_ends": 0.30, "coat": 0.26, "coat_color": _c("6d7f4a"), "coat_trim": _c("2f3b2a"), "coat_wide": 2.4},
	# the masked one: horned bone mask, long red scarf, shoulder pads
	"the_harrow": {"name": "The Harrow", "height": 1.88, "legs": 1.03, "bulk": 1.18, "limb": 1.05, "shoulders": 1.12, "waist": 0.95, "hands": 1.12, "head": 1.0,
		"skin": _c("3a3444"), "hair": "none", "mask": "full", "mask_color": _c("e6dcc6"), "mask_trim": _c("6e1a1f"), "glow": _c("ff9b2e"),
		"top": "shirt", "neckline": 1.47, "top_color": _c("25222d"), "top_trim": _c("14121a"), "loose": 0.006, "sleeve": 0.40, "sleeve_loose": 0.006, "cuff": 0.0,
		"wrap": [0.33, 0.555, _c("6e1a1f"), 0.009], "glove_color": _c("14121a"), "pads": 1.05, "plate_color": _c("4b4757"), "plate_trim": _c("6e1a1f"),
		"legs_color": _c("2f2b38"), "trouser": 0.56, "trouser_loose": 0.034, "trouser_folds": 0.007, "boot": 0.32, "boot_loose": 0.010, "shoe_color": _c("14121a"), "shoe_trim": _c("6e1a1f"), "knee_pads": _c("4b4757"),
		"belt_color": _c("6e1a1f"), "belt_high": 0.030, "scarf": 0.80, "scarf_color": _c("a01f26")},
	# the machine: plates, light band, no face
	"unit_osric": {"name": "Unit Osric", "height": 1.92, "legs": 0.99, "bulk": 1.20, "limb": 1.02, "shoulders": 1.22, "waist": 0.82, "hands": 1.30, "head": 0.98, "neck_wide": 0.9,
		"skin": _c("2c3036"), "hair": "none", "mask": "machine", "mask_color": _c("d8dde2"), "mask_trim": _c("e07b22"), "glow": _c("3fe0ff"), "shine": 0.75,
		"top": "shirt", "top_color": _c("2c3036"), "top_trim": _c("e07b22"), "glove_color": _c("5a626b"), "machine": true, "pads": 1.30, "plate_color": _c("d8dde2"), "plate_trim": _c("e07b22"),
		"legs_color": _c("2c3036"), "trouser": 0.80, "trouser_loose": 0.002, "boot": 0.055, "boot_loose": 0.020, "shoe_color": _c("d8dde2"), "shoe_trim": _c("e07b22"), "shoe_big": 1.32, "sole_color": _c("33383e")},
	# the dancer of kicks: short top, very wide trousers, long braid
	"mara_sol": {"name": "Mara Sol", "height": 1.73, "legs": 1.05, "bulk": 0.93, "limb": 0.92, "shoulders": 0.92, "hips": 1.12, "waist": 0.86, "bust": 0.55, "neck_wide": 0.86, "head": 0.98, "hands": 0.98,
		"skin": _c("8f5436"), "hair": "braid", "hair_color": _c("1b1216"), "hair_long": 0.66, "hair_tie": _c("f0b429"), "lips": _c("a8402f"), "jaw": 0.86, "chin": 0.85, "brow": 0.65, "nose": 0.9, "eyes": 1.15, "lash": 1.6, "eye_color": _c("4a2c12"), "gaunt": 0.4,
		"top": "tank", "top_color": _c("e2542f"), "neckline": 1.365, "waist_y": 0.985, "hem": 1.19, "loose": 0.003, "wrap": [0.27, 0.555, _c("f0b429"), 0.0035], "glove_color": _c("f0b429"), "finger_color": _c("8f5436"),
		"legs_color": _c("3d2a63"), "trouser": 0.76, "trouser_loose": 0.080, "trouser_cuff": 0.004, "trouser_folds": 0.010, "shoes": "bare", "belt_color": _c("f0b429"), "belt_high": 0.030, "belt_ends": 0.36, "belt_out": 0.95},
	# the wanderer: straw hat, short cape, thin beard
	"tobias_reed": {"name": "Tobias Reed", "height": 1.79, "legs": 1.02, "bulk": 0.95, "limb": 0.92, "shoulders": 0.98, "waist": 0.92, "head": 0.98,
		"skin": _c("c98f68"), "hair": "short", "hair_color": _c("4a3626"), "beard": 0.035, "hat": "wide", "hat_color": _c("c9a25a"), "eye_color": _c("3d4c5a"), "nose": 1.2, "age": 0.3,
		"top": "shirt", "top_color": _c("d8cfba"), "top_trim": _c("a49a82"), "loose": 0.010, "sleeve": 0.40, "sleeve_loose": 0.022, "cape": 0.33, "cape_color": _c("8a3f2b"), "cape_trim": _c("d8b063"),
		"glove_color": _c("4b382b"), "legs_color": _c("4a4f3a"), "trouser": 0.62, "trouser_loose": 0.026, "trouser_folds": 0.006, "boot": 0.28, "boot_loose": 0.014, "shoe_color": _c("4b382b"), "belt_color": _c("4b382b"), "buckle": _c("b9a36a")},
	# the brawler: heavy woman, crest of hair, vest and big gloves
	"greta_stahl": {"name": "Greta Stahl", "height": 1.76, "legs": 0.99, "bulk": 1.22, "limb": 1.16, "shoulders": 1.10, "hips": 1.22, "waist": 1.10, "bust": 0.62, "neck_wide": 1.05, "hands": 1.22, "head": 1.0,
		"skin": _c("e8b798"), "hair": "crest", "hair_color": _c("23b08a"), "brow_color": _c("2f5a4c"), "lips": _c("7a2740"), "jaw": 1.02, "brow": 0.9, "brow_tilt": 0.22, "eyes": 1.05, "lash": 1.4, "eye_color": _c("2d6a7d"),
		"top": "tank", "top_color": _c("3a3f49"), "neckline": 1.38, "loose": 0.004, "waist_y": 1.0, "wrap": [0.40, 0.555, _c("b8322f"), 0.012], "glove_color": _c("b8322f"), "glove_fat": 1.25,
		"legs_color": _c("6b7280"), "trouser": 0.60, "trouser_loose": 0.020, "trouser_folds": 0.006, "boot": 0.26, "boot_loose": 0.013, "shoe_color": _c("23252b"), "shoe_trim": _c("b8322f"), "shoe_big": 1.12, "knee_pads": _c("23252b"),
		"belt_color": _c("23252b"), "buckle": _c("c9ccd2")},
}


static func names() -> Array[String]:
	var out: Array[String] = []
	out.assign(ALL.keys())
	return out


## The same person in other clothes: colours of cloth are turned around the colour circle, for a second player with the same body.
static func recolored(id: String, turn: float = 0.45) -> Dictionary:
	var out: Dictionary = (ALL[id] as Dictionary).duplicate(true)
	for k: String in ["top_color", "top_trim", "legs_color", "belt_color", "coat_color", "coat_trim", "scarf_color", "cape_color", "cape_trim", "shoe_trim", "glove_color", "plate_trim", "mask_trim", "hair_tie"]:
		if out.has(k) and not (k == "glove_color" and out[k] == out.get("skin")):
			var c: Color = out[k]
			out[k] = Color.from_hsv(fmod(c.h + turn, 1.0), minf(c.s * 1.1, 1.0), clampf(c.v * 1.05, 0.12, 1.0))
	return out
