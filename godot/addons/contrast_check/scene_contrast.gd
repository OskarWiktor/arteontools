@tool
extends RefCounted
## Measures the text of every visible control in a scene.
##
## The background of a text is everything drawn before it that covers its whole
## rectangle: ColorRect, panels and the style of the control itself, on top of
## the default clear color of the project. Pictures and gradients have no single
## color, so such texts are reported as unknown instead of guessed.

const Contrast := preload("contrast.gd")
const CLEAR_COLOR_SETTING := "rendering/environment/defaults/default_clear_color"


class Result:
	var node: Control
	var text_color: Color
	var background: Color
	var large: bool
	## Zero when the background has no single color.
	var ratio: float


class Layer:
	var rect: Rect2
	var color := Color.TRANSPARENT
	var known := true


static func measure(root: Node) -> Array[Result]:
	var results: Array[Result] = []
	var layers: Array[Layer] = []
	_visit(root, Color.WHITE, layers, results)
	return results


static func _visit(
	node: Node, inherited: Color, layers: Array[Layer], results: Array[Result]
) -> void:
	var tint := inherited
	var item := node as CanvasItem
	if item != null:
		if not item.visible:
			return
		tint = inherited * item.modulate
	var control := node as Control
	if control != null:
		var own_tint := tint * control.self_modulate
		_add_layer(control, own_tint, layers)
		if _has_text(control):
			results.append(_measure_text(control, own_tint, layers))
	for child in node.get_children():
		_visit(child, tint, layers, results)


static func _has_text(control: Control) -> bool:
	if control is RichTextLabel:
		return not (control as RichTextLabel).get_parsed_text().strip_edges().is_empty()
	if control is Label or control is Button or control is LineEdit or control is TextEdit:
		var text: String = control.get("text")
		return not text.strip_edges().is_empty()
	return false


static func _measure_text(control: Control, tint: Color, layers: Array[Layer]) -> Result:
	var result := Result.new()
	result.node = control
	result.text_color = _text_color(control) * tint
	result.large = _font_size(control) >= Contrast.LARGE_TEXT_SIZE
	var clear_color: Color = ProjectSettings.get_setting(CLEAR_COLOR_SETTING)
	result.background = Color(clear_color, 1.0)
	var known := true
	var rect := control.get_global_rect()
	for layer in layers:
		if not layer.rect.encloses(rect):
			continue
		if not layer.known:
			known = false
			continue
		result.background = result.background.blend(layer.color)
		if layer.color.a >= 1.0:
			known = true
	if known:
		result.ratio = Contrast.ratio(result.text_color, result.background)
	return result


static func _text_color(control: Control) -> Color:
	var label := control as Label
	if label != null and label.label_settings != null:
		return label.label_settings.font_color
	if control is RichTextLabel:
		return control.get_theme_color("default_color")
	return control.get_theme_color("font_color")


static func _font_size(control: Control) -> int:
	var label := control as Label
	if label != null and label.label_settings != null:
		return label.label_settings.font_size
	if control is RichTextLabel:
		return control.get_theme_font_size("normal_font_size")
	return control.get_theme_font_size("font_size")


static func _add_layer(control: Control, tint: Color, layers: Array[Layer]) -> void:
	var layer := Layer.new()
	layer.rect = control.get_global_rect()
	if control is ColorRect:
		layer.color = (control as ColorRect).color * tint
	elif control is TextureRect or control is NinePatchRect or control is VideoStreamPlayer:
		layer.known = control.get("texture") == null and not control is VideoStreamPlayer
	else:
		var style := _style(control)
		if style is StyleBoxFlat:
			var flat := style as StyleBoxFlat
			if flat.draw_center:
				layer.color = flat.bg_color * tint
		elif style is StyleBoxTexture:
			layer.known = false
	if not layer.known or layer.color.a > 0.0:
		layers.append(layer)


static func _style(control: Control) -> StyleBox:
	if control is Button and (control as Button).flat:
		return null
	if control is Panel or control is PanelContainer or control is ScrollContainer:
		return control.get_theme_stylebox("panel")
	if control is Label or control is RichTextLabel or control is Button:
		return control.get_theme_stylebox("normal")
	if control is LineEdit or control is TextEdit:
		return control.get_theme_stylebox("normal")
	return null
