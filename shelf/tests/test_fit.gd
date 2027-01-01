extends TestKit
## ShfFit: the moves on a skeleton that has nothing in common with theirs but being human: other names, other axes in every bone, arms hanging, twice as tall, looking elsewhere.

const TALL: float = 1.9

## name, parent, place in the body (x to its left, y up, z ahead), metres at 1.0
const BONES: Array = [
	["mixamorig_Hips", -1, Vector3(0, 0.55, 0)], ["mixamorig_Spine", 0, Vector3(0, 0.65, 0)], ["mixamorig_Spine2", 1, Vector3(0, 0.78, 0)], ["mixamorig_Neck", 2, Vector3(0, 0.93, 0)], ["mixamorig_Head", 3, Vector3(0, 0.98, 0)],
	["mixamorig_LeftShoulder", 2, Vector3(0.03, 0.90, 0)], ["mixamorig_LeftArm", 5, Vector3(0.11, 0.90, 0)], ["mixamorig_LeftForeArm", 6, Vector3(0.18, 0.77, 0)], ["mixamorig_LeftHand", 7, Vector3(0.24, 0.64, 0.01)], ["mixamorig_LeftHandIndex1", 8, Vector3(0.27, 0.59, 0.01)],
	["mixamorig_RightShoulder", 2, Vector3(-0.03, 0.90, 0)], ["mixamorig_RightArm", 10, Vector3(-0.11, 0.90, 0)], ["mixamorig_RightForeArm", 11, Vector3(-0.18, 0.77, 0)], ["mixamorig_RightHand", 12, Vector3(-0.24, 0.64, 0.01)],
	["mixamorig_LeftUpLeg", 0, Vector3(0.06, 0.52, 0)], ["mixamorig_LeftLeg", 14, Vector3(0.06, 0.29, 0.005)], ["mixamorig_LeftFoot", 15, Vector3(0.06, 0.05, 0)], ["mixamorig_LeftToeBase", 16, Vector3(0.06, 0.01, 0.08)],
	["mixamorig_RightUpLeg", 0, Vector3(-0.06, 0.52, 0)], ["mixamorig_RightLeg", 18, Vector3(-0.06, 0.29, 0.005)], ["mixamorig_RightFoot", 19, Vector3(-0.06, 0.05, 0)], ["mixamorig_RightToeBase", 20, Vector3(-0.06, 0.01, 0.08)],
]


func run() -> void:
	var facing := Basis(Vector3.UP, 1.0)
	var skeleton := _stranger(facing, "")
	var fit := ShfFit.new(skeleton)
	check(fit.missing.is_empty() and fit.bones.size() == 18, "all bones found by their names, %d" % fit.bones.size())
	check(skeleton.get_bone_name(fit.bones["upperarm.l"]) == "mixamorig_LeftArm" and skeleton.get_bone_name(fit.bones["lowerleg.r"]) == "mixamorig_RightLeg", "an arm is no shoulder, a lower leg no thigh")
	_moves(skeleton, fit, facing)
	skeleton.free()

	var odd := _stranger(Basis.IDENTITY, "x")
	var lost := ShfFit.new(odd)
	check("upperarm.l" in lost.missing, "names that no word fits are said: %s" % [lost.missing.slice(0, 3)])
	var by_hand: Dictionary = {}
	for bone: String in fit.bones:
		by_hand[bone] = odd.get_bone_name(fit.bones[bone])
	check(ShfFit.new(odd, by_hand).missing.is_empty(), "and can be given by hand")
	odd.free()
	check(ShfFit._plain("thigh_l") == ["thigh", ".l"] and ShfFit._plain("UpperArm.R") == ["upperarm", ".r"] and ShfFit._plain("RightLowerLeg") == ["lowerleg", ".r"] and ShfFit._plain("DEF-forearm.L") == ["forearm", ".l"], "four ways to write a side")
	check(ShfFit._plain("Bip01 L UpperArm") == ["upperarm", ".l"] and ShfFit._plain("LeftToeBase") == ["toebase", ".l"], "and two more")


