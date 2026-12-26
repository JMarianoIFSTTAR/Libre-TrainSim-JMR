class_name KvbCurves
## Didactic deceleration-curve model (KVB-REQ-SUP-001..005, SUP-004).
##
## The real KVB checks on reception of a target speed ("point but") whether the
## remaining distance is enough to respect the target speed given the on-board
## data; the envelopes of minimum distances are parabolas on a distance/speed
## diagram — the "alert curve" (warning) and the "control curve" (automatic
## stop). Exact SNCF coefficients are not public; this module documents and
## configures a transparent parabola model (KVB-REQ-GEN-004).
##
## Model: required braking distance as a function of the current speed,
##   d(v) = v * t_reaction + (v² - v_target²) / (2 * decel)
## which is a parabola in v. The alert curve uses the reaction time + a small
## deceleration handicap; the control curve uses a shorter reaction time, so it
## sits below the alert curve on the distance axis.

const DEFAULT_REACTION_TIME_S := 1.0
const DEFAULT_CONTROL_REACTION_TIME_S := 0.3
const DEFAULT_ALERT_DECEL_FACTOR := 1.0   ## alert = nominal deceleration.
const DEFAULT_CONTROL_DECEL_FACTOR := 1.15 ## control = slightly harder to reach.

## Speed conversion helper (module is independent from the game's Math autoload).
static func kmh_to_mps(kmh: float) -> float:
	return kmh / 3.6


static func mps_to_kmh(mps: float) -> float:
	return mps * 3.6


## Parabola: minimum distance needed to slow from v0 to v_target with the given
## reaction time and deceleration. When v0 <= v_target the train may keep its
## speed: required distance is 0 (target already respected).
static func required_distance_m(v0_mps: float, v_target_mps: float,
		decel_mps2: float, reaction_time_s: float) -> float:
	if v0_mps <= v_target_mps:
		return 0.0
	var braking := (v0_mps * v0_mps - v_target_mps * v_target_mps) \
		/ (2.0 * decel_mps2)
	return v0_mps * reaction_time_s + braking


## Alert curve value at the given current speed (KVB-REQ-SUP-004).
static func alert_curve_m(v0_mps: float, v_target_mps: float,
		decel_mps2: float) -> float:
	return required_distance_m(v0_mps, v_target_mps,
		decel_mps2 * DEFAULT_ALERT_DECEL_FACTOR, DEFAULT_REACTION_TIME_S)


## Control curve value at the given current speed (KVB-REQ-SUP-004): the
## automatic-stop threshold, shorter reaction time -> below the alert curve.
static func control_curve_m(v0_mps: float, v_target_mps: float,
		decel_mps2: float) -> float:
	return required_distance_m(v0_mps, v_target_mps,
		decel_mps2 * DEFAULT_CONTROL_DECEL_FACTOR,
		DEFAULT_CONTROL_REACTION_TIME_S)


## Distance actually available between the point-of-information reading and the
## target point (KVB-REQ-SUP-002): target distance minus distance travelled.
static func remaining_distance_m(target_distance_m: float,
		travelled_m: float) -> float:
	return maxf(target_distance_m - travelled_m, 0.0)


## Speed threshold at which the control curve is crossed for a given remaining
## distance (inverted parabola, used by the twin to find the crossing). Returns
## the speed in km/h below which the remaining distance is sufficient.
static func control_speed_kmh(remaining_m: float, v_target_mps: float,
		decel_mps2: float) -> float:
	var b := DEFAULT_CONTROL_REACTION_TIME_S
	var a := decel_mps2 * DEFAULT_CONTROL_DECEL_FACTOR
	## Solve d(v) = remaining  with d(v) = b*v + (v² - vt²)/(2a):
	##   v² + 2ab*v - (2a*remaining + vt²) = 0
	var disc := (2.0 * a * b) * (2.0 * a * b) \
		+ 4.0 * (2.0 * a * remaining_m + v_target_mps * v_target_mps)
	var v_mps := (-2.0 * a * b + sqrt(disc)) / 2.0
	return mps_to_kmh(maxf(v_mps, v_target_mps))


## Lowest limit when several target speeds are treated simultaneously
## (KVB-REQ-SUP-005): the most restrictive curve superscribes. Kept as a
## documented helper; the supervision applies the minimum limit value.
static func most_restrictive_remaining(remaining_a: float,
		remaining_b: float) -> float:
	return minf(remaining_a, remaining_b)
