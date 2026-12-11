extends RefCounted

static func run(check: Callable) -> void:
	var Poses = load("res://city/action_poses.gd")
	var registered := true
	for name in ["bike_ride","bike_hit","bike_wipeout","bike_win","victory"]:
		var available: bool = Poses.duration(name)>0
		check.call(available,"New animation is registered: "+name)
		registered = registered and available
	if not registered:
		return
	var Layout = load("res://city/bicycle_layout.gd")
	var Motion = load("res://city/bicycle_motion.gd")
	var PoseRig = load("res://city/pose_rig.gd")
	var contact_error := 0.0
	var seat_error := 0.0
	var lowest_wheel := -100.0
	for frame in 241:
		var seconds := frame/60.0
		var pose: Dictionary = Motion.pose("bike_ride",seconds)
		var bike: Transform2D = pose.bike_transform
		contact_error = maxf(contact_error,PoseRig.stage_point(pose,pose.front_hand).distance_to(bike*Layout.FRONT_GRIP))
		contact_error = maxf(contact_error,PoseRig.stage_point(pose,pose.back_hand).distance_to(bike*Layout.BACK_GRIP))
		contact_error = maxf(contact_error,PoseRig.stage_point(pose,pose.right_foot).distance_to(bike*Layout.pedal(pose.bike_crank_angle)))
		contact_error = maxf(contact_error,PoseRig.stage_point(pose,pose.left_foot).distance_to(bike*Layout.pedal(pose.bike_crank_angle,true)))
		seat_error = maxf(seat_error,PoseRig.stage_point(pose,pose.hip).distance_to(bike*Layout.SEAT))
		var radius: float = (Layout.WHEEL_RADIUS+0.5)*Vector2(bike.x.y,bike.y.y).length()
		for axle in [Layout.REAR_AXLE,Layout.FRONT_AXLE]:
			lowest_wheel = maxf(lowest_wheel,(bike*axle).y+radius)
	check.call(contact_error<0.01,"Riding hands and bare feet remain attached to handlebars and opposite pedals")
	check.call(seat_error<0.01,"Larry stays seated while his upper body sways")
	check.call(lowest_wheel<0.15,"The bicycle tyres remain above the street throughout the riding loop")
	var first: Dictionary = Motion.pose("bike_ride",0)
	var last: Dictionary = Motion.pose("bike_ride",Motion.duration("bike_ride"))
	var seam := 0.0
	for field in ["front_hand","back_hand","left_foot","right_foot","head_offset","hip"]:
		seam = maxf(seam,first[field].distance_to(last[field]))
	check.call(seam<0.001 and absf(first.torso_angle-last.torso_angle)<0.001,"Pedalling and drunken sway close into a seamless riding loop")
	var reacted := false
	for seconds in [0.12,0.22,0.35,0.5]:
		var hit: Dictionary = Motion.pose("bike_hit",seconds)
		var ride: Dictionary = Motion.pose("bike_ride",seconds)
		reacted = reacted or absf(hit.torso_angle-ride.torso_angle)>0.08 or hit.head_offset.distance_to(ride.head_offset)>0.6
	check.call(reacted,"A bicycle hit visibly jolts Larry instead of repeating ordinary pedalling")
	var hit_end: Dictionary = Motion.pose("bike_hit",Motion.duration("bike_hit"))
	var ride_end: Dictionary = Motion.pose("bike_ride",Motion.duration("bike_hit"))
	check.call(hit_end.front_hand.distance_to(ride_end.front_hand)<0.01 and hit_end.right_foot.distance_to(ride_end.right_foot)<0.01 and absf(hit_end.torso_angle-ride_end.torso_angle)<0.01,"A nonfatal bicycle hit returns to mounted riding")
	var fallen: Dictionary = Motion.pose("bike_wipeout",Motion.duration("bike_wipeout"))
	var fallen_bike: Transform2D = fallen.bike_transform
	check.call(absf(fallen.get("rotation",0.0))>1.1,"A bicycle wipeout leaves Larry lying on the pavement")
	check.call(fallen_bike.y.length()<0.65 or absf(fallen_bike.get_rotation())>1.0,"The bicycle also falls instead of remaining upright after the wipeout")
	check.call(PoseRig.stage_point(fallen,fallen.hip).distance_to(fallen_bike*Layout.SEAT)>15,"Larry separates visibly from the bicycle during a wipeout")
	var Controller = load("res://city/action_animation.gd")
	var actions = Controller.new()
	actions.request("bike_ride")
	check.call(actions.request("bike_hit"),"Bicycle damage interrupts ordinary riding")
	check.call(actions.request("bike_wipeout"),"A wipeout can interrupt the smaller bicycle hit")
	check.call(not actions.request("bike_hit"),"A small bicycle hit cannot restart a wipeout")
	var hopped := false
	var cheered := false
	for frame in 61:
		var pose: Dictionary = Poses.pose("victory",frame/60.0)
		hopped = hopped or pose.offset.y< -3
		cheered = cheered or pose.front_hand.y<pose.front_shoulder.y-6
	check.call(hopped and cheered,"Victory includes a celebratory hop and raised fist")
	var win_end: Dictionary = Poses.pose("victory",1)
	check.call(win_end.offset.length()<0.01 and absf(win_end.get("rotation",0.0))<0.01 and win_end.left_foot.y< -1 and win_end.right_foot.y< -1,"Victory settles back onto both feet")
	var Dismount = load("res://city/bicycle_dismount.gd")
	var mounted: Dictionary = Dismount.pose(0)
	check.call(PoseRig.stage_point(mounted,mounted.hip).distance_to(first.bike_transform*Layout.SEAT)<0.01,"Bicycle win starts mounted on the saddle")
	var stepped_back := false
	var smallest_knee_angle := PI
	var foot_above_hip := 0.0
	var anchored_error := 0.0
	var support_error := 0.0
	var street_error := -100.0
	for frame in 241:
		var seconds: float = Dismount.DURATION*frame/240.0
		var pose: Dictionary = Dismount.pose(seconds)
		var far: Vector2 = PoseRig.stage_point(pose,pose.left_foot)
		var near: Vector2 = PoseRig.stage_point(pose,pose.right_foot)
		stepped_back = stepped_back or (seconds>1.4 and seconds<2.1 and far.x< -15 and far.y< -3)
		if seconds>=1.03 and seconds<=Dismount.FAR_PLANT:
			foot_above_hip = maxf(foot_above_hip,pose.back_hip.y-pose.left_foot.y)
			var thigh: Vector2 = pose.back_hip-pose.back_knee
			var shin: Vector2 = pose.left_foot+Vector2(0,-1)-pose.back_knee
			smallest_knee_angle = minf(smallest_knee_angle,absf(thigh.angle_to(shin)))
		if seconds>=Dismount.NEAR_PLANT and seconds<=Dismount.FAR_PLANT:
			anchored_error = maxf(anchored_error,near.distance_to(Vector2(3,-2)))
		if seconds>=2.10:
			support_error = maxf(support_error,PoseRig.stage_point(pose,pose.back_hand).distance_to(pose.bike_transform*Dismount.SADDLE_HAND))
		street_error = maxf(street_error,maxf(near.y,far.y)+1.9)
	check.call(stepped_back,"Bicycle win takes a low backward step onto the near pavement")
	check.call(foot_above_hip<0.01,"The dismounting foot stays below the hip instead of kicking through the torso")
	check.call(smallest_knee_angle>deg_to_rad(45),"The dismounting knee keeps a natural bend instead of folding tightly around the hip")
	check.call(anchored_error<0.01,"The first planted foot stays fixed while the other leg swings over")
	check.call(support_error<0.01,"Larry's left hand holds the saddle while he regains his balance and celebrates")
	var right_cheer: Dictionary = Dismount.pose(3.86)
	check.call(right_cheer.front_hand.y<right_cheer.front_shoulder.y-8,"Larry celebrates with his right hand after getting off the bicycle")
	check.call(street_error<0.01,"Dismount feet stay above the street")
	var dismounted: Dictionary = Dismount.pose(Dismount.DURATION)
	check.call(dismounted.bike_dismounted and absf(dismounted.left_foot.y+1.6)<0.01 and absf(dismounted.right_foot.y+1.6)<0.01 and dismounted.bike_seat_weight==0,"Bicycle win finishes off the saddle with both bare feet planted")
	check.call(absf(dismounted.bike_transform.get_rotation())<0.01 and absf(dismounted.bike_wheel_angle-Dismount.pose(1).bike_wheel_angle)<0.01,"The bicycle stays upright with stopped wheels after the dismount")
