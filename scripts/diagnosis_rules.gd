extends RefCounted
## Synthetic contamination workup. Elemental signals identify a supported class,
## not a unique polymer, process source or electrical failure mechanism.
const Precision = preload("res://scripts/answer_precision.gd")

static func number(a: Dictionary,key: String) -> float:
	var text=str(a.get(key,""))
	return text.to_float() if text.is_valid_float() else NAN
static func combined_u(first: float,second: float) -> float:
	return sqrt(first*first+second*second)
static func failure(message: String) -> Dictionary:
	return {"ok":false,"message":message,"updates":{}}
static func scope_check(a: Dictionary,question: int = 0) -> Dictionary:
	var uncertainty=number(a,"scope_excess_u")
	if question in [0,2] and (not is_finite(uncertainty) or not Precision.accepts(uncertainty,combined_u(0.01,0.01),0.0002)):
		return failure("Combine independent STANDARD uncertainties in quadrature for the matched C difference. Do not add them linearly or report a 95% interval.")
	if question in [0,3] and a.get("scope_dose_check")!="no_resolved_growth":
		return failure("The short repeat change is below its declared 3u threshold, but substantial C is already present in the first low-dose scan. Do not infer that all C is a beam artifact or that beam effects are impossible.")
	return {"ok":true,"message":"","updates":{}}
static func workup_check(a: Dictionary,question: int = 0) -> Dictionary:
	var excess=number(a,"workup_excess")
	if question in [0,2] and (not is_finite(excess) or not Precision.accepts(excess,0.6053-0.0400,0.001)):
		return failure("Subtract the matched low-carbon reference from the FIRST low-dose C signal. Do not confuse line response, area coverage and atomic fraction.")
	if question in [0,3] and a.get("workup_oxygen")!="unresolved":
		return failure("O is detected. Its suspect-minus-reference difference is below the stated threshold; that neither identifies a unique oxide nor proves oxygen absence.")
	return scope_check(a,question)
static func final_check(s: Dictionary,a: Dictionary,question: int = 0) -> Dictionary:
	if not s.get("contamination_workup",{}).get("reviewed",false):
		return failure("Complete the matched-control, dose and uncertainty workup on floor 2 before issuing a contamination diagnosis.")
	if question in [0,4] and (a.get("diagnosis_class")!="carbon_rich" or a.get("diagnosis_location")!="patchy_surface"):
		return failure("Use the unexpected C excess, C-positive/Cu-attenuated patches and angle-dependent overlayer reconstruction together. Select the supported class and surface distribution, not an unmeasured bulk structure or unique oxide.")
	if question in [0,5] and (a.get("diagnosis_confidence")!="class_only" or a.get("diagnosis_next")!="confirm"):
		return failure("A contamination-class diagnosis is supported; exact molecule, unique source, complete repair and sole causation are not. Choose references and targeted complementary/process-control evidence for the unresolved question.")
	return {"ok":true,"message":"","updates":{}}
static func summary(s: Dictionary) -> Dictionary:
	return {"contaminant_class":"Carbon-rich surface residue","location":"Patchy overlayer above the copper film","defect":"Nonuniform surface-residue contamination; possible contact interference, not a uniquely proven electrical mechanism","pre_coverage":s.fit.f,"pre_overlayer_thickness_nm":s.fit.t,"post_coverage":s.validation.f,"post_overlayer_thickness_nm":s.validation.t,"carbon_excess":s.contamination_workup.carbon_excess,"standard_u_excess":s.contamination_workup.standard_u_excess,"beam_test":"No additional growth resolved over the supplied short repeat series; other beam effects remain possible","unresolved":"Exact molecule, unique process source, oxide phase, entire film bulk composition and sole electrical cause","next_step":"Matched chemical references, suitable high-resolution XPS and, where warranted, reference-supported molecular analysis; process blanks and replicated surface/electrical controls"}
static func upgrade_scope_save(old: Dictionary) -> Dictionary:
	# Copy rather than mutate: the old save file is never overwritten. Existing
	# AES lessons retain progress; only the two redesigned final floors reopen.
	var upgraded=old.duplicate(true)
	upgraded.version=4
	for field in ["completed","inspected","scope_checks","attempts","hints"]:
		var records=upgraded.get(field,{})
		if not records is Dictionary:records={}
		records.erase("1");records.erase("2")
		upgraded[field]=records
	var kept_notes=[]
	for note in upgraded.get("notes",[]):
		if note is Dictionary and int(note.get("floor",0))>=3:kept_notes.append(note)
	upgraded.notes=kept_notes
	upgraded.lowest=2 if upgraded.completed.has("3") else maxi(2,int(old.get("lowest",7)))
	upgraded.floor=2 if upgraded.completed.has("3") else clampi(int(old.get("floor",7)),int(upgraded.lowest),7)
	upgraded.erase("player")
	upgraded.validation={};upgraded.contamination_workup={};upgraded.diagnosis={}
	upgraded.report_ready=false;upgraded.escaped=false
	upgraded.migration_message="Earlier AES lesson progress on floors 7–3 was retained. Floors 2–1 now require the contamination workup and diagnosis. The original scope save is untouched."
	return upgraded
