extends Timer
var rng = RandomNumberGenerator.new()

func Start_Rand_Delay(minVal:float, maxVal:float):
	var delay = rng.randf_range(max(minVal, 0), maxVal)
	start(delay)
