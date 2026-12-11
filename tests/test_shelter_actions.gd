extends RefCounted

static func run(check: Callable) -> void:
	var Poses = load("res://city/action_poses.gd")
	var Shelter = load("res://city/box_tracks.gd")
	var PoseRig = load("res://city/pose_rig.gd")
	var unrelated: Dictionary = Poses.pose("jab_1",0.5)
	var original := unrelated.duplicate(true)
	check.call(Shelter.apply("jab_1",0.5,unrelated)==original and unrelated==original,"Shelter posing does not modify other actions")
	for name in ["box_enter","box_exit"]:
		check.call(Poses.duration(name)>1.0,"Cardboard shelter has its own animation: "+name)
		if Poses.duration(name)<=0:
			return
	var entering: Dictionary = Poses.pose("box_enter",0)
	var inside: Dictionary = Poses.pose("box_enter",1)
	var emerging: Dictionary = Poses.pose("box_exit",0)
	var outside: Dictionary = Poses.pose("box_exit",1)
	check.call(entering.opacity>0.99 and absf(entering.offset.x)<0.01,"Box entry begins standing outside the shelter")
	check.call(inside.opacity<0.01 and inside.offset.x>58,"Box entry ends completely inside the cardboard shelter")
	check.call(emerging.opacity<0.01 and emerging.offset.x>58,"Box exit begins hidden inside the shelter")
	check.call(outside.opacity>0.99 and absf(outside.offset.x)<0.1,"Box exit finishes visibly outside the shelter")
	check.call(absf(outside.body_y)<0.1,"Larry stands back up after leaving his box")
	check.call(outside.get("body_facing",1.0)<-0.99,"Larry crawls out head first, facing away from his box")
	check.call(absf(outside.left_foot.y+2)<0.01 and absf(outside.right_foot.y+2)<0.01,"Larry finishes his shelter exit with grounded feet")
	for time in [0.21,0.22,0.23]:
		var contact: Dictionary = Poses.pose("box_enter",time)
		var hand: Vector2 = PoseRig.stage_point(contact,contact.front_hand)
		check.call(hand.distance_to(Shelter.layout("box_enter",time).grip)<0.001,"Larry's hand follows the cardboard flap while lifting it")
	var premature_stand: Dictionary = Poses.pose("box_exit",0.59)
	var stumble: Dictionary = Poses.pose("box_exit",0.715)
	check.call(stumble.offset.x<outside.offset.x and stumble.body_y>premature_stand.body_y+4 and stumble.torso_angle>0.5,"Larry lurches forward and drops to catch himself after standing too soon")
	for time in [0.70,0.715,0.73]:
		var catch: Dictionary = Poses.pose("box_exit",time)
		var palm: Vector2 = PoseRig.stage_point(catch,catch.front_hand)
		check.call(catch.get("brace_weight",0.0)>0.99 and palm.distance_to(catch.brace_anchor)<0.001,"Larry's stumbling catch keeps his palm planted on the floor")
