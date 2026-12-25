extends SceneTree
## Run with: godot --headless --path godot --script res://test/run.gd

const Contrast := preload("res://addons/contrast_check/contrast.gd")
const SceneContrast := preload("res://addons/contrast_check/scene_contrast.gd")

var _failed := 0
var _passed := 0


func _initialize() -> void:
	_test_ratio()
	_run_scene_tests.call_deferred()


func _run_scene_tests() -> void:
	await _test_scene()
	print("%d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _check(name: String, actual: Variant, expected: Variant) -> void:
	if typeof(actual) == typeof(expected) and actual == expected:
		_passed += 1
		return
	_failed += 1
	printerr("%s: expected %s, got %s" % [name, expected, actual])


func _test_ratio() -> void:
	var ratio := func(text: String, background: String) -> String:
		return Contrast.format_ratio(Contrast.ratio(Color(text), Color(background)))
	_check("black on white", ratio.call("000000", "ffffff"), "21.00:1")
	_check("white on black", ratio.call("ffffff", "000000"), "21.00:1")
	_check("same color", ratio.call("336699", "336699"), "1.00:1")
	_check("grey that passes AA", ratio.call("767676", "ffffff"), "4.54:1")
	_check("grey that fails AA", ratio.call("777777", "ffffff"), "4.47:1")
	_check("blue", ratio.call("ffffff", "1d4ed8"), "6.70:1")
	_check("half transparent white on black", ratio.call("ffffff80", "000000"), "5.31:1")
	_check("invisible text", ratio.call("ffffff00", "000000"), "1.00:1")
	var bright := Contrast.ratio(Color(4, 4, 4), Color.BLACK)
	_check("HDR color is clamped", Contrast.format_ratio(bright), "21.00:1")
	_check("AA", Contrast.required(false, false), 4.5)
	_check("AA large", Contrast.required(false, true), 3.0)
	_check("AAA", Contrast.required(true, false), 7.0)
	_check("AAA large", Contrast.required(true, true), 4.5)


func _label(parent: Node, text: String, color: Color, rect: Rect2, size := 16) -> Label:
	var label := Label.new()
	label.text = text
	label.position = rect.position
	label.size = rect.size
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func _rect(parent: Node, color: Color, rect: Rect2) -> ColorRect:
	var node := ColorRect.new()
	node.color = color
	node.position = rect.position
	node.size = rect.size
	parent.add_child(node)
	return node


func _measure(scene: Node) -> Array[SceneContrast.Result]:
	return SceneContrast.measure(scene)


func _scene() -> Control:
	var scene := Control.new()
	scene.size = Vector2(800, 600)
	root.add_child(scene)
	return scene


func _test_scene() -> void:
	var area := Rect2(0, 0, 400, 100)
	var inside := Rect2(10, 10, 200, 40)

	var scene := _scene()
	_check("empty scene", _measure(scene).size(), 0)
	_label(scene, "   ", Color.WHITE, inside)
	_check("blank text is skipped", _measure(scene).size(), 0)
	scene.free()

	scene = _scene()
	_rect(scene, Color.WHITE, area)
	_label(scene, "Hello", Color("777777"), inside)
	var results := _measure(scene)
	_check("sibling ColorRect", Contrast.format_ratio(results[0].ratio), "4.47:1")
	_check("small text", results[0].large, false)
	scene.free()

	scene = _scene()
	_rect(scene, Color.WHITE, area)
	_rect(scene, Color(0, 0, 0, 0.5), area)
	_label(scene, "Hello", Color.WHITE, inside, 24)
	results = _measure(scene)
	_check("translucent layer", results[0].background.to_html(false), "808080")
	_check("large text", results[0].large, true)
	scene.free()

	scene = _scene()
	_label(scene, "Hello", Color.WHITE, inside)
	_rect(scene, Color.WHITE, area)
	results = _measure(scene)
	_check("rect drawn later is ignored", results[0].background.to_html(false), "4d4d4d")
	scene.free()

	scene = _scene()
	_rect(scene, Color.WHITE, Rect2(0, 0, 50, 50))
	_label(scene, "Hello", Color.WHITE, inside)
	results = _measure(scene)
	_check("partly covering rect is ignored", results[0].background.to_html(false), "4d4d4d")
	scene.free()

	scene = _scene()
	var picture := TextureRect.new()
	picture.texture = GradientTexture2D.new()
	picture.size = area.size
	scene.add_child(picture)
	_label(scene, "Hello", Color.WHITE, inside)
	_check("picture is unknown", _measure(scene)[0].ratio, 0.0)
	_rect(scene, Color.BLACK, area)
	_label(scene, "Hello", Color.WHITE, inside)
	_check("solid color over a picture", Contrast.format_ratio(_measure(scene)[1].ratio), "21.00:1")
	scene.free()

	scene = _scene()
	var hidden := _label(scene, "Hello", Color.WHITE, inside)
	hidden.visible = false
	_check("hidden label", _measure(scene).size(), 0)
	hidden.visible = true
	scene.modulate = Color(1, 1, 1, 0.5)
	_check("modulate fades the text", _measure(scene)[0].text_color.a, 0.5)
	scene.free()

	scene = _scene()
	var button := Button.new()
	button.text = "Play"
	button.size = Vector2(100, 40)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1d4ed8")
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_color_override("font_color", Color.WHITE)
	scene.add_child(button)
	_check("button style", Contrast.format_ratio(_measure(scene)[0].ratio), "6.70:1")
	button.flat = true
	_check("flat button", _measure(scene)[0].background.to_html(false), "4d4d4d")
	scene.free()

	scene = _scene()
	var panel := PanelContainer.new()
	style = StyleBoxFlat.new()
	style.bg_color = Color.BLACK
	panel.add_theme_stylebox_override("panel", style)
	scene.add_child(panel)
	var label := Label.new()
	label.text = "Styled"
	label.label_settings = LabelSettings.new()
	label.label_settings.font_color = Color("767676")
	label.label_settings.font_size = 40
	panel.add_child(label)
	var rich := RichTextLabel.new()
	rich.bbcode_enabled = true
	rich.text = "[b]Rich[/b]"
	rich.custom_minimum_size = Vector2(100, 30)
	panel.add_child(rich)
	await process_frame
	results = _measure(scene)
	_check("two texts", results.size(), 2)
	_check("label settings color", Contrast.format_ratio(results[0].ratio), "4.62:1")
	_check("label settings size", results[0].large, true)
	_check("rich text", Contrast.format_ratio(results[1].ratio), "21.00:1")
	scene.free()

	var plain := Node2D.new()
	_check("2D scene without controls", _measure(plain).size(), 0)
	plain.free()
