extends RefCounted
## All scientific answer checks live here; the engine only presents the case.
## Read data/case.json to change prompts, evidence, hints and input fields.
## Values are synthetic. Rounding tolerances are not experimental error bars.

const Diagnosis = preload("res://scripts/diagnosis_rules.gd")
const Scope = preload("res://scripts/scope_rules.gd")

const Precision = preload("res://scripts/answer_precision.gd")

const COVERED = [0, 1, 3, 6, 7, 8]

static func atten(t: float, length: float, angle: float) -> float:
	return exp(-t / (length * cos(deg_to_rad(angle))))

static func ratio(f: float, t: float, length: float, angle: float) -> float:
	return 1.0 - f + f * atten(t, length, angle)

static func baseline() -> float:
	return ratio(0.7, 2.4, 1.6, 0.0)

static func uniform_d() -> float:
	return -1.6 * log(baseline())

static func erf_approx(x: float) -> float:
	# Abramowitz-Stegun approximation, enough precision for the stripe exercise.
	var q = 1.0 / (1.0 + 0.3275911 * abs(x))
	return sign(x) * (1.0 - (((((1.061405429*q - 1.453152027)*q) + 1.421413741)*q - 0.284496736)*q + 0.254829592)*q*exp(-x*x))

static func stripe(x: float, fwhm: float) -> float:
	var denominator = fwhm / (2.0 * sqrt(log(2.0)))
	return 0.5 * (erf_approx((x+25.0)/denominator) - erf_approx((x-25.0)/denominator))

static func fresh() -> Dictionary:
	return {"version":4, "contamination_workup":{}, "diagnosis":{}, "scope_checks":{}, "floor":7, "lowest":7, "completed":{}, "inspected":{},
		"notes":[], "attempts":{}, "hints":{}, "scans":[], "fit":{}, "calibration":{},
		"validation":{}, "map_acquired":false, "map_probe":0.0, "coverage":0.0,
		"report_ready":false, "escaped":false}

static func fail(message: String) -> Dictionary:
	return {"ok":false, "message":message, "updates":{}}

static func num(answers: Dictionary, key: String) -> float:
	var text = str(answers.get(key, "")).strip_edges()
	return text.to_float() if text.is_valid_float() else NAN

static func checked(a: Dictionary, key: String) -> bool:
	return a.get(key, false) == true

static func acquire(s: Dictionary, length: float, angle: float) -> Dictionary:
	if not is_finite(angle) or not length in [0.75, 1.6] or angle < 0.0 or angle > 60.0:
		return fail("Choose one supplied EAL and an angle from 0 to 60 degrees.")
	if length == 1.6 and angle == 0.0:
		return fail("That repeats the initial measurement; choose an independent setting.")
	for scan in s.scans:
		if scan.length == length and scan.angle == angle:
			return fail("That setting already exists. Repeated readings do not fill independent slots.")
	if s.scans.size() >= 2:
		return fail("Both slots are full. Reset just the acquisition plan to choose again.")
	s.scans.append({"length":length, "angle":angle, "ratio":ratio(0.7, 2.4, length, angle)})
	return {"ok":true, "message":"Measurement acquired. Check it against both stated models."}

