class_name Lounge
extends RefCounted
## The back of the control room, where the night shift waits: where the sofa, the coffee, the bookcase and the
## photos are. The things themselves are in models/. The table for charts is in quarters.gd.
##
## What stands on the floor needs a line in FURNITURE in floor_plan.gd.

const SOFA_AT := 2.90      ## The middle of it along the left wall, as z on the map.
const COFFEE_AT := 4.24    ## The cupboard with the coffee machine, on the same wall.
const BOOKS_AT := 3.20     ## The bookcase, on the right wall.

var _st: Station


func _init(station: Station) -> void:
	_st = station


func build() -> void:
	var left: float = FloorPlan.ROOMS.control.position.x
	var right: float = FloorPlan.ROOMS.control.end.x
	var back: float = FloorPlan.ROOMS.control.end.y
	Sofa.new(_st).build(_st._on_wall(Vector3(left, 0, SOFA_AT), PI * 0.5))
	_build_coffee(_st._on_wall(Vector3(left, 0, COFFEE_AT), PI * 0.5))
	Bookcase.new(_st).build(_st._on_wall(Vector3(right, 0, BOOKS_AT), -PI * 0.5))
	var radiator := _st._on_wall(Vector3(-0.03, 0, back), PI)
	radiator.scale.x = 0.85
	Radiator.new(_st).build(radiator)

	Photos.hang(_st, "jupiter", 1.20, _st._mat(Color("26282b"), 0.4), _st._on_wall(Vector3(left, 1.62, SOFA_AT), PI * 0.5))
	var wood := _st._mat(Color("7d5a3a"), 0.5)
	Photos.hang(_st, "m83", 0.54, wood, _st._on_wall(Vector3(1.64, 1.60, back), PI))
	Photos.hang(_st, "m27", 0.54, wood, _st._on_wall(Vector3(0.96, 1.60, back), PI))


## The cupboard with the coffee machine, and what stands around it.
func _build_coffee(n: Node3D) -> void:
	const TOP_AT := CoffeeCupboard.TOP_AT
	CoffeeCupboard.new(_st).build(n)
	_st.coffee = CoffeeMaker.new(_st)
	_st.coffee.build(_st._on(n, Vector3(0.158, TOP_AT, 0.170), 0.05))

	# Its cable, to a socket on the wall.
	var black := _st._mat(Station.BLACK, 0.4)
	_st._socket(Vector3(-0.10, 1.06, 0.0), n)
	_st._mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), black, Vector3(-0.10, 1.06, 0.010), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.tube([Vector3(-0.10, 1.05, 0.024), Vector3(-0.096, 1.02, 0.028), Vector3(-0.070, 0.95, 0.028), Vector3(-0.040, 0.885, 0.030), Vector3(-0.030, TOP_AT + 0.004, 0.060),
		Vector3(-0.036, TOP_AT + 0.004, 0.130), Vector3(-0.026, TOP_AT + 0.020, 0.170), Vector3(0.006, TOP_AT + 0.030, 0.178)], 0.0035, 5), _st._mat(Station.BLACK, 0.6), Vector3.ZERO, n)

	CoffeeTin.new(_st).build(_st._on(n, Vector3(-0.272, TOP_AT, 0.090)))
	CoffeeFilters.new(_st).build(_st._on(n, Vector3(-0.157, TOP_AT, 0.046), 0.03))
	SugarBox.new(_st).build(_st._on(n, Vector3(-0.158, TOP_AT, 0.150), -0.10))

	# Three mugs, no two alike, and the ring that one of them left.
	Mug.new(_st, Mug.BANDED).build(_st._on(n, Vector3(-0.274, TOP_AT, 0.228), 2.5))
	Mug.new(_st, Mug.NIGHT).build(_st._on(n, Vector3(-0.168, TOP_AT, 0.290), -0.35))
	Mug.new(_st, Mug.BLUE).build(_st._on(n, Vector3(-0.040, TOP_AT, 0.340), 0.5))
	CoffeeRing.new(_st).build(_st._on(n, Vector3(-0.262, TOP_AT, 0.350)))
	Saucer.new(_st).build(_st._on(n, Vector3(0.100, TOP_AT, 0.352)))
