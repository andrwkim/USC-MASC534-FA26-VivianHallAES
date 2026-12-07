extends RefCounted
## The seven scope checkpoints add interpretation and independent checks to the
## case's main equations. No measured material-specific constants are inferred here.
const Diagnosis=preload("res://scripts/diagnosis_rules.gd")

static func number(a: Dictionary,key: String) -> float:
	var value=str(a.get(key,""))
	return value.to_float() if value.is_valid_float() else NAN

static func counting_snr(signal_rate: float,background: float,dwell: float,estimated_background: bool=false) -> float:
	# Independent equal-dwell subtraction: var[(S+B)-B_est]=S+2B.
	# This is not a general off-peak interpolation/background-fitting model.
	var variance=(signal_rate+(2.0 if estimated_background else 1.0)*background)*dwell
	return signal_rate*dwell/sqrt(variance) if variance>0.0 else 0.0

static func target_dwell(signal_rate: float,background: float,target: float,estimated_background: bool=false) -> float:
	return target*target*(signal_rate+(2.0 if estimated_background else 1.0)*background)/(signal_rate*signal_rate)

static func uniform_angle_prediction(normal_ratio: float,angle: float) -> float:
	# SAME EAL and a normal-emission baseline, so thickness cancels.
	return pow(normal_ratio,1.0/cos(deg_to_rad(angle)))

static func validate(floor_number: int,a: Dictionary,question: int = 0) -> Dictionary:
	var message=""
	match floor_number:
		7:
			if question in [0,5] and a.get("scope_event")!="photoemission": message="Distinguish direct photoemission from Auger relaxation. An XPS spectrum can contain both kinds of lines."
		6:
			if question in [0,4] and a.get("scope_depth")!="cumulative": message="D95 describes a cumulative contribution, with a small fraction arriving from deeper material."
			if question in [0,5] and a.get("scope_roughness")!="revisit": message="A rough surface challenges a single local-normal geometry."
		5:
			var residual=1018.4-(1.012*1000.0+6.0)
			if question in [0,1] and (not is_finite(number(a,"scope_holdout")) or abs(number(a,"scope_holdout")-residual)>0.01 or a.get("scope_calibration")!="check_only"): message="Use displayed minus predicted energy for the holdout. Apply the declared tolerance without reusing the same point as training and independent evidence."
		4:
			var dwell=target_dwell(20.0,80.0,5.0,true)
			if question in [0,4] and (not is_finite(number(a,"scope_background_dwell")) or abs(number(a,"scope_background_dwell")-dwell)>0.02): message="The independent equal-dwell background adds variance: S+2B. Give dwell per acquisition."
			if question in [0,5] and a.get("scope_detection")!="conditional": message="Limit the SNR conclusion to the stated counting model."
		3:
			if question in [0,5] and a.get("scope_identifiability")!="conditional": message="A supported reconstruction is conditional on the tested geometries and transport assumptions; it is not a unique morphology or lattice solution."
		2:
			return Diagnosis.scope_check(a,question)
		1:
			if question in [0,3] and (a.get("scope_structure")!="TEM_diffraction" or a.get("scope_preparation")!="limited_section"): message="Choose imaging plus diffraction for the local cross-section/crystallinity task and include preparation and representative-sampling limits."
	return {"ok":message.is_empty(),"message":message,"updates":{}}
