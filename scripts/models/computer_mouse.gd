class_name ComputerMouse
extends RefCounted
## The mouse of the computer on its mat, with the cord that goes back along the desk. The middle of the mat is at n.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	# The mat: cloth on a slab of dark rubber, so its edge shows two layers.
	_ws._mesh(Shapes.loft([[0.2300, 0.200, 0.010, 0.0034], [0.2310, 0.201, 0.010, 0.0028], [0.2310, 0.201, 0.010, 0.0004]], true, false),
		_ws._mat(Color("1f2226")), Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.2285, 0.1985, 0.0095, 0.0054], [0.2295, 0.1995, 0.010, 0.0048], [0.2295, 0.1995, 0.010, 0.0034]], true, false),
		_ws._grained(Color("2c4a66"), "carpet", 5.0), Vector3.ZERO, n).rotation.x = -PI * 0.5
	var mouse := Node3D.new()
	n.add_child(mouse)
	mouse.position = Vector3(-0.01, 0.0056, 0.01)
	mouse.rotation.y = -0.15
	var beige := _ws._mat(Workshop.BEIGE, 0.5)
	var seam := _ws._mat(Color("6d6552"))
	# The base is a shade darker, with a groove where the two halves of the shell meet.
	_ws._mesh(Shapes.loft([[0.0585, 0.1045, 0.024, 0.0115], [0.0590, 0.105, 0.024, 0.0095], [0.0575, 0.1035, 0.024, 0.0]], false, false),
		_ws._mat(Workshop.BEIGE_DARK, 0.5), Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.0575, 0.1035, 0.024, 0.0125], [0.0575, 0.1035, 0.024, 0.0105]], false, false), seam, Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.0300, 0.070, 0.012, 0.0355, -0.003], [0.0420, 0.084, 0.017, 0.0348, -0.002], [0.0510, 0.094, 0.021, 0.0320, -0.001],
		[0.0565, 0.101, 0.0235, 0.0265], [0.0595, 0.105, 0.0245, 0.0190], [0.0600, 0.106, 0.0245, 0.0122]], true, true, true),
		beige, Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	# The gaps around the buttons follow the shell down over its front and sides.
	_ws._mesh(Shapes.tube([Vector3(0, 0.0353, -0.005), Vector3(0, 0.0353, -0.031), Vector3(0, 0.0345, -0.040), Vector3(0, 0.0318, -0.0460), Vector3(0, 0.0265, -0.0505),
		Vector3(0, 0.0190, -0.0525), Vector3(0, 0.0130, -0.0530)], 0.0007, 2, 4), seam, Vector3.ZERO, mouse)
	_ws._mesh(Shapes.tube([Vector3(-0.0298, 0.0190, -0.005), Vector3(-0.0283, 0.0265, -0.005), Vector3(-0.0255, 0.0320, -0.005), Vector3(-0.0210, 0.0346, -0.005), Vector3(-0.0150, 0.0353, -0.005),
		Vector3(0.0150, 0.0353, -0.005), Vector3(0.0210, 0.0346, -0.005), Vector3(0.0255, 0.0320, -0.005), Vector3(0.0283, 0.0265, -0.005), Vector3(0.0298, 0.0190, -0.005)], 0.0007, 2, 4),
		seam, Vector3.ZERO, mouse)
	# The cord leaves through a ribbed sleeve, which keeps it from breaking.
	var sleeve := []
	for i in 5:
		sleeve.append_array([[0.0040 - i * 0.0003, i * 0.0032], [0.0040 - i * 0.0003, i * 0.0032 + 0.0022], [0.0030 - i * 0.0002, i * 0.0032 + 0.0024], [0.0030 - i * 0.0002, i * 0.0032 + 0.0032]])
	_ws._mesh(Shapes.turned(sleeve, 12), _ws._mat(Workshop.BEIGE_DARK, 0.5), Vector3(0, 0.0115, -0.0515), mouse).rotation.x = -PI * 0.5
	var exit := mouse.transform * Vector3(0, 0.0115, -0.062)
	_ws._mesh(Shapes.tube([exit, mouse.transform * Vector3(0, 0.0100, -0.075), Vector3(0.012, 0.0092, -0.085), Vector3(0.004, 0.0052, -0.125), Vector3(-0.06, 0.003, -0.18),
		Vector3(-0.06, 0.003, -0.46), Vector3(-0.22, 0.003, -0.77)], 0.0026, 8, 8), _ws._mat(Workshop.BEIGE_DARK, 0.5), Vector3.ZERO, n)
	_ws._quad(Vector2(0.11, 0.15), Vector3(-0.01, 0.0064, 0.01), _ws._blob, n).rotation.x = -PI * 0.5
	_ws._quad(Vector2(0.27, 0.24), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5