func _moves(skeleton: Skeleton3D, fit: ShfFit, facing: Basis) -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	holder.add_child(skeleton)
	var player := AnimationPlayer.new()
	holder.add_child(player)
	player.add_animation_library("shf", fit.library(holder, ["Idle", "1H_Melee_Attack_Chop", "Unarmed_Melee_Attack_Kick", "Walking_A", "1H_Melee_Attack_Slice_Diagonal"]))
	check(player.get_animation("shf/Walking_A").loop_mode == Animation.LOOP_LINEAR and is_equal_approx(player.get_animation("shf/Idle").length, 64 / 60.0), "length and going round stay")
	var off := 0.0
	var angle := 0.0
	var low := 1.0
	for move in player.get_animation_library("shf").get_animation_list():
		for k in 7:
			var long := player.get_animation("shf/" + move).length
			var keys := ceili(long * ShfFit.KEYS_A_SECOND)
			var at := long * roundi(keys * k / 6.0) / keys
			player.play("shf/" + move)
			player.seek(at, true)
			var pose := ShfMoves.pose(move, at)
			for side: String in ["l", "r"]:
				var arm := _way(skeleton, fit, "upperarm." + side, "lowerarm." + side)
				angle = maxf(angle, arm.angle_to(facing * ((pose["lowerarm." + side] as Transform3D).origin - (pose["upperarm." + side] as Transform3D).origin)))
				var foot := facing.transposed() * skeleton.get_bone_global_pose(fit.bones["foot." + side]).origin
				off = maxf(off, absf(foot.y / TALL - 0.05 - ((pose["foot." + side] as Transform3D).origin.y - 0.145) * 0.52 / 0.519))
				low = minf(low, foot.y)
	near(rad_to_deg(angle), 0.0, 1.0, "upper arms point where the animator pointed them, degrees off at most")
	near(off, 0.0, 0.03, "ankles are as high as his, measured in legs")
	player.play("shf/1H_Melee_Attack_Chop")
	player.seek(ShfMoves.moment("1H_Melee_Attack_Chop", "active", 0.0), true)
	var hand := facing.transposed() * skeleton.get_bone_global_pose(fit.bones["hand.r"]).origin
	check(hand.z > 0.25, "at the contact the right hand is ahead of the body, whichever way it looks: %s" % hand)
	_planted(player, skeleton, fit, facing)
	holder.remove_child(skeleton)
	holder.free()


## In the diagonal cut the right foot stands while the hips turn: it must stand here too.
func _planted(player: AnimationPlayer, skeleton: Skeleton3D, fit: ShfFit, _facing: Basis) -> void:
	player.play("shf/1H_Melee_Attack_Slice_Diagonal")
	var way := 0.0
	var turned := 0.0
	var first := Transform3D()
	var hips := 0.0
	for k in 7:
		player.seek((22 + k) / 60.0, true)
		var here := skeleton.get_bone_global_pose(fit.bones["foot.r"])
		var turn := skeleton.get_bone_global_pose(fit.bones.hips).basis.get_euler().y
		if k == 0:
			first = here
			hips = turn
		way = maxf(way, here.origin.distance_to(first.origin))
		turned = maxf(turned, absf(angle_difference(turn, hips)))
	check(way < 0.06 * TALL and turned > 0.15, "a foot stays (%.3f m) while the hips turn over it (%.0f degrees)" % [way, rad_to_deg(turned)])


func _way(skeleton: Skeleton3D, fit: ShfFit, from: String, to: String) -> Vector3:
	return skeleton.get_bone_global_pose(fit.bones[to]).origin - skeleton.get_bone_global_pose(fit.bones[from]).origin


func _stranger(facing: Basis, before: String) -> Skeleton3D:
	var s := Skeleton3D.new()
	var whole: Array[Transform3D] = []
	for i in BONES.size():
		var turn := Basis.from_euler(Vector3(i * 0.7, i * 1.3, i * -0.4))
		whole.append(Transform3D(facing * turn, facing * (BONES[i][2] as Vector3) * TALL))
		s.add_bone(before + str(BONES[i][0]) if before == "" else "%s%d" % [before, i])
		s.set_bone_parent(i, BONES[i][1])
		s.set_bone_rest(i, whole[i] if BONES[i][1] < 0 else whole[BONES[i][1]].affine_inverse() * whole[i])
	s.reset_bone_poses()
	return s
