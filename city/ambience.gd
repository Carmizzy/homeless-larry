extends AudioStreamPlayer

func _ready() -> void:
	var rate := 11025
	var sample_count := rate*4
	var samples := PackedByteArray()
	samples.resize(sample_count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1908
	var filtered := 0.0
	for i in sample_count:
		var noise := rng.randf_range(-1,1)
		filtered = filtered*0.84+noise*0.16
		var rain := noise*0.19+filtered*0.65
		var low := sin(float(i)/rate*TAU*55)*0.035
		var value := clampf((rain+low)*0.55,-1,1)
		var encoded := int(value*32767)&0xffff
		samples[i*2] = encoded&255
		samples[i*2+1] = (encoded>>8)&255
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = rate
	wave.stereo = false
	wave.data = samples
	wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wave.loop_begin = 0
	wave.loop_end = sample_count
	stream = wave
	volume_db = -21
	play()

func set_muted(value: bool) -> void:
	volume_db = -80 if value else -21

func _exit_tree() -> void:
	stop()
	stream = null
