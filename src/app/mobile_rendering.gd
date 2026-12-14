class_name MobileRendering
extends Node
## Renders the 3D view at a lower resolution on phones and tablets, whose
## screens have far more pixels than their GPUs can fill at a steady frame
## rate. The UI stays sharp.

@export_range(0.25, 1.0) var scale_3d := 0.6


func _ready() -> void:
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		get_viewport().scaling_3d_scale = scale_3d
