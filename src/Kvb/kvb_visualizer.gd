class_name KvbVisualizer
extends RefCounted
## Driver visualisation ("visu mini") and warnings of the KVB unit
## (KVB-REQ-HMI-001..007, spec section 6).
##
## Two panels: auxiliary (yellow, mainly deceleration control) and main (green,
## mainly execution-speed control). Only the indication of the *lowest* active
## control is displayed (KVB-REQ-HMI-003); lateral signalling is not
## retransmitted (KVB-REQ-HMI-007).

## Minimal-display characters (KVB-REQ-HMI-002).
const CHAR_SPEED_ACTIVE := "---"  ## speed control active, Vmax <= 160 km/h.
const CHAR_STOP_40 := "00"        ## announced closed stop, 40 km/h approach.
const CHAR_STOP_15 := "000"       ## announced closed stop, 15 km/h approach.
const CHAR_CONTROL_HIGH := "b"    ## control active for V > 160 km/h.
const CHAR_PRE_ANNOUNCE := "p"    ## pre-announcement / 160 km/h control.

## Warnings (KVB-REQ-HMI-004): sound and/or lamps.
var alarm_exec_5 := false        ## +5 km/h exceeded (audible).
var alarm_emergency_stop := false ## automatic-stop operations triggered.
var lamp_ground_fault := false   ## "panne sol".
var lamp_onboard_fault := false  ## "panne engin".

var _main_display: String = CHAR_SPEED_ACTIVE
var _aux_display: String = ""


func main_display() -> String:
	return _main_display


func aux_display() -> String:
	return _aux_display


## Update the display from the supervision state (KVB-REQ-HMI-002/003).
func update_display(control: KvbTypes.KvbControlKind,
		announced_stop: bool, gliding: KvbTypes.KvbGliding,
		speed_limit_kmh: float) -> void:
	_main_display = CHAR_SPEED_ACTIVE
	_aux_display = ""
	alarm_exec_5 = false
	alarm_emergency_stop = false

	match control:
		KvbTypes.KvbControlKind.EXEC_ALARM, \
		KvbTypes.KvbControlKind.SUBSTITUTION_30, \
		KvbTypes.KvbControlKind.SUBSTITUTION_10:
			alarm_exec_5 = true
		KvbTypes.KvbControlKind.DECEL_CONTROL, \
		KvbTypes.KvbControlKind.EXEC_STOP, \
		KvbTypes.KvbControlKind.CROSSING_CONTROL:
			alarm_emergency_stop = true

	## Only the lowest active control is displayed (HMI-003): a closed stop
	## announcement supersedes the plain "---" and is shown jointly with the
	## substitution control.
	if announced_stop:
		if gliding == KvbTypes.KvbGliding.BAD:
			_main_display = CHAR_STOP_15
		else:
			_main_display = CHAR_STOP_40
	elif speed_limit_kmh > 160.0:
		_main_display = CHAR_CONTROL_HIGH
	elif control == KvbTypes.KvbControlKind.DECEL_ALERT \
			or control == KvbTypes.KvbControlKind.DECEL_CONTROL:
		_main_display = CHAR_PRE_ANNOUNCE


## Fault reporting (KVB-REQ-DGR-001, HMI-004).
func report_ground_fault() -> void:
	lamp_ground_fault = true


func report_onboard_fault() -> void:
	lamp_onboard_fault = true


func clear_faults() -> void:
	lamp_ground_fault = false
	lamp_onboard_fault = false
