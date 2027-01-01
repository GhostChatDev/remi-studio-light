# The 95 moves (made by tools/tables.gd, do not write here)

60 steps are a second. **Contact** is the step in which a blow is there and the steps in which it is fast, with the joint that hits: `ShfMoves.blow(move)`. **Goes**: metres in one round, x to its left, z ahead, of a body as it came, 2.2 m high: `ShfMoves.stride(move)`. A move that does not go round ends in its last pose.

## Stand and wait

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `2H_Melee_Idle` | 64 | yes |  |  |
| `Idle` | 64 | yes |  |  |
| `Idle_B` | 128 | yes |  |  |
| `Idle_Combat` | 256 | yes |  |  |
| `T-Pose` | 1 |  |  |  |
| `Unarmed_Idle` | 64 | yes |  |  |
| `Unarmed_Pose` | 1 |  |  |  |

## Blows

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `1H_Melee_Attack_Chop` | 64 |  | 35 (33 to 36) tip_r |  |
| `1H_Melee_Attack_Jump_Chop` | 80 |  | 45 (43 to 46) tip_r |  |
| `1H_Melee_Attack_Slice_Diagonal` | 60 |  | 24 (23 to 26) tip_r |  |
| `1H_Melee_Attack_Slice_Horizontal` | 64 |  | 15 (15 to 18) tip_r |  |
| `1H_Melee_Attack_Stab` | 96 |  | 25 (21 to 26) tip_r |  |
| `2H_Melee_Attack_Chop` | 98 |  | 49 (43 to 52) tip_r |  |
| `2H_Melee_Attack_Slice` | 66 |  | 24 (23 to 26) tip_r |  |
| `2H_Melee_Attack_Spin` | 144 |  | 42 (39 to 54) tip_r, 72 (63 to 76) tip_r |  |
| `2H_Melee_Attack_Spinning` | 40 | yes |  |  |
| `2H_Melee_Attack_Stab` | 96 |  | 25 (21 to 26) tip_r |  |
| `Dualwield_Melee_Attack_Chop` | 76 |  | 29 (27 to 34) tip_r, 52 (49 to 54) tip_l |  |
| `Dualwield_Melee_Attack_Slice` | 70 |  | 37 (33 to 38) tip_r, 43 (43 to 48) tip_r |  |
| `Dualwield_Melee_Attack_Stab` | 96 |  | 24 (21 to 24) tip_r |  |
| `Unarmed_Melee_Attack_Kick` | 56 |  | 20 (15 to 20) foot_r |  |
| `Unarmed_Melee_Attack_Punch_A` | 88 |  | 28 (23 to 28) hand_r |  |
| `Unarmed_Melee_Attack_Punch_B` | 100 |  | 28 (23 to 30) hand_r |  |

## Go

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `Dodge_Backward` | 24 |  |  |  |
| `Dodge_Forward` | 24 |  |  |  |
| `Dodge_Left` | 24 |  |  |  |
| `Dodge_Right` | 24 |  |  |  |
| `Jump_Full_Long` | 140 |  |  |  |
| `Jump_Full_Short` | 70 |  |  |  |
| `Jump_Idle` | 64 | yes |  |  |
| `Jump_Land` | 40 |  |  |  |
| `Jump_Start` | 36 |  |  |  |
| `Running_A` | 48 | yes |  | 0.00, 3.67 |
| `Running_B` | 64 | yes |  | 0.00, 2.41 |
| `Running_C` | 48 | yes |  | 0.00, 3.62 |
| `Running_Strafe_Left` | 48 | yes |  | 3.17, 1.81 |
| `Running_Strafe_Right` | 48 | yes |  | -3.15, 1.81 |
| `Walking_A` | 64 | yes |  | 0.00, 0.92 |
| `Walking_B` | 64 | yes |  | 0.00, 0.97 |
| `Walking_Backwards` | 64 | yes |  | 0.00, -0.92 |
| `Walking_C` | 96 | yes |  | 0.00, 0.96 |
| `Walking_D_Skeletons` | 96 | yes |  | 0.00, 1.20 |

## Shoot and cast

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `1H_Ranged_Aiming` | 64 |  |  |  |
| `1H_Ranged_Reload` | 70 |  |  |  |
| `1H_Ranged_Shoot` | 64 |  | 3 (3 to 3) hand_r |  |
| `1H_Ranged_Shooting` | 96 | yes |  |  |
| `2H_Ranged_Aiming` | 96 |  |  |  |
| `2H_Ranged_Reload` | 96 |  |  |  |
| `2H_Ranged_Shoot` | 64 |  | 3 (3 to 3) hand_r |  |
| `2H_Ranged_Shooting` | 64 | yes |  |  |
| `Spellcast_Long` | 152 |  |  |  |
| `Spellcast_Raise` | 126 |  |  |  |
| `Spellcast_Shoot` | 56 |  | 10 (3 to 11) hand_r |  |
| `Spellcast_Summon` | 258 |  |  |  |
| `Spellcasting` | 40 | yes |  |  |
| `Throw` | 82 |  | 44 (37 to 45) hand_r |  |

## Shield

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `Block` | 64 |  |  |  |
| `Block_Attack` | 64 |  | 25 (19 to 26) hand_l |  |
| `Block_Hit` | 64 |  |  |  |
| `Blocking` | 64 | yes |  |  |

## Be hit, fall, rise

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `Death_A` | 48 |  |  |  |
| `Death_A_Pose` | 1 |  |  |  |
| `Death_B` | 158 |  |  |  |
| `Death_B_Pose` | 1 |  |  |  |
| `Death_C_Pose` | 1 |  |  |  |
| `Death_C_Skeletons` | 120 |  |  |  |
| `Death_C_Skeletons_Resurrect` | 162 |  |  |  |
| `Hit_A` | 40 |  |  |  |
| `Hit_B` | 52 |  |  |  |
| `Lie_Down` | 180 |  |  |  |
| `Lie_Idle` | 160 | yes |  |  |
| `Lie_Pose` | 1 |  |  |  |
| `Lie_StandUp` | 140 |  |  |  |
| `Skeleton_Inactive_Standing_Pose` | 1 |  |  |  |
| `Skeletons_Awaken_Floor` | 138 |  |  |  |
| `Skeletons_Awaken_Floor_Long` | 230 |  |  |  |
| `Skeletons_Awaken_Standing` | 60 |  |  |  |
| `Skeletons_Inactive_Floor_Pose` | 1 |  |  |  |
| `Spawn_Ground_Skeletons` | 214 |  |  |  |

## Live

| Move | Steps | Round | Contact | Goes |
|---|---|---|---|---|
| `Cheer` | 100 |  |  |  |
| `Interact` | 78 |  |  |  |
| `PickUp` | 78 |  |  |  |
| `Sit_Chair_Down` | 48 |  |  |  |
| `Sit_Chair_Idle` | 216 | yes |  |  |
| `Sit_Chair_Pose` | 1 |  |  |  |
| `Sit_Chair_StandUp` | 48 |  |  |  |
| `Sit_Floor_Down` | 60 |  |  |  |
| `Sit_Floor_Idle` | 240 | yes |  |  |
| `Sit_Floor_Pose` | 1 |  |  |  |
| `Sit_Floor_StandUp` | 68 |  |  |  |
| `Spawn_Air` | 78 |  |  |  |
| `Spawn_Ground` | 78 |  |  |  |
| `Taunt` | 62 |  |  |  |
| `Taunt_Longer` | 180 |  |  |  |
| `Use_Item` | 96 |  |  |  |
