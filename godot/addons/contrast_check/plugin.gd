@tool
extends EditorPlugin

const ContrastDock := preload("contrast_dock.gd")

var _dock: ContrastDock


func _enter_tree() -> void:
	_dock = ContrastDock.new()
	_dock.name = "Contrast"
	add_control_to_dock(DOCK_SLOT_RIGHT_BL, _dock)


func _exit_tree() -> void:
	remove_control_from_docks(_dock)
	_dock.queue_free()
