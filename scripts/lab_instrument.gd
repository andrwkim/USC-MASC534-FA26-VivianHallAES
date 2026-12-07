extends RefCounted
## Small bench-top teaching models. The bench sets the collision footprint.
const Decor = preload("res://scripts/night_atmosphere.gd")
const STEEL = "96a6a6"
const BASE = "314348"
const COPPER = "bd8567"
const PAPER = "ede5ce"

static func block(root: Node3D, label: String, pos: Vector3, size: Vector3, color: String) -> void:
	Decor.box(root,label,pos,size,Decor.material(color))

static func cylinder(root: Node3D, label: String, pos: Vector3, radius: float, height: float, color: String, tilt := 0.0) -> MeshInstance3D:
	var part = MeshInstance3D.new()
	part.name = label
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	part.mesh = mesh
	part.material_override = Decor.material(color)
	part.position = pos
	part.rotation.z = tilt
	root.add_child(part)
	return part

static func build(root: Node3D, floor_number: int) -> void:
	block(root,"InstrumentBase",Vector3(0,.045,0),Vector3(1.58,.09,.80),BASE)
	match floor_number:
		7: # Cutaway teaching stand with source column and target.
			block(root,"ColumnSupport",Vector3(-.32,.53,-.20),Vector3(.12,.94,.12),STEEL)
			block(root,"ColumnArm",Vector3(0,.99,-.20),Vector3(.74,.08,.14),STEEL)
			cylinder(root,"ElectronGun",Vector3(.26,.79,-.16),.14,.38,BASE)
			cylinder(root,"TargetHolder",Vector3(.26,.21,-.16),.22,.20,STEEL)
			cylinder(root,"Witness",Vector3(.26,.32,-.16),.11,.023,COPPER)
		6: # Tilt stage and analyzer snout on a common optical base.
			cylinder(root,"RotationBase",Vector3(-.10,.21,0),.30,.23,STEEL)
			var stage = cylinder(root,"TiltStage",Vector3(-.10,.38,0),.24,.07,COPPER)
			stage.rotation.z = deg_to_rad(35)
			cylinder(root,"AnalyzerTube",Vector3(.37,.73,0),.12,.62,STEEL,-.68)
			cylinder(root,"AnalyzerFlange",Vector3(.55,.96,0),.19,.08,BASE,-.68)
		5: # Analyzer housing, sample inlet and front-panel gain controls.
			block(root,"AnalyzerHousing",Vector3(0,.44,-.03),Vector3(.94,.70,.58),STEEL)
			cylinder(root,"SampleInlet",Vector3(-.58,.49,-.04),.15,.34,BASE,PI/2)
			block(root,"EnergyDisplay",Vector3(0,.56,.27),Vector3(.66,.18,.026),"598d89")
			for x in [-.25,0,.25]:
				var dial = cylinder(root,"Selector",Vector3(x,.29,.29),.055,.06,BASE)
				dial.rotation.x = PI/2
		4: # Scanning column over a patterned target mounted on an XY stage.
			block(root,"ColumnYoke",Vector3(0,.60,-.28),Vector3(.18,1.03,.14),STEEL)
			block(root,"BeamArm",Vector3(0,1.1,-.10),Vector3(.24,.12,.44),BASE)
			cylinder(root,"Probe",Vector3(0,.86,.06),.095,.38,STEEL)
			block(root,"XYStage",Vector3(0,.24,.06),Vector3(.82,.19,.50),STEEL)
			for i in range(5):
				block(root,"Stripe",Vector3((i-2)*.13,.342,.06),Vector3(.055,.012,.32),COPPER)
		3: # Two illustrative cross-sections used to compare coverage models.
			for side in [-1,1]:
				block(root,"CopperSubstrate",Vector3(side*.4,.21,0),Vector3(.66,.23,.55),COPPER)
			block(root,"ContinuousFilm",Vector3(-.4,.35,0),Vector3(.66,.05,.55),BASE)
			for x in [.19,.45,.63]:
				block(root,"FilmIsland",Vector3(x,.39,0),Vector3(.11,.13,.55),BASE)
		2: # Four probe contacts and separate treated/control coupon carriers.
			for x in [-.40,.40]:
				block(root,"CouponCarrier",Vector3(x,.17,0),Vector3(.61,.16,.52),STEEL)
				block(root,"ContactPad",Vector3(x,.26,0),Vector3(.48,.02,.35),COPPER)
			block(root,"ProbeBridge",Vector3(-.40,.59,-.10),Vector3(.67,.12,.20),BASE)
			for i in range(4):
				cylinder(root,"ProbePin",Vector3(-.61+i*.14,.41,-.08),.018,.24,STEEL)
		1: # Optical inspection stand and an adjacent witness stage.
			block(root,"Stand",Vector3(-.34,.55,-.20),Vector3(.13,.94,.14),STEEL)
			block(root,"HeadArm",Vector3(-.10,.95,-.16),Vector3(.61,.12,.20),BASE)
			cylinder(root,"Objective",Vector3(.12,.76,-.15),.11,.32,STEEL)
			cylinder(root,"Turntable",Vector3(.12,.23,-.15),.24,.20,STEEL)
			block(root,"WitnessSlide",Vector3(.14,.34,-.13),Vector3(.32,.02,.16),COPPER)

static func record_object(parent: Node3D, kind: String) -> void:
	# Each collectible has a visible artifact, even when the notebook has a copy.
	match kind:
		"sample_tray":
			block(parent,"Tray",Vector3(0,.025,0),Vector3(.56,.05,.40),BASE)
			cylinder(parent,"Coupon",Vector3(-.12,.06,0),.1,.02,COPPER)
			block(parent,"IDTag",Vector3(.12,.055,0),Vector3(.19,.01,.23),PAPER)
		"notebook","folder":
			block(parent,"Cover",Vector3(0,.035,0),Vector3(.52,.07,.35),"946841")
			block(parent,"Pages",Vector3(0,.075,0),Vector3(.48,.025,.31),PAPER)
			block(parent,"Spine",Vector3(-.19,.09,0),Vector3(.035,.025,.35),BASE)
		_:
			block(parent,"Back",Vector3(0,.015,0),Vector3(.51,.03,.34),"6f8180")
			block(parent,"Sheet",Vector3(0,.033,0),Vector3(.47,.008,.30),PAPER)
			block(parent,"Clip",Vector3(0,.043,-.13),Vector3(.15,.012,.045),STEEL)
			for i in range(3):
				block(parent,"Ink",Vector3(0,.040,-.05+i*.052),Vector3(.33,.003,.008),BASE)
