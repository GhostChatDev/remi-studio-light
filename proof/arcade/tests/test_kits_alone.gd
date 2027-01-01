extends KitAlone
## Every kit that has no test of its own beside this one, a new one too.


func run() -> void:
	for kit in kits():
		if not kit in ["action", "combo", "fight", "look", "net", "rig"]:      # these have a test of their own: tested twice at once, they share a folder
			one(kit)
