extends Node3D
## Shows the things in scripts/models/ one at a time, without building the station around them:
##
##   godot --path . --windowed tools/viewer.tscn
##
## In the editor, open tools/viewer.tscn and press F6. After `--`:
##
##   --model=NAME    Which of MODELS to begin with.
##   --light=NAME    Which of LIGHTS.
##   --shot=FILE     Saves a picture of it, without the panel, and quits.
##   --turn=DEGREES  How far round it the camera is, for the picture.
##   --report=NAME   Takes all pictures in REPORTS for the report in reference/props/NAME, and quits.
##
## Each is made in a workshop of its own, and merged as in the game. A new model needs a line in MODELS.

const LIGHTS := ["studio", "room", "even"]  ## "room" is like the ceiling lights in the game.
const TURN := 30.0    ## Degrees round the thing, and
const PITCH := -18.0  ## how far down you look at it.
const LENS := 35.0

## The pictures of our models in the reports in reference/props/, by the name of the folder. Each is
## the model, how far round it and how far down you look, in degrees, and how much closer you are than when all of it is in
## view. For a close-up, also what you look at, in metres.
const REPORTS := {
	"telephone": {
		"front": ["telephone", 0.0, -20.0, 1.7],
		"above": ["telephone", 0.0, -89.0, 1.45],
		"from-the-right": ["telephone", 38.0, -32.0, 1.6],
		"from-the-left": ["telephone", -42.0, -28.0, 1.6],
		"right-side": ["telephone", 90.0, -6.0, 1.7],
		"back": ["telephone", 155.0, -25.0, 1.6],
		"keys": ["telephone", 0.0, -75.0, 1.9, Vector3(0.033, 0.035, 0.032)],
		"display-idle": ["telephone", 0.0, -75.0, 2.1, Vector3(0.026, 0.040, -0.030)],
		"display-ringing": ["telephone, ringing", 0.0, -75.0, 2.1, Vector3(0.026, 0.040, -0.030)],
		"display-call": ["telephone, off the hook", 0.0, -75.0, 2.1, Vector3(0.026, 0.040, -0.030)],
		"off-the-hook": ["telephone, off the hook", 20.0, -45.0, 1.5, Vector3(0.0, 0.03, 0.01)],
	},
	"printer": {
		"front": ["printer", 0.0, -15.0, 2.0, Vector3(0.0, 0.08, 0.0)],
		"above": ["printer", 0.0, -89.0, 1.9, Vector3(0.0, 0.08, -0.03)],
		"from-the-right": ["printer", 32.0, -28.0, 1.9, Vector3(0.0, 0.07, 0.0)],
		"from-the-left": ["printer", -38.0, -30.0, 1.9, Vector3(0.0, 0.07, 0.0)],
		"right-side": ["printer", 90.0, -6.0, 2.0, Vector3(0.0, 0.07, -0.04)],
		"left-side": ["printer", -90.0, -6.0, 2.0, Vector3(0.0, 0.07, -0.04)],
		"back": ["printer", 180.0, -25.0, 1.8, Vector3(0.0, 0.07, -0.1)],
		"panel": ["printer", 0.0, 5.0, 4.2, Vector3(0.0745, 0.078, 0.18)],
		"printing": ["printer, printing", 25.0, -22.0, 1.5, Vector3(0.0, 0.16, 0.0)],
		"page-ready": ["printer, page ready", 25.0, -22.0, 1.3, Vector3(0.0, 0.20, 0.0)],
		"panel-page-ready": ["printer, page ready", 0.0, 5.0, 4.2, Vector3(0.0745, 0.078, 0.18)],
		"no-power": ["printer, no power", 0.0, 5.0, 4.2, Vector3(0.0745, 0.078, 0.18)],
	},
	"hatchback": {
		"front": ["hatchback", 0.0, -8.0, 2.1, Vector3(0.0, 0.68, 0.0)],
		"from-the-left": ["hatchback", 38.0, -14.0, 1.6, Vector3(0.0, 0.60, 0.0)],
		"from-the-right": ["hatchback", -142.0, -16.0, 1.6, Vector3(0.0, 0.60, 0.0)],
		"left-side": ["hatchback", 90.0, -3.0, 1.55, Vector3(0.0, 0.68, 0.0)],
		"right-side": ["hatchback", -90.0, -3.0, 1.55, Vector3(0.0, 0.68, 0.0)],
		"back": ["hatchback", 180.0, -8.0, 2.1, Vector3(0.0, 0.68, 0.0)],
		"above": ["hatchback", 90.0, -89.0, 1.55, Vector3(0.0, 0.68, 0.0)],
		"nose": ["hatchback", 24.0, -14.0, 4.0, Vector3(0.35, 0.58, 1.8)],
		"dashboard": ["hatchback", 158.0, -24.0, 11.0, Vector3(0.18, 0.80, 0.45)],
		"seats": ["hatchback", 58.0, -30.0, 5.5, Vector3(0.15, 0.72, -0.25)],
		"instruments": ["hatchback", 176.0, -12.0, 22.0, Vector3(0.305, 0.88, 0.45)],
	},
	"terrain_car": {
		"front": ["terrain car", 0.0, -8.0, 1.9, Vector3(0.0, 0.85, 0.0)],
		"from-the-left": ["terrain car", 38.0, -14.0, 1.6, Vector3(0.0, 0.80, 0.0)],
		"from-the-right": ["terrain car", -38.0, -14.0, 1.6, Vector3(0.0, 0.80, 0.0)],
		"from-behind": ["terrain car", 142.0, -14.0, 1.6, Vector3(0.0, 0.80, 0.0)],
		"left-side": ["terrain car", 90.0, -3.0, 1.55, Vector3(0.0, 0.85, 0.0)],
		"right-side": ["terrain car", -90.0, -3.0, 1.55, Vector3(0.0, 0.85, 0.0)],
		"back": ["terrain car", 180.0, -8.0, 1.9, Vector3(0.0, 0.85, 0.0)],
		"above": ["terrain car", 90.0, -89.0, 1.55, Vector3(0.0, 0.85, 0.0)],
		"nose": ["terrain car", 24.0, -14.0, 4.0, Vector3(0.35, 0.75, 1.9)],
		"spare-wheel": ["terrain car", 160.0, -12.0, 4.0, Vector3(-0.05, 0.95, -2.2)],
		"wheel": ["terrain car", 70.0, -8.0, 5.5, Vector3(0.8, 0.50, 1.43)],
		"doors-open": ["terrain car, open", 40.0, -18.0, 1.35, Vector3(0.0, 0.80, 0.0)],
		"back-open": ["terrain car, open", 160.0, -16.0, 1.6, Vector3(0.0, 0.85, -0.8)],
		"dashboard": ["terrain car, open", 196.0, -20.0, 9.5, Vector3(0.10, 1.03, 0.60)],
	},
	"cassette_player": {
		"front": ["cassette player", 0.0, -35.0, 1.6],
		"above": ["cassette player", 0.0, -89.0, 1.6],
		"from-the-right": ["cassette player", 40.0, -30.0, 1.6],
		"from-the-left": ["cassette player", -40.0, -30.0, 1.6],
		"right-side": ["cassette player", 80.0, -10.0, 1.8],
		"back": ["cassette player", 180.0, -30.0, 1.6],
		"lid": ["cassette player", 9.0, -89.0, 3.0, Vector3(-0.072, 0.03, 0.010)],
		"keys": ["cassette player", 99.0, -20.0, 5.0, Vector3(-0.03, 0.02, 0.006)],
		"controls": ["cassette player", 189.0, -25.0, 3.4, Vector3(-0.075, 0.02, -0.045)],
		"lower-end": ["cassette player", 9.0, -12.0, 3.4, Vector3(-0.065, 0.02, 0.065)],
		"headphones": ["cassette player", 50.0, -25.0, 2.4, Vector3(0.10, 0.02, 0.02)],
		"turned-over": ["cassette player, turned over", 0.0, -80.0, 2.6],
	},
	"radio": {
		"front": ["radio", 0.0, -12.0, 2.6, Vector3(0.0, 0.11, 0.0)],
		"above": ["radio", 0.0, -89.0, 3.0, Vector3(0.0, 0.18, 0.0)],
		"from-the-right": ["radio", 35.0, -30.0, 2.5, Vector3(0.0, 0.11, 0.0)],
		"from-the-left": ["radio", -38.0, -30.0, 2.5, Vector3(0.0, 0.11, 0.0)],
		"right-side": ["radio", 90.0, -6.0, 2.6, Vector3(0.0, 0.11, 0.0)],
		"left-side": ["radio", -90.0, -6.0, 2.6, Vector3(0.0, 0.11, 0.0)],
		"back": ["radio", 180.0, -12.0, 2.6, Vector3(0.0, 0.11, 0.0)],
		"scale": ["radio", 0.0, -80.0, 8.0, Vector3(0.018, 0.18, 0.010)],
		"buttons": ["radio", 0.0, -55.0, 7.0, Vector3(-0.01, 0.18, -0.008)],
		"sockets": ["radio", -90.0, -4.0, 6.5, Vector3(-0.135, 0.05, -0.010)],
	},
	"office_chair": {
		"front": ["office chair", 0.0, -10.0, 1.2],
		"above": ["office chair", 0.0, -89.0, 1.4],
		"from-the-left": ["office chair", 38.0, -20.0, 1.2],
		"from-the-right": ["office chair", -38.0, -20.0, 1.2],
		"left-side": ["office chair", 90.0, -6.0, 1.2],
		"right-side": ["office chair", -90.0, -6.0, 1.2],
		"back": ["office chair", 212.0, -14.0, 1.2],
		"left-levers": ["office chair", 70.0, -35.0, 5.5, Vector3(0.24, 0.42, 0.07)],
		"right-lever": ["office chair", -70.0, -25.0, 5.5, Vector3(-0.24, 0.42, 0.04)],
		"under-the-seat": ["office chair", -35.0, 10.0, 3.0, Vector3(0.0, 0.39, 0.02)],
		"foot-support": ["office chair", 20.0, -35.0, 5.0, Vector3(0.0, 0.07, 0.24)],
	},
	"engine_heater": {
		"front": ["engine heater", 0.0, -8.0, 2.2, Vector3(0.0, 1.10, 0.05)],
		"from-the-right": ["engine heater", 42.0, -16.0, 2.2, Vector3(0.0, 1.10, 0.05)],
		"from-the-left": ["engine heater", -42.0, -16.0, 2.2, Vector3(0.0, 1.10, 0.05)],
		"timer": ["engine heater", 0.0, -14.0, 8.0, Vector3(0.0, 1.45, 0.06)],
		"dial": ["engine heater", 0.0, -4.0, 24.0, Vector3(0.0, 1.391, 0.09)],
		"right-side": ["engine heater", 90.0, -4.0, 8.0, Vector3(0.0, 1.43, 0.07)],
		"left-side": ["engine heater", -80.0, -4.0, 8.0, Vector3(0.0, 1.43, 0.07)],
		"above": ["engine heater", 0.0, -62.0, 8.0, Vector3(0.0, 1.45, 0.08)],
		"connector": ["engine heater", 25.0, 25.0, 9.0, Vector3(-0.05, 0.71, 0.04)],
	},
	"fuse_box": {
		"front": ["fuse box", 0.0, -4.0, 2.1, Vector3(0.36, 1.46, 0.08)],
		"above": ["fuse box", 0.0, -60.0, 1.9, Vector3(0.30, 1.40, 0.08)],
		"from-the-right": ["fuse box", 32.0, -14.0, 1.9, Vector3(0.30, 1.46, 0.08)],
		"from-the-left": ["fuse box", -38.0, -14.0, 1.9, Vector3(0.30, 1.46, 0.08)],
		"right-side": ["fuse box", 88.0, -4.0, 1.6, Vector3(0.30, 1.30, 0.08)],
		"left-side": ["fuse box", -90.0, -4.0, 1.6, Vector3(0.30, 1.30, 0.08)],
		"fuses": ["fuse box", 0.0, -8.0, 4.6, Vector3(0.0, 1.62, 0.08)],
		"blown": ["fuse box", -14.0, -10.0, 13.0, Vector3(0.255, 1.61, 0.11)],
		"empty": ["fuse box", 6.0, -8.0, 13.0, Vector3(0.036, 1.495, 0.10)],
		"meter": ["fuse box", 14.0, -8.0, 7.0, Vector3(-0.12, 1.27, 0.12)],
		"meter-face": ["fuse box", 0.0, 0.0, 17.0, Vector3(-0.12, 1.332, 0.12)],
		"lower-end": ["fuse box", 10.0, -12.0, 5.0, Vector3(0.04, 1.22, 0.08)],
		"list": ["fuse box", -14.0, 0.0, 7.5, Vector3(0.645, 1.52, 0.23)],
	},
	"desktop_computer": {
		"computer-front": ["computer", 0.0, -8.0, 1.5],
		"computer-above": ["computer", 0.0, -89.0, 1.25],
		"computer-from-the-right": ["computer", 35.0, -22.0, 1.3],
		"computer-from-the-left": ["computer", -38.0, -22.0, 1.3],
		"computer-lamps": ["computer", 0.0, -8.0, 4.5, Vector3(0.135, 0.045, 0.0)],
		"computer-badge": ["computer", -8.0, -8.0, 4.5, Vector3(-0.14, 0.085, 0.0)],
		"monitor-front": ["monitor", 0.0, -5.0, 1.05],
		"monitor-above": ["monitor", 0.0, -89.0, 0.95],
		"monitor-from-the-right": ["monitor", 35.0, -18.0, 0.95],
		"monitor-from-the-left": ["monitor", -38.0, -18.0, 0.95],
		"monitor-right-side": ["monitor", 90.0, -4.0, 0.95],
		"monitor-lamp-on": ["monitor", 0.0, -5.0, 6.0, Vector3(0.05, 0.09, 0.0)],
		"monitor-lamp-waiting": ["monitor, waiting", 0.0, -5.0, 6.0, Vector3(0.05, 0.09, 0.0)],
		"speaker": ["computer speaker", 30.0, -12.0, 1.7, Vector3(0.0, 0.11, 0.0)],
	},
	"computer_keyboard": {
		"front": ["computer keyboard", 0.0, -40.0, 2.4, Vector3(0.0, 0.02, 0.0)],
		"above": ["computer keyboard", 0.0, -89.0, 2.4, Vector3(0.0, 0.02, 0.0)],
		"from-the-right": ["computer keyboard", 38.0, -30.0, 2.0, Vector3(0.0, 0.02, 0.0)],
		"from-the-left": ["computer keyboard", -38.0, -30.0, 2.0, Vector3(0.0, 0.02, 0.0)],
		"right-side": ["computer keyboard", 90.0, -3.0, 2.7, Vector3(0.0, 0.02, 0.0)],
		"back": ["computer keyboard", 180.0, -20.0, 1.8, Vector3(0.0, 0.02, 0.0)],
		"letters-left": ["computer keyboard", 0.0, -65.0, 5.0, Vector3(-0.145, 0.03, 0.02)],
		"letters-middle": ["computer keyboard", 0.0, -65.0, 5.0, Vector3(0.01, 0.03, 0.02)],
		"letters-right": ["computer keyboard", 0.0, -65.0, 5.0, Vector3(0.155, 0.03, 0.01)],
		"front-of-the-keys": ["computer keyboard", 0.0, -28.0, 6.0, Vector3(-0.08, 0.04, 0.0)],
		"badge": ["computer keyboard", 0.0, -60.0, 9.0, Vector3(-0.17, 0.05, -0.075)],
	},
	"coffee_maker": {
		"front": ["coffee maker", 0.0, -8.0, 1.25],
		"above": ["coffee maker", 0.0, -89.0, 1.25],
		"from-the-right": ["coffee maker", 38.0, -18.0, 1.05],
		"from-the-left": ["coffee maker", -42.0, -18.0, 1.05],
		"right-side": ["coffee maker", 90.0, -8.0, 1.05],
		"left-side": ["coffee maker", -90.0, -8.0, 1.05],
		"back": ["coffee maker", 180.0, -12.0, 1.25],
		"switches": ["coffee maker, brewing", 0.0, -12.0, 4.0, Vector3(-0.06, 0.035, 0.06)],
		"filter": ["coffee maker", 30.0, -35.0, 2.6, Vector3(0.055, 0.29, 0.0)],
		"brewing": ["coffee maker, brewing", 20.0, -14.0, 1.1],
		"done": ["coffee maker, done", 20.0, -14.0, 1.1],
	},
	"water_heater": {
		"front": ["water heater", -24.0, -10.0, 1.05],
		"above": ["water heater", 0.0, -89.0, 1.5],
		"from-the-right": ["water heater", 25.0, -18.0, 1.1],
		"from-the-left": ["water heater", -62.0, -18.0, 1.1],
		"right-side": ["water heater", 90.0, -8.0, 1.05],
		"left-side": ["water heater", -90.0, -8.0, 1.05],
		"back": ["water heater", 180.0, -10.0, 1.05],
		"valves": ["water heater", -30.0, -30.0, 5.5, Vector3(0.0, 1.36, 0.36)],
		"plate": ["water heater", -24.0, -70.0, 8.0, Vector3(-0.05, 1.27, 0.50)],
		"label": ["water heater", -24.0, -8.0, 6.5, Vector3(-0.118, 0.88, 0.625)],
		"cover": ["water heater", -24.0, -14.0, 4.5, Vector3(-0.118, 0.28, 0.625)],
	},
	"receiver_rack": {
		"front": ["receiver rack", 0.0, -4.0, 1.0],
		"from-the-left": ["receiver rack", -35.0, -10.0, 1.0],
		"from-the-right": ["receiver rack", 35.0, -10.0, 1.0],
		"left-side": ["receiver rack", -90.0, -4.0, 1.0],
		"right-side": ["receiver rack", 90.0, -4.0, 1.0],
		"back": ["receiver rack", 160.0, -8.0, 1.0],
		"above": ["receiver rack", 0.0, -65.0, 1.8, Vector3(0.0, 2.0, 0.1)],
		"computer-and-tapes": ["receiver rack", 0.0, -8.0, 5.2, Vector3(0.0, 1.72, 0.3)],
		"patch-bay": ["receiver rack", 14.0, -10.0, 5.2, Vector3(0.0, 1.44, 0.3)],
		"scope": ["receiver rack", 0.0, -6.0, 5.6, Vector3(0.0, 1.28, 0.3)],
		"if-amplifier": ["receiver rack", 0.0, -8.0, 5.2, Vector3(0.0, 1.10, 0.3)],
		"synthesizer": ["receiver rack", 0.0, -8.0, 5.2, Vector3(0.0, 0.89, 0.3)],
		"notch-filter": ["receiver rack", 0.0, -14.0, 5.6, Vector3(0.0, 0.70, 0.3)],
	},
	"washer": {
		"front": ["washing machine", 0.0, -6.0, 1.25],
		"above": ["washing machine", 0.0, -89.0, 1.25],
		"from-the-right": ["washing machine", 35.0, -18.0, 1.1],
		"from-the-left": ["washing machine", -35.0, -18.0, 1.1],
		"right-side": ["washing machine", 90.0, -6.0, 1.2],
		"left-side": ["washing machine", -90.0, -6.0, 1.2],
		"back": ["washing machine", 180.0, -12.0, 1.2],
		"door": ["washing machine", 0.0, -10.0, 2.6, Vector3(0.0, 0.47, 0.58)],
		"panel": ["washing machine", 0.0, -8.0, 3.1, Vector3(0.0, 0.76, 0.58)],
		"buttons": ["washing machine", 0.0, -8.0, 9.0, Vector3(0.03, 0.755, 0.59)],
		"dials": ["washing machine", 0.0, -8.0, 7.5, Vector3(0.18, 0.755, 0.59)],
	},
	"desk_lamp": {
		"front": ["desk lamp", 0.0, -10.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"above": ["desk lamp", 0.0, -89.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"from-the-right": ["desk lamp", 49.0, -12.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"side-of-the-arms": ["desk lamp", -41.0, -6.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"left-side": ["desk lamp", -90.0, -10.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"right-side": ["desk lamp", 90.0, -10.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"back": ["desk lamp", 180.0, -10.0, 1.7, Vector3(0.0, 0.31, 0.0)],
		"shade": ["desk lamp", -30.0, -8.0, 3.6, Vector3(0.22, 0.54, 0.19)],
		"inside-the-shade": ["desk lamp", 49.0, 28.0, 3.6, Vector3(0.25, 0.51, 0.21)],
		"off": ["desk lamp, off", 49.0, 28.0, 3.6, Vector3(0.25, 0.51, 0.21)],
		"foot": ["desk lamp", -41.0, -14.0, 3.8, Vector3(-0.01, 0.09, -0.01)],
		"elbow": ["desk lamp", -41.0, -8.0, 4.2, Vector3(-0.20, 0.42, -0.17)],
		"mark": ["desk lamp", -41.0, -6.0, 14.0, Vector3(0.011, 0.094, 0.010)],
	},
	"service_van": {
		"front": ["van", 0.0, -8.0, 2.0, Vector3(0.0, 1.05, 0.0)],
		"back": ["van", 180.0, -8.0, 2.0, Vector3(0.0, 1.05, 0.0)],
		"from-the-left": ["van", 38.0, -14.0, 1.5, Vector3(0.0, 1.0, 0.0)],
		"from-the-right": ["van", -142.0, -14.0, 1.5, Vector3(0.0, 1.0, 0.0)],
		"left-side": ["van", 90.0, -3.0, 1.45, Vector3(0.0, 1.05, 0.0)],
		"right-side": ["van", -90.0, -3.0, 1.45, Vector3(0.0, 1.05, 0.0)],
		"above": ["van", 90.0, -89.0, 1.4, Vector3(0.0, 1.0, 0.0)],
		"door-open": ["van, door open", -90.0, -14.0, 2.4, Vector3(0.0, 1.05, 0.10)],
		"fuses": ["van, door open", -128.0, -30.0, 6.5, Vector3(0.0, 1.05, 0.62)],
		"hold": ["van, door open", -62.0, -12.0, 4.6, Vector3(0.35, 1.15, -0.55)],
		"load": ["van, door open", 62.0, -12.0, 4.6, Vector3(-0.35, 1.15, -0.55)],
		"cab": ["van", 14.0, -20.0, 4.2, Vector3(0.0, 1.35, 1.5)],
		"nose": ["van", 24.0, -10.0, 3.6, Vector3(0.25, 0.85, 2.2)],
	},
}
const REPORT_SIZE := Vector2i(1200, 800)

## How to make each of them, on a node at the origin.
var MODELS := {
	"basin": func(ws: Workshop, n: Node3D) -> void: Basin.new(ws).build(n),
	"basin shelf": func(ws: Workshop, n: Node3D) -> void: BasinShelf.new(ws).build(n),
	"towel": func(ws: Workshop, n: Node3D) -> void: Towel.new(ws).build(n),
	"shower": func(ws: Workshop, n: Node3D) -> void: Shower.new(ws).build(n),
	"bath mat": func(ws: Workshop, n: Node3D) -> void: BathMat.new(ws).build(n),
	"toilet": func(ws: Workshop, n: Node3D) -> void: Toilet.new(ws).build(n),
	"toilet paper": func(ws: Workshop, n: Node3D) -> void: ToiletPaper.new(ws).build(n),
	"washing machine": func(ws: Workshop, n: Node3D) -> void: Washer.new(ws).build(n),
	"bed": func(ws: Workshop, n: Node3D) -> void: Bed.new(ws).build(n),
	"bed, made": func(ws: Workshop, n: Node3D) -> void: _make_bed(Bed.new(ws), n),
	"night stand": func(ws: Workshop, n: Node3D) -> void: NightStand.new(ws).build(n),
	"rug": func(ws: Workshop, n: Node3D) -> void: Rug.new(ws).build(n),
	"wardrobe": func(ws: Workshop, n: Node3D) -> void: Wardrobe.new(ws).build(n),
	"suitcase": func(ws: Workshop, n: Node3D) -> void: Suitcase.new(ws).build(n),
	"chest of drawers": func(ws: Workshop, n: Node3D) -> void: ChestOfDrawers.new(ws).build(n),
	"runner": func(ws: Workshop, n: Node3D) -> void: Runner.new(ws).build(n),
	"radio": func(ws: Workshop, n: Node3D) -> void: Radio.new(ws).build(n),
	"note by the radio": func(ws: Workshop, n: Node3D) -> void: RadioNote.new(ws).build(n),
	"books": func(ws: Workshop, n: Node3D) -> void: Books.new(ws).build(n),
	"cassette player": func(ws: Workshop, n: Node3D) -> void: CassettePlayer.new(ws).build(n),
	"cassette player, turned over": func(ws: Workshop, n: Node3D) -> void: _turn_over(CassettePlayer.new(ws), n),
	"curtains": func(ws: Workshop, n: Node3D) -> void: Curtains.new(ws).build(n),
	"front door": func(ws: Workshop, n: Node3D) -> void: _hang_door(FrontDoor.new(ws), n, 0.0),
	"front door, open": func(ws: Workshop, n: Node3D) -> void: _hang_door(FrontDoor.new(ws), n, 1.2),
	"notices by the door": func(ws: Workshop, n: Node3D) -> void: DoorNotices.new(ws).build(n),
	"door mat": func(ws: Workshop, n: Node3D) -> void: DoorMat.new(ws).build(n),
	"bench": func(ws: Workshop, n: Node3D) -> void: Bench.new(ws).build(n),
	"coat rail": func(ws: Workshop, n: Node3D) -> void: CoatRail.new(ws).build(n),
	"boot mat": func(ws: Workshop, n: Node3D) -> void: BootMat.new(ws).build(n),
	"lockers": func(ws: Workshop, n: Node3D) -> void: Lockers.new(ws).build(n),
	"hard hat": func(ws: Workshop, n: Node3D) -> void: HardHat.new(ws).build(n),
	"rucksack": func(ws: Workshop, n: Node3D) -> void: Rucksack.new(ws).build(n),
	"mirror": func(ws: Workshop, n: Node3D) -> void: Mirror.new(ws).build(n),
	"shelves of boxes": func(ws: Workshop, n: Node3D) -> void: BoxShelves.new(ws).build(n),
	"rack of charts": func(ws: Workshop, n: Node3D) -> void: ChartRack.new(ws).build(n),
	"rolled chart": func(ws: Workshop, n: Node3D) -> void: RolledChart.new(ws, 0.036, 0.80).build(n),
	"chart cabinet": func(ws: Workshop, n: Node3D) -> void: ChartCabinet.new(ws).build(n),
	"chart cabinet, open": func(ws: Workshop, n: Node3D) -> void: _open_drawer(ChartCabinet.new(ws), n),
	"chart table": func(ws: Workshop, n: Node3D) -> void: ChartTable.new(ws).build(n),
	"garage door": func(ws: Workshop, n: Node3D) -> void: GarageDoor.new(ws).build(n),
	"engine heater": func(ws: Workshop, n: Node3D) -> void: EngineHeater.new(ws).build(n),
	"floor drain": func(ws: Workshop, n: Node3D) -> void: FloorDrain.new(ws).build(n),
	"parking bay": func(ws: Workshop, n: Node3D) -> void: ParkingBay.new(ws).build(n),
	"fuse box": func(ws: Workshop, n: Node3D) -> void: FuseBox.new(ws).build(n),
	"water heater": func(ws: Workshop, n: Node3D) -> void: WaterHeater.new(ws).build(n),
	"bag of grit": func(ws: Workshop, n: Node3D) -> void: Bag.new(ws, Bag.GRIT).build(n),
	"bag of salt": func(ws: Workshop, n: Node3D) -> void: Bag.new(ws, Bag.SALT).build(n),
	"sofa": func(ws: Workshop, n: Node3D) -> void: Sofa.new(ws).build(n),
	"coffee cupboard": func(ws: Workshop, n: Node3D) -> void: CoffeeCupboard.new(ws).build(n),
	"coffee maker": func(ws: Workshop, n: Node3D) -> void: CoffeeMaker.new(ws).build(n),
	"coffee maker, brewing": func(ws: Workshop, n: Node3D) -> void: _brew(CoffeeMaker.new(ws), n, 0.55),
	"coffee maker, done": func(ws: Workshop, n: Node3D) -> void: _brew(CoffeeMaker.new(ws), n, 1.0),
	"coffee tin": func(ws: Workshop, n: Node3D) -> void: CoffeeTin.new(ws).build(n),
	"coffee filters": func(ws: Workshop, n: Node3D) -> void: CoffeeFilters.new(ws).build(n),
	"sugar": func(ws: Workshop, n: Node3D) -> void: SugarBox.new(ws).build(n),
	"mug, banded": func(ws: Workshop, n: Node3D) -> void: Mug.new(ws, Mug.BANDED).build(n),
	"mug, night shift": func(ws: Workshop, n: Node3D) -> void: Mug.new(ws, Mug.NIGHT).build(n),
	"mug, blue": func(ws: Workshop, n: Node3D) -> void: Mug.new(ws, Mug.BLUE).build(n),
	"mug, badge": func(ws: Workshop, n: Node3D) -> void: Mug.new(ws, Mug.BADGE).build(n),
	"coffee ring": func(ws: Workshop, n: Node3D) -> void: CoffeeRing.new(ws).build(n),
	"saucer": func(ws: Workshop, n: Node3D) -> void: Saucer.new(ws).build(n),
	"bookcase": func(ws: Workshop, n: Node3D) -> void: Bookcase.new(ws).build(n),
	"model of the dish": func(ws: Workshop, n: Node3D) -> void: DishModel.new(ws).build(n),
	"coffee stain": func(ws: Workshop, n: Node3D) -> void: CoffeeStain.new(ws).build(n),
	"printout": func(ws: Workshop, n: Node3D) -> void: Printout.new(ws).build(n),
	"manuals": func(ws: Workshop, n: Node3D) -> void: Manuals.new(ws).build(n),
	"notebook": func(ws: Workshop, n: Node3D) -> void: Notebook.new(ws).build(n),
	"floppy disks": func(ws: Workshop, n: Node3D) -> void: Floppies.new(ws).build(n),
	"calculator": func(ws: Workshop, n: Node3D) -> void: Calculator.new(ws).build(n),
	"pen cup": func(ws: Workshop, n: Node3D) -> void: PenCup.new(ws).build(n),
	"pen, capped": func(ws: Workshop, n: Node3D) -> void: Pen.new(ws, Pen.CAPPED, Color("8f3a32")).build(n),
	"pen, click": func(ws: Workshop, n: Node3D) -> void: Pen.new(ws, Pen.CLICK, Color("23262b")).build(n),
	"pencil": func(ws: Workshop, n: Node3D) -> void: Pencil.new(ws, Color("c79a33"), 0.166, true).build(n),
	"eraser": func(ws: Workshop, n: Node3D) -> void: Eraser.new(ws).build(n),
	"paper clip": func(ws: Workshop, n: Node3D) -> void: PaperClip.new(ws).build(n),
	"desk lamp": func(ws: Workshop, n: Node3D) -> void: DeskLamp.new(ws).build(n),
	"desk lamp, off": func(ws: Workshop, n: Node3D) -> void: _put_out(DeskLamp.new(ws), n),
	"cactus": func(ws: Workshop, n: Node3D) -> void: Cactus.new(ws).build(n),
	"computer speaker": func(ws: Workshop, n: Node3D) -> void: ComputerSpeaker.new(ws, true).build(n),
	"monitor": func(ws: Workshop, n: Node3D) -> void: _light_monitor(Monitor.new(ws), n, true),
	"monitor, waiting": func(ws: Workshop, n: Node3D) -> void: _light_monitor(Monitor.new(ws), n, false),
	"computer keyboard": func(ws: Workshop, n: Node3D) -> void: ComputerKeyboard.new(ws).build(n),
	"computer mouse": func(ws: Workshop, n: Node3D) -> void: ComputerMouse.new(ws).build(n),
	"computer": func(ws: Workshop, n: Node3D) -> void: DesktopComputer.new(ws).build(n),
	"telephone": func(ws: Workshop, n: Node3D) -> void: Telephone.new(ws).build(n),
	"telephone, ringing": func(ws: Workshop, n: Node3D) -> void: _ring_phone(Telephone.new(ws), n, "ringing"),
	"telephone, off the hook": func(ws: Workshop, n: Node3D) -> void: _ring_phone(Telephone.new(ws), n, "call"),
	"office chair": func(ws: Workshop, n: Node3D) -> void: OfficeChair.new(ws).build(ws._on(n, Vector3.ZERO, PI)),  # it faces away otherwise
	"receiver rack": func(ws: Workshop, n: Node3D) -> void: ReceiverRack.new(ws).build(n),
	"filing cabinet": func(ws: Workshop, n: Node3D) -> void: FilingCabinet.new(ws).build(n),
	"printer": func(ws: Workshop, n: Node3D) -> void: Printer.new(ws).build(n),
	"printer, printing": func(ws: Workshop, n: Node3D) -> void: _run_printer(Printer.new(ws), n, 0.65),
	"printer, page ready": func(ws: Workshop, n: Node3D) -> void: _run_printer(Printer.new(ws), n, 1.0),
	"printer, no power": func(ws: Workshop, n: Node3D) -> void:
		var printer := Printer.new(ws)
		printer.build(n)
		printer.show_state("off"),
	"wall shelf": func(ws: Workshop, n: Node3D) -> void: WallShelf.new(ws).build(n),
	"binders": func(ws: Workshop, n: Node3D) -> void: Binders.new(ws).build(n),
	"globe": func(ws: Workshop, n: Node3D) -> void: Globe.new(ws).build(n),
	"corkboard": func(ws: Workshop, n: Node3D) -> void: Corkboard.new(ws).build(n),
	"chart spot": func(ws: Workshop, n: Node3D) -> void: ChartSpot.new(ws).build(n),
	"whiteboard": func(ws: Workshop, n: Node3D) -> void: Whiteboard.new(ws).build(n),
	"fire extinguisher": func(ws: Workshop, n: Node3D) -> void: FireExtinguisher.new(ws).build(n),
	"wall clock": func(ws: Workshop, n: Node3D) -> void: WallClock.new(ws).build(n),
	"quiet sign": func(ws: Workshop, n: Node3D) -> void: QuietSign.new(ws).build(n),
	"light switch": func(ws: Workshop, n: Node3D) -> void: LightSwitch.new(ws).build(n),
	"exit sign": func(ws: Workshop, n: Node3D) -> void: ExitSign.new(ws).build(n),
	"desk": func(ws: Workshop, n: Node3D) -> void: Desk.new(ws).build(n),
	"waste bin": func(ws: Workshop, n: Node3D) -> void: WasteBin.new(ws).build(n),
	"power strip": func(ws: Workshop, n: Node3D) -> void: PowerStrip.new(ws).build(n),
	"radiator": func(ws: Workshop, n: Node3D) -> void: Radiator.new(ws).build(n),
	"window": func(ws: Workshop, n: Node3D) -> void: TwinWindow.new(ws).build(n),
	"blinds": func(ws: Workshop, n: Node3D) -> void: Blinds.new(ws).build(n),
	"trunking": func(ws: Workshop, n: Node3D) -> void: Trunking.new(ws).build(n),
	"door": func(ws: Workshop, n: Node3D) -> void: Door.new(ws).build(n, 1.0, "ARCHIVE"),
	"big dish": func(ws: Workshop, n: Node3D) -> void: _tip_dish(RadioTelescope.new(ws, Station.DISH, true), n),
	"small dish": func(ws: Workshop, n: Node3D) -> void: _tip_dish(RadioTelescope.new(ws, Station.SMALL[0], false), n),
	"hatchback": func(ws: Workshop, n: Node3D) -> void: Hatchback.new(ws).build(n),
	"van": func(ws: Workshop, n: Node3D) -> void: ServiceVan.new(ws).build(n),
	"van, door open": func(ws: Workshop, n: Node3D) -> void: _open_van(ServiceVan.new(ws), n),
	"terrain car": func(ws: Workshop, n: Node3D) -> void: TerrainCar.new(ws).build(n),
	"terrain car, open": func(ws: Workshop, n: Node3D) -> void: _open_car(TerrainCar.new(ws), n),
	"gate": func(ws: Workshop, n: Node3D) -> void: WireGate.new(ws).build(n, Grounds.GATE_HALF * 2.0, 0.0),
	"gate lock": func(ws: Workshop, n: Node3D) -> void: GateLock.new(ws).build(n),
	"farm gate": func(ws: Workshop, n: Node3D) -> void: FarmGate.new(ws).build(n, Grounds.BESIDE * 2.0, 0.0),
	"power cabinet": func(ws: Workshop, n: Node3D) -> void: PowerCabinet.new(ws).build(n),
	"power cabinet, open": func(ws: Workshop, n: Node3D) -> void: _open_cabinet(PowerCabinet.new(ws), n),
	"rubber boots": func(ws: Workshop, n: Node3D) -> void: Boots.new(ws, Boots.RUBBER).build(n),
	"leather boots": func(ws: Workshop, n: Node3D) -> void: Boots.new(ws, Boots.LEATHER).build(n),
}

var _workshop: Workshop
var _box: AABB  ## Around the thing, without the shadow painted under it.
var _camera := Camera3D.new()
var _env := Environment.new()
var _rigs := {}  ## The lamps of each of LIGHTS.
var _floor := MeshInstance3D.new()
var _panel := PanelContainer.new()
var _list := ItemList.new()
var _light := OptionButton.new()
var _facts := Label.new()

var _turn := deg_to_rad(TURN)
var _pitch := deg_to_rad(PITCH)
var _away := 2.0
var _target := Vector3.ZERO


func _ready() -> void:
	_build_stage()
	_build_panel()
	var model: String = MODELS.keys()[0]
	var light: String = LIGHTS[0]
	var shot := ""
	var report := ""
	for a in OS.get_cmdline_user_args():
		var value := a.get_slice("=", 1)
		if a.begins_with("--model="):
			model = value
		elif a.begins_with("--light="):
			light = value
		elif a.begins_with("--shot="):
			shot = value
		elif a.begins_with("--report="):
			report = value
		elif a.begins_with("--turn="):
			_turn = deg_to_rad(float(value))
	if not MODELS.has(model) or not light in LIGHTS:
		printerr("There are the models %s and the lights %s." % [", ".join(MODELS.keys()), ", ".join(LIGHTS)])
		get_tree().quit(1)
		return
	_list.select(MODELS.keys().find(model))
	_light.select(LIGHTS.find(light))
	_set_light(LIGHTS.find(light))
	show_model(model)
	if report:
		_shoot_report(report)
	elif shot:
		_shoot(shot)


func show_model(model: String) -> void:
	if _workshop:
		_workshop.queue_free()
	var began := Time.get_ticks_usec()
	_workshop = Workshop.new()
	add_child(_workshop)
	var n := Node3D.new()
	_workshop.add_child(n)
	MODELS[model].call(_workshop, n)
	_workshop._merge()
	_workshop._settle_papers()
	_workshop.warm = true
	var took := (Time.get_ticks_usec() - began) / 1000.0

	var triangles := 0
	var meshes := 0
	_box = AABB()
	var shade := AABB()
	for m: MeshInstance3D in _workshop.find_children("*", "MeshInstance3D", true, false):
		meshes += 1
		triangles += m.mesh.get_faces().size() / 3
		var around := m.global_transform * m.get_aabb()
		if m.material_override == _workshop._blob:
			shade = around
		else:
			_box = _box.merge(around) if _box.has_volume() else around
	if _box == AABB():  # it is only a stain
		_box = shade
	# What hangs on a wall has nothing under it.
	_floor.visible = _box.position.y > -0.01
	_facts.text = "%d triangles\n%d meshes\n%.0f x %.0f x %.0f cm\nmade in %.0f ms" % [triangles, meshes, _box.size.x * 100.0, _box.size.y * 100.0, _box.size.z * 100.0, took]
	print("%s: %s" % [model, _facts.text.replace("\n", ", ")])
	_frame_it()


func _put_out(lamp: DeskLamp, n: Node3D) -> void:
	lamp.build(n)
	for m: StandardMaterial3D in lamp.glows:
		m.emission_energy_multiplier = 0.0
		m.albedo_color = lamp.glows[m]


func _make_bed(bed: Bed, n: Node3D) -> void:
	bed.build(n)
	bed.make(1.0)
	bed.make(1.0)


func _open_drawer(cabinet: ChartCabinet, n: Node3D) -> void:
	cabinet.build(n)
	cabinet.drawers[3].position.z = Charts.DRAWER_OUT


func _hang_door(door: FrontDoor, n: Node3D, open: float) -> void:
	var hung := Node3D.new()
	n.add_child(hung)
	hung.position = FrontDoor.HINGE
	hung.rotation.y = open
	door.build(n, hung)
	door.move_closer(open)


func _open_car(car: TerrainCar, n: Node3D) -> void:
	car.build(n)
	for door: String in TerrainCar.OPEN:
		car.swing(door, 1.0)


func _open_cabinet(cabinet: PowerCabinet, n: Node3D) -> void:
	cabinet.build(n)
	cabinet.swing(Power.OPEN)


func _open_van(van: ServiceVan, n: Node3D) -> void:
	van.build(n)
	var cabinet := PowerCabinet.new(n.get_parent())
	cabinet.build_tray(n)
	cabinet.put_tray(ServiceVanHold.tray_at())
	for door: String in ServiceVan.DOORS:
		van.use(door)
	van.run(ServiceVan.DOOR_SEC)


func _ring_phone(phone: Telephone, n: Node3D, state: String) -> void:
	phone.build(n)
	phone.show_state(state)
	if state == "call":  # you are out of view, up to the left, with the handset
		phone.hold(Transform3D(Basis.IDENTITY, Vector3(-0.1, 0.55, 0.35)), 1.0)


## Less than about half of the page would hang out below: in the game it waits inside the cabinet.
## On its lid, to show the back.
func _turn_over(player: CassettePlayer, n: Node3D) -> void:
	var over := Node3D.new()
	n.add_child(over)
	over.position.y = CassettePlayer.LYING + CassettePlayer.DEEP
	over.rotation.z = PI
	player.build_player(over)


func _brew(maker: CoffeeMaker, n: Node3D, part: float) -> void:
	maker.build(n)
	maker.show_brewed(part)


## With a plain picture, or without one, as when the computer is off.
func _light_monitor(monitor: Monitor, n: Node3D, is_on: bool) -> void:
	monitor.build(n)
	(monitor.resting if is_on else monitor.working).emission_energy_multiplier = 0.0
	var picture := Image.create_empty(1, 1, false, Image.FORMAT_RGB8)
	picture.fill(Color("1d4a45") if is_on else Color.BLACK)
	monitor.glass.set_shader_parameter("tex", ImageTexture.create_from_image(picture))


func _run_printer(printer: Printer, n: Node3D, part: float) -> void:
	printer.build(n)
	printer.feed(part)


func _tip_dish(telescope: RadioTelescope, n: Node3D) -> void:
	telescope.build(n)
	telescope.head.rotation.x = 0.8


## Puts all of it in view.
func _frame_it() -> void:
	_target = _box.get_center()
	_away = _box.size.length() * 0.5 / sin(deg_to_rad(LENS * 0.5)) * 1.05
	# The floor and the shadows reach further for what stands outdoors.
	_floor.scale = Vector3.ONE * maxf(1.0, _box.size.length() / 4.0)
	for sun: DirectionalLight3D in _rigs.studio.get_children():
		sun.directional_shadow_max_distance = maxf(12.0, _away * 2.0)
	_place_camera()


func _place_camera() -> void:
	var way := Basis.from_euler(Vector3(_pitch, _turn, 0))
	_camera.transform = Transform3D(way, _target + way.z * _away)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE) or event.button_mask & MOUSE_BUTTON_MASK_LEFT and event.shift_pressed:
			var per_pixel := 2.0 * _away * tan(deg_to_rad(LENS * 0.5)) / get_viewport().get_visible_rect().size.y
			_target += (_camera.basis.y * event.relative.y - _camera.basis.x * event.relative.x) * per_pixel
		elif event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_turn -= event.relative.x * 0.008
			_pitch = clampf(_pitch - event.relative.y * 0.008, -1.55, 1.55)
		else:
			return
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_zoom(0.92 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 0.92)
	elif event is InputEventMagnifyGesture:
		_zoom(1.0 / event.factor)
	elif event is InputEventPanGesture:
		_zoom(1.0 + event.delta.y * 0.03)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F:
		_turn = deg_to_rad(TURN)
		_pitch = deg_to_rad(PITCH)
		_frame_it()
	else:
		return
	_place_camera()


func _zoom(by: float) -> void:
	_away = clampf(_away * by, 0.05, 200.0)


func _set_light(which: int) -> void:
	for light: String in _rigs:
		_rigs[light].visible = light == LIGHTS[which]
	_env.ambient_light_energy = [0.25, 0.2, 1.0][which]
	_env.ambient_light_color = [Color.WHITE, Color("7f93a0"), Color.WHITE][which]
	_env.background_color = [Color("3b4045"), Color("15181a"), Color("6d7276")][which]


func _build_stage() -> void:
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	var around := WorldEnvironment.new()
	around.environment = _env
	add_child(around)
	for light: String in LIGHTS:
		_rigs[light] = Node3D.new()
		add_child(_rigs[light])
	# A strong lamp from the left, a weak one from the right, and one from behind for the edges. [aim in degrees, energy]
	for q: Array in [[Vector3(-45, -40, 0), 0.5], [Vector3(-15, 60, 0), 0.12], [Vector3(-30, 170, 0), 0.2]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = q[0]
		sun.light_energy = q[1]
		sun.shadow_enabled = q[1] == 0.5
		sun.directional_shadow_max_distance = 12.0
		_rigs.studio.add_child(sun)
	# As in Quarters._batten() and Station._build_lights().
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.3, 0.9)
	lamp.light_color = Color("dce6d2")
	lamp.light_energy = 0.62
	lamp.omni_range = 4.0
	lamp.shadow_enabled = true
	lamp.shadow_blur = 2.0
	lamp.shadow_opacity = 0.65
	_rigs.room.add_child(lamp)

	var ground := PlaneMesh.new()
	ground.size = Vector2(8, 8)
	_floor.mesh = ground
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("63676a")
	_floor.material_override = paint
	add_child(_floor)
	_camera.fov = LENS
	_camera.near = 0.01
	add_child(_camera)
	get_viewport().msaa_3d = Viewport.MSAA_4X


func _build_panel() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(_panel)
	_panel.position = Vector2(12, 12)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_panel.add_child(column)
	_list.custom_minimum_size = Vector2(200, 0)
	_list.auto_height = true
	for model: String in MODELS:
		_list.add_item(model)
	_list.item_selected.connect(func(i: int) -> void: show_model(_list.get_item_text(i)))
	column.add_child(_list)
	for light: String in LIGHTS:
		_light.add_item(light + " light")
	_light.item_selected.connect(_set_light)
	column.add_child(_light)
	column.add_child(_facts)
	var keys := Label.new()
	keys.text = "Drag: turn\nShift or right drag: move\nWheel: zoom\nF: all in view"
	keys.modulate.a = 0.6
	column.add_child(keys)


func _shoot(path: String) -> void:
	_panel.visible = false
	for i in 4:
		await get_tree().process_frame
		# By hand, as macOS doesn't draw a window that is covered.
		RenderingServer.force_draw()
	var error := get_viewport().get_texture().get_image().save_png(path)
	if error:
		printerr("Can't save %s: %s" % [path, error_string(error)])
	get_tree().quit(1 if error else 0)


## In English, and in a view of its own, so the language of the system and the size of the window don't matter.
func _shoot_report(prop: String) -> void:
	if not REPORTS.has(prop):
		printerr("There are the reports %s." % ", ".join(REPORTS.keys()))
		get_tree().quit(1)
		return
	TranslationServer.set_locale("en")
	var view := SubViewport.new()
	view.size = REPORT_SIZE
	view.world_3d = get_viewport().world_3d
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var camera := Camera3D.new()
	camera.fov = LENS
	camera.near = 0.01
	view.add_child(camera)
	camera.make_current()
	var folder := "res://reference/props/%s/" % prop
	DirAccess.make_dir_recursive_absolute(folder)
	# All from as far away as the first model asks for, or a part that moves would change the scale.
	var away := 0.0
	var failed := false
	for picture: String in REPORTS[prop]:
		var shot: Array = REPORTS[prop][picture]
		show_model(shot[0])
		if away == 0.0:
			away = _away
		_turn = deg_to_rad(shot[1])
		_pitch = deg_to_rad(shot[2])
		_away = away / shot[3]
		if shot.size() > 4:
			_target = shot[4]
		_place_camera()
		camera.transform = _camera.transform
		for i in 6:
			await get_tree().process_frame
			RenderingServer.force_draw()
		var error := view.get_texture().get_image().save_png(folder + picture + ".png")
		if error:
			printerr("Can't save %s: %s" % [picture, error_string(error)])
			failed = true
	print("%d pictures in %s" % [REPORTS[prop].size(), folder])
	get_tree().quit(1 if failed else 0)