static func validate(s: Dictionary, a: Dictionary, schema: Array, question: int = 0) -> Dictionary:
	var floor_number = int(s.floor)
	if s.inspected.get(str(floor_number), []).size() < 3:
		return fail("Recover all three evidence records on this floor before submitting. Review them in the notebook.")
	# Check every numeric entry before any calculations: blanks/NaN cannot pass.
	for field in schema:
		if field[2] == "number" and not is_finite(num(a, field[0])):
			return fail("Complete every numerical field with a finite number. Use decimal points and omit units.")
	var checkpoint=Scope.validate(floor_number,a,question)
	if not checkpoint.ok: return checkpoint
	var updates = {}
	match floor_number:
		7:
			if question in [0,1] and (a.get("process")!="nonradiative" or a.get("transition")!="KLL"):
				return fail("Track the core vacancy, filling electron and emitted electron. The final state has two vacancies.")
			if question in [0,2] and (abs(num(a,"kinetic")-920.0)>0.1 or abs(num(a,"threshold")-1000.0)>0.1):
				return fail("Use the supplied total-state energy difference and the stated ionization threshold.")
			if question in [0,3] and not Precision.accepts(num(a,"yield"),0.6,0.002):
				return fail("Use the complementary branching probability for the two stated decay channels.")
			if question in [0,4] and a.get("beam_change")!="fixed":
				return fail("Once excitation is possible, the characteristic energy comes from the specified initial and final states, not the excess beam energy.")
			updates={"emission":{"kinetic_eV":num(a,"kinetic"),"transition":"KLL","auger_branch":num(a,"yield")}}
		6:
			if question in [0,1] and (not Precision.accepts(num(a,"p_normal"),atten(3.2,1.6,0.0),0.001) or not Precision.accepts(num(a,"p_60"),atten(3.2,1.6,60.0),0.0002)):
				return fail("A fixed-depth probability uses the actual path z/cos(theta), with theta from the normal. Return fractions, not percent.")
			if question in [0,2] and (abs(num(a,"d95_normal")-information_depth(1.6,0.0,0.95))>0.01 or abs(num(a,"d95_60")-information_depth(1.6,60.0,0.95))>0.01):
				return fail("Information depth is cumulative. Integrate the normalized depth distribution before solving for 95 percent.")
			if question in [0,3] and a.get("sensitivity")!="grazing":
				return fail("Compare the escape paths at the two angles measured from the normal.")
			if question in [0,5] and a.get("lengths")!="different":
				return fail("Distinguish the IMFP from an application-specific EAL.")
			updates={"escape":{"D95_normal_nm":num(a,"d95_normal"),"D95_60_nm":num(a,"d95_60")}}
		5:
			var g=num(a,"gain")
			var b=num(a,"offset")
			if question in [0,1]:
				var fits_standards = maxf(abs(500.0*g+b-512.0),abs(1500.0*g+b-1524.0))<=0.35
				var rounded_coefficients = Precision.accepts(g,1.012,0.0) and Precision.accepts(b,6.0,0.0)
				if g<=0.0 or not (fits_standards or rounded_coefficients):
					return fail("Correct the gain and offset before interpreting energy positions.")
			if question in [0,5] and (abs(num(a,"observed_width")-gaussian_width(3.0,2.0))>0.02 or a.get("resolved")!="yes"):
				return fail("Independent Gaussian widths add in quadrature. Apply the declared 1.5-FWHM test without treating it as universal.")
			if question in [0,2]:
				for element in ["C","O","Cu","Ni","Fe","Si"]:
					if checked(a,"el_"+element) != (element in ["C","O","Cu"]):
						return fail("Use complete stationary feature groups and companions; a family name is not element-specific.")
				var companions = [num(a,"comp1"),num(a,"comp2")]
				companions.sort()
				if abs(companions[0]-776.0)>2.0 or abs(companions[1]-840.0)>2.0:
					return fail("The two companions must be distinct and support the strongest metal feature.")
			if question in [0,3] and (a.get("moving")!="loss" or abs(num(a,"loss")-1200.0)>2.0 or abs(num(a,"slope")-1.0)>0.01):
				return fail("Recheck the moving feature on the calibrated kinetic-energy scale.")
			if question in [0,4] and abs(num(a,"response")-2.4)>0.03:
				return fail("Correct amplitudes by their supplied response factors before comparing families.")
			updates = {"calibration":{"gain":g,"offset":b},"identity":{"elements":["C","O","Cu"],"corrected_response_ratio":num(a,"response"),"FWHM_eV":num(a,"observed_width")}}
		4:
			if not s.map_acquired:
				return fail("Pass the probe resolution criterion and acquire the map first.")
			if question in [0,1]:
				for width in [20,35,50,85]:
					var qualifies = stripe(0.0,float(width))>=0.9
					if checked(a,"probe_"+str(width))!=qualifies:
						return fail("Select every probe whose 50 nm stripe-center response reaches 90 percent.")
			if question in [0,2]:
				for i in range(10):
					if checked(a,"cell_"+str(i)) != (i in COVERED):
						return fail("At least one tile fails the normalized Cu AND carbon classification rules.")
			if question in [0,3]:
				if abs(num(a,"fraction")-0.7)>0.005:
					return fail("Coverage is area-weighted. Audit covered area and total sampled area separately.")
				if a.get("meaning")!="patchy":
					return fail("Distinguish geometric coverage from composition and unique compound identification.")
			if question in [0,4] and (abs(num(a,"snr")-2.0)>0.01 or abs(num(a,"dwell")-6.25)>0.02):
				return fail("Use known-background Poisson counting variance S+B. SNR scales as sqrt(dwell).")
			if question in [0,5] and a.get("dose_limit")!="damage":
				return fail("Include the real costs of dose, beam damage, drift and measurement time.")
			updates = {"coverage":num(a,"fraction"),"counting":{"SNR_1s":num(a,"snr"),"target_dwell_s":num(a,"dwell")}}
		3:
			if s.scans.size()!=2:
				return fail("Acquire two independent follow-ups before defending the reconstruction.")
			if question in [0,1]:
				var lengths = {}
				var has_angle = false
				var separates = false
				for scan in s.scans:
					lengths[str(scan.length)] = true
					has_angle = has_angle or scan.angle>=45.0
					separates = separates or abs(scan.ratio-atten(uniform_d(),scan.length,scan.angle))>0.03
				if lengths.size()!=2 or not has_angle:
					return fail("The plan needs both EALs and at least one angle of 45 degrees or more. Replanning is allowed.")
				if not separates:
					return fail("Your measurements do not separate the uniform competitor by more than 3 percentage points.")
			var f = num(a,"f")
			var t = num(a,"t")
			if question in [0,2]:
				if a.get("model")!="patchy" or f<0.0 or f>1.0 or t<=0.0 or t>100.0:
					return fail("Choose the supported model and physical coverage/thickness parameters.")
				var observations = [{"length":1.6,"angle":0.0,"ratio":baseline()}] + s.scans
				for scan in observations:
					if abs(ratio(f,t,scan.length,scan.angle)-scan.ratio)>0.01 or abs(f-s.coverage)>0.025:
						return fail("The fit must explain ALL readings within one percentage point and agree with mapping.")
			if question in [0,3]:
				var last = s.scans[-1]
				var gap = 100.0*(last.ratio-atten(uniform_d(),last.length,last.angle))
				var explains_both = true
				for reading in s.scans:
					if abs(reading.ratio-atten(uniform_d(),reading.length,reading.angle))>0.03:
						explains_both = false
				var expected = "yes" if explains_both else "no"
				if a.get("uniform_fits")!=expected or abs(num(a,"gap")-gap)>0.5:
					return fail("Compare both follow-ups with the baseline-fitted uniform model, then calculate the signed gap for the LAST scan.")
			if question in [0,4] and (not Precision.accepts(num(a,"limit_uncovered"),1.0,0.0001) or not Precision.accepts(num(a,"limit_zero"),1.0,0.0001) or not Precision.accepts(num(a,"limit_uniform"),exp(-1.0),0.0001)):
				return fail("Check the bare, zero-thickness and fully covered limits. Return ratios, not percent.")
			updates = {"fit":{"f":f,"t":t}}
		2:
			var f = num(a,"f")
			var t = num(a,"t")
			if question in [0,1]:
				if f<=0.0 or f>1.0 or t<=0.0 or t>100.0:
					return fail("Use physical post-treatment coverage and positive thickness.")
				if abs(f-0.2)>0.008 or abs(t-1.2)>0.045:
					return fail("Recover a single f and t that explain BOTH angular measurements.")
				for angle in [0.0,60.0]:
					if abs(ratio(f,t,1.6,angle)-ratio(0.2,1.2,1.6,angle))>0.0015:
						return fail("The same reconstructed surface must explain both observed angles.")
				if abs(num(a,"cu")-100.0*ratio(f,t,0.75,45.0))>0.5 or abs(num(a,"carbon")-f*(1.0-exp(-t/1.2)))>0.005:
					return fail("A withheld-channel prediction does not follow from the reconstructed model.")
			if question in [0,4] and abs(num(a,"electrical")+167.0)>0.5:
				return fail("Recheck the control-adjusted electrical change and sign convention.")
			if question in [0,5]:
				if a.get("interpretation")!="limited" or a.get("control")!="randomized":
					return fail("Your conclusion or next experiment does not address competing explanations.")
				if a.get("validation_kind")!="implementation":
					return fail("Mathematical verification is not experimental proof; the contamination readings are synthetic.")
			if question in [0,2]:
				var significant = {
					"excess_first_C":abs(0.6053-0.0400)>3.0*Diagnosis.combined_u(0.01,0.01),
					"excess_repeat_C":abs(0.6120-0.6053)>3.0*Diagnosis.combined_u(0.01,0.01),
					"excess_O":abs(0.240-0.230)>3.0*Diagnosis.combined_u(0.02,0.02)
				}
				for comparison in significant:
					if checked(a,comparison)!=significant[comparison]:
						return fail("Apply the three-standard-uncertainty threshold separately to the first carbon excess, repeat carbon change and oxygen excess.")
			var workup=Diagnosis.workup_check(a,question)
			if not workup.ok:return workup
			updates = {"validation":{"f":f,"t":t,"cu":num(a,"cu"),"carbon":num(a,"carbon"),"electrical":num(a,"electrical")},"contamination_workup":{"reviewed":true,"carbon_excess":num(a,"workup_excess"),"standard_u_excess":num(a,"scope_excess_u"),"dose_check":a.scope_dose_check,"oxygen_check":a.workup_oxygen}}
		1:
			var diagnosis_check=Diagnosis.final_check(s,a,question)
			if not diagnosis_check.ok:return diagnosis_check
			if question in [0,1]:
				for i in range(6):
					if checked(a,"claim"+str(i)) != (i in [0,2,4]):
						return fail("The report misses a supported claim or includes an overstatement.")
			if question in [0,2]:
				var pre = 100.0*ratio(s.fit.f,s.fit.t,1.0,45.0)
				var post = 100.0*ratio(s.validation.f,s.validation.t,1.0,45.0)
				if abs(num(a,"pre")-pre)>0.5 or abs(num(a,"change")-(post-pre))>0.5:
					return fail("Transfer both fitted surfaces to the same new setting; use percentage points.")
			if question in [0,3] and (a.get("tool_map")!="AES" or a.get("tool_states")!="XPS" or a.get("tool_micro")!="EDS"):
				return fail("Select instruments using spatial scale, information type and sample constraints.")
			updates = {"report_ready":true,"final_prediction":num(a,"pre"),"final_change":num(a,"change"),"diagnosis":Diagnosis.summary(s)}
	var scope_checks=s.get("scope_checks",{}).duplicate(true)
	scope_checks[str(floor_number)]={"accepted":true,"checkpoint_answers":{}}
	for key in a:
		if str(key).begins_with("scope_"): scope_checks[str(floor_number)].checkpoint_answers[key]=a[key]
	updates.scope_checks=scope_checks
	return {"ok":true,"updates":updates,"message":"Evidence accepted. Walk to the elevator." if floor_number>1 else "Contamination diagnosis accepted. Walk to the front exit and clock out."}

## The numerical core is also called by open parameter explorers and regression
## checks. Exponential IMFP survival and EAL film attenuation have different
## physical roles even though they share an exponential mathematical form.
static func information_depth(length: float, angle: float, fraction: float) -> float:
	return -length*cos(deg_to_rad(angle))*log(1.0-fraction)

static func gaussian_width(intrinsic: float, instrument: float) -> float:
	return sqrt(intrinsic*intrinsic+instrument*instrument)

static func signal_to_noise(signal_rate: float, background_rate: float, dwell: float) -> float:
	var total=(signal_rate+background_rate)*dwell
	return signal_rate*dwell/sqrt(total) if total>0.0 else 0.0

static func thickness_uncertainty(r: float, length: float, u_r: float, u_length: float) -> float:
	return sqrt(pow(log(r)*u_length,2)+pow(length*u_r/r,2))
