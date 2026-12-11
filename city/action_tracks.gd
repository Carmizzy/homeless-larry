extends RefCounted

const K = preload("res://city/pose_keys.gd")

static func frames(name: String) -> Array:
	match name:
		"jab_1":
			return [K.key(0),K.key(0.18,{"body_y":0.8,"lean":-1.2,"front_hand":Vector2(6,-30),"back_hand":Vector2(-4,-28)}),
				K.key(0.40,{"lean":2.0,"front_hand":Vector2(24,-36),"back_hand":Vector2(-1,-29),"head_offset":Vector2(0.6,0),"secondary":-0.7}),
				K.key(0.50,{"lean":1.6,"front_hand":Vector2(23.5,-36),"back_hand":Vector2(-1,-29),"secondary":0.3}),
				K.key(0.77,{"front_hand":Vector2(7,-30),"back_hand":Vector2(-3,-29),"secondary":0.5}),K.key(1)]
		"jab_2":
			return [K.key(0,{"front_hand":Vector2(7,-30),"back_hand":Vector2(-3,-29),"secondary":0.5}),
				K.key(0.18,{"lean":-0.8,"front_hand":Vector2(7,-30),"back_hand":Vector2(-4,-29)}),
				K.key(0.39,{"lean":3.0,"shoulder_turn":8.0,"back_hand":Vector2(24.2,-36),"front_hand":Vector2(9,-30),"secondary":-0.9}),
				K.key(0.49,{"lean":2.5,"shoulder_turn":8.0,"back_hand":Vector2(23.5,-36),"front_hand":Vector2(9,-30)}),
				K.key(0.74,{"front_hand":Vector2(7,-30),"back_hand":Vector2(-3,-29),"secondary":0.7}),K.key(1)]
		"kick":
			return [K.key(0),K.key(0.22,{"body_y":2,"lean":-1,"pelvis_shift":3,"torso_angle":-0.12,"right_foot":Vector2(7,-13),"front_hand":Vector2(7,-30),"back_hand":Vector2(-6,-28)}),
				K.key(0.34,{"body_y":1,"lean":-1,"pelvis_shift":5,"torso_angle":-0.20,"right_foot":Vector2(10,-22),"front_hand":Vector2(7,-30),"back_hand":Vector2(-6,-28)}),
				K.key(0.42,{"body_y":1.25,"lean":-1,"pelvis_shift":7,"torso_angle":-0.28,"right_foot":Vector2(26,-21),"front_hand":Vector2(5,-30),"back_hand":Vector2(-6,-28),"secondary":0.8}),
				K.key(0.55,{"body_y":1.25,"lean":-1,"pelvis_shift":6,"torso_angle":-0.24,"right_foot":Vector2(24,-20),"front_hand":Vector2(5,-30),"back_hand":Vector2(-6,-28)}),
				K.key(0.73,{"body_y":2,"lean":-0.5,"pelvis_shift":3,"torso_angle":-0.1,"right_foot":Vector2(8,-12),"front_hand":Vector2(7,-30)}),K.key(1)]
		"dodge_roll":
			var tuck := {"body_y":14,"torso_angle":1.0,"pelvis_shift":-2,"left_foot":Vector2(-3,-17),"right_foot":Vector2(6,-12),"front_hand":Vector2(8,-18),"back_hand":Vector2(2,-16),"head_offset":Vector2(0,1),"secondary":-0.7}
			return [K.key(0),K.key(0.15,{"body_y":11,"torso_angle":0.45,"pelvis_shift":-3,"front_hand":Vector2(8,-10),"back_hand":Vector2(-4,-14)}),
				K.key(0.27,tuck),K.key(0.72,tuck),
				K.key(0.84,{"body_y":12,"torso_angle":0.35,"pelvis_shift":-4,"left_foot":Vector2(-5,-5),"right_foot":Vector2(3,-2),"front_hand":Vector2(7,-9),"back_hand":Vector2(-4,-13),"secondary":0.9}),K.key(1)]
		"crouch":
			var low := {"body_y":13,"torso_angle":0.4,"pelvis_shift":-6,"front_hand":Vector2(8,-6),"back_hand":Vector2(-3,-9),"head_offset":Vector2(0,0.3)}
			return [K.key(0),K.key(0.26,low),K.key(0.74,low),K.key(1)]
		"jump":
			return [K.key(0),K.key(0.13,{"body_y":8,"pelvis_shift":-3,"torso_angle":0.18,"front_hand":Vector2(8,-15),"back_hand":Vector2(-6,-17)}),
				K.key(0.24,{"body_y":-0.5,"torso_angle":0.06,"left_foot":Vector2(-4,-10),"right_foot":Vector2(5,-8),"front_hand":Vector2(9,-44),"back_hand":Vector2(-7,-43),"secondary":-0.8}),
				K.key(0.48,{"torso_angle":0.1,"left_foot":Vector2(-5,-13),"right_foot":Vector2(5,-10),"front_hand":Vector2(10,-43),"back_hand":Vector2(-8,-40),"secondary":0.6}),
				K.key(0.73,{"left_foot":Vector2(-4,-3),"right_foot":Vector2(4,-2),"front_hand":Vector2(10,-28),"back_hand":Vector2(-7,-28)}),
				K.key(0.84,{"body_y":10,"pelvis_shift":-3,"torso_angle":0.2,"front_hand":Vector2(8,-12),"back_hand":Vector2(-5,-15),"secondary":0.9}),K.key(1)]
		"land":
			return [K.key(0,{"offset":Vector2(0,-5),"front_hand":Vector2(10,-28),"back_hand":Vector2(-7,-28)}),
				K.key(0.09,{"body_y":2,"front_hand":Vector2(9,-23),"back_hand":Vector2(-6,-24)}),
				K.key(0.22,{"body_y":11,"lean":1,"pelvis_shift":-3,"torso_angle":0.25,"front_hand":Vector2(8,-10),"back_hand":Vector2(-4,-13),"secondary":0.3}),
				K.key(0.43,{"body_y":5,"pelvis_shift":-1,"torso_angle":0.12,"front_hand":Vector2(8,-15),"back_hand":Vector2(-5,-17),"secondary":1.2}),
				K.key(0.72,{"body_y":-0.4,"secondary":-0.5}),K.key(1)]
		"take_hit":
			return [K.key(0),K.key(0.08,{"head_offset":Vector2(-2,-0.8),"front_hand":Vector2(8,-32),"back_hand":Vector2(-6,-30),"secondary":-0.5}),
				K.key(0.21,{"offset":Vector2(-4,0),"lean":-1,"pelvis_shift":-1,"torso_angle":-0.16,"front_hand":Vector2(8,-34),"back_hand":Vector2(-5,-32),"head_offset":Vector2(-1,0),"blink":true,"secondary":1.0}),
				K.key(0.48,{"offset":Vector2(-3,0),"body_y":3,"torso_angle":0.06,"front_hand":Vector2(8,-28),"back_hand":Vector2(-5,-27),"secondary":-0.6}),
				K.key(0.70,{"offset":Vector2(-1,0),"left_foot":Vector2(-6,-4),"front_hand":Vector2(8,-25),"back_hand":Vector2(-5,-25)}),K.key(1)]
		"knockdown":
			return [K.key(0),K.key(0.09,{"offset":Vector2(-5,-3),"rotation":-0.4,"front_hand":Vector2(10,-36),"back_hand":Vector2(-7,-34),"left_foot":Vector2(-4,-7)}),
				K.key(0.23,{"offset":Vector2(-9,-12),"rotation":-1.48,"front_hand":Vector2(9,-24),"back_hand":Vector2(-5,-22),"right_foot":Vector2(5,-7),"secondary":1.0,"blink":true}),
				K.key(0.31,{"offset":Vector2(-9,-12),"rotation":-1.55,"front_hand":Vector2(8,-23),"back_hand":Vector2(-5,-22),"right_foot":Vector2(5,-6),"blink":true}),
				K.key(0.53,{"offset":Vector2(-9,-12),"rotation":-1.55,"front_hand":Vector2(8,-23),"back_hand":Vector2(-5,-22),"right_foot":Vector2(5,-6),"blink":true}),
				K.key(0.67,{"offset":Vector2(-4,0),"rotation":-0.25,"body_y":13,"pelvis_shift":-5,"torso_angle":1.0,"front_hand":Vector2(10,-2),"back_hand":Vector2(-2,-10),"right_foot":Vector2(5,-7)}),
				K.key(0.78,{"offset":Vector2(-3,0),"body_y":12,"pelvis_shift":-4,"torso_angle":0.8,"front_hand":Vector2(10,-2),"back_hand":Vector2(-4,-12),"right_foot":Vector2(5,-2)}),
				K.key(0.90,{"body_y":6,"pelvis_shift":-2,"torso_angle":0.2,"front_hand":Vector2(8,-15),"back_hand":Vector2(-5,-16),"secondary":-0.5}),K.key(1)]
		"arrest":
			return [K.key(0),K.key(0.13,{"lean":-0.6,"front_hand":Vector2(12,-35),"back_hand":Vector2(-8,-34),"head_offset":Vector2(-0.5,0)}),
				K.key(0.29,{"front_hand":Vector2(12,-47),"back_hand":Vector2(-10.7,-45.5),"secondary":0.5}),
				K.key(0.43,{"front_hand":Vector2(12,-47),"back_hand":Vector2(-10.7,-45.5)}),
				K.key(0.51,{"front_hand":Vector2(15,-36),"back_hand":Vector2(-15,-36),"head_offset":Vector2(0.2,0.5),"torso_angle":0.04}),
				K.key(0.60,{"front_hand":Vector2(-5,-22),"back_hand":Vector2(-7,-22),"head_offset":Vector2(0.4,1),"torso_angle":0.08}),
				K.key(0.69,{"front_hand":Vector2(-5,-22),"back_hand":Vector2(-7,-22),"head_offset":Vector2(0.4,1),"torso_angle":0.08}),
				K.key(1,{"offset":Vector2(37,0),"front_hand":Vector2(-5,-22),"back_hand":Vector2(-7,-22),"head_offset":Vector2(0.4,1),"torso_angle":0.08,"flow":true})]
	return []
