extends MtrShow
## Hands that turn into ice, water, fire, earth, wind or light, made by the tool element_hands. Play this scene: 1 to 6 another matter, space or a touch strikes, N night, C less motion.
## Yours to change. In a fight of your own it is three lines (what else they know stands on top of kit/matter/mtr_hand.gd and mtr_break.gd):
##   var hand := MtrHand.wear(hero, "ice")          hand.turns(1.0)          the arm turns and the blade grows
##   hand.breaks_on(foe)                            in the step in which the blow lands


func _init() -> void:
	matter = "{{MATTER}}"
	figure = "{{FIGURE}}"                      # a painted figure of this game (paint_figure); "": the flat neutral one of the kit
