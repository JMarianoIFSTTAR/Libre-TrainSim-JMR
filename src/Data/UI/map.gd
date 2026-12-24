class_name Map
extends Control

enum MapStatus {
	CLOSED = 0,
	OVERLAY = 1,
	FULL = 2,
}
var map_status: int = MapStatus.CLOSED


func _unhandled_input(_event):
	if Input.is_action_just_pressed("map_open"):
		map_status = (map_status + 1) % MapStatus.size()
		match map_status:
			MapStatus.CLOSED:
				Log.verbose("Map closed", self)
				$ViewportContainer/RailMap.close_map()
				hide()
			MapStatus.OVERLAY:
				Log.verbose("Map overlay opened", self)
				$ViewportContainer.anchor_right = $OverlayMap.anchor_right
				$ViewportContainer/RailMap.open_overlay_map()
				show()
				$FullMap.hide()
				$OverlayMap.show()
			MapStatus.FULL:
				Log.verbose("Map fullscreen opened", self)
				$ViewportContainer.anchor_right = $FullMap.anchor_right
				$ViewportContainer/RailMap.open_full_map()
				show()
				$FullMap.show()
				$OverlayMap.hide()
