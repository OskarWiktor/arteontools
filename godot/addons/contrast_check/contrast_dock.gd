@tool
extends VBoxContainer
## The dock: a check of the open scene and a comparison of two colors.

const Contrast := preload("contrast.gd")
const SceneContrast := preload("scene_contrast.gd")
const WEBSITE := "https://arteontools.com"

enum Column { NODE, RATIO, RESULT }

var _strict: CheckBox
var _only_problems: CheckBox
var _summary: Label
var _tree: Tree
var _text_picker: ColorPickerButton
var _background_picker: ColorPickerButton
var _pair_result: Label


func _init() -> void:
	var check := Button.new()
	check.text = "Check open scene"
	check.pressed.connect(_check_scene)
	add_child(check)

	_strict = CheckBox.new()
	_strict.text = "Strict level (AAA)"
	_strict.tooltip_text = (
		"AA needs 4.5:1, or 3:1 for text of 24 px and more.\n"
		+ "AAA needs 7:1, or 4.5:1 for text of 24 px and more."
	)
	_strict.toggled.connect(_on_option_toggled)
	add_child(_strict)

	_only_problems = CheckBox.new()
	_only_problems.text = "Show only problems"
	_only_problems.toggled.connect(_on_option_toggled)
	add_child(_only_problems)

	_summary = _wrapped_label("Open a scene with a user interface and check it.")
	add_child(_summary)

	_tree = Tree.new()
	_tree.columns = Column.size()
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.set_column_title(Column.NODE, "Node")
	_tree.set_column_title(Column.RATIO, "Contrast")
	_tree.set_column_title(Column.RESULT, "Result")
	_tree.set_column_expand_ratio(Column.NODE, 2)
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.custom_minimum_size.y = 200
	_tree.item_selected.connect(_select_node)
	add_child(_tree)

	add_child(HSeparator.new())
	_text_picker = _add_picker("Text color", Color.WHITE)
	_background_picker = _add_picker("Background color", Color("1d4ed8"))
	_background_picker.edit_alpha = false
	_pair_result = _wrapped_label("")
	add_child(_pair_result)

	var link := LinkButton.new()
	link.text = "ArteonTools"
	link.uri = WEBSITE
	add_child(link)
	_compare_pair(Color.WHITE)


func _wrapped_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _add_picker(caption: String, color: Color) -> ColorPickerButton:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = caption
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var picker := ColorPickerButton.new()
	picker.color = color
	picker.tooltip_text = caption
	picker.custom_minimum_size.x = 80
	picker.color_changed.connect(_compare_pair)
	row.add_child(label)
	row.add_child(picker)
	add_child(row)
	return picker


func _compare_pair(_color: Color) -> void:
	var ratio := Contrast.ratio(_text_picker.color, _background_picker.color)
	_pair_result.text = (
		"%s. Normal text: %s. Large text: %s."
		% [Contrast.format_ratio(ratio), _level(ratio, false), _level(ratio, true)]
	)


static func _level(ratio: float, large: bool) -> String:
	if ratio >= Contrast.required(true, large):
		return "AAA"
	if ratio >= Contrast.required(false, large):
		return "AA"
	return "too low"


func _on_option_toggled(_pressed: bool) -> void:
	if _tree.get_root() != null:
		_check_scene()


func _check_scene() -> void:
	_tree.clear()
	var scene := EditorInterface.get_edited_scene_root()
	if scene == null:
		_summary.text = "There is no open scene."
		return
	show_results(scene, SceneContrast.measure(scene))


func show_results(scene: Node, results: Array[SceneContrast.Result]) -> void:
	_tree.clear()
	var root := _tree.create_item()
	var low := 0
	var unknown := 0
	for result in results:
		var is_unknown := is_zero_approx(result.ratio)
		var passes := result.ratio >= Contrast.required(_strict.button_pressed, result.large)
		if is_unknown:
			unknown += 1
		elif not passes:
			low += 1
		if passes and _only_problems.button_pressed:
			continue
		var item := _tree.create_item(root)
		item.set_text(Column.NODE, result.node.name)
		item.set_tooltip_text(Column.NODE, str(scene.get_path_to(result.node)))
		item.set_metadata(Column.NODE, result.node)
		if is_unknown:
			item.set_text(Column.RATIO, "?")
			item.set_text(Column.RESULT, "by eye")
			item.set_tooltip_text(Column.RESULT, "There is a picture or a gradient behind this text.")
			continue
		item.set_text(Column.RATIO, Contrast.format_ratio(result.ratio))
		item.set_text(Column.RESULT, "passes" if passes else "too low")
		item.set_tooltip_text(
			Column.RESULT,
			"Text #%s on #%s" % [result.text_color.to_html(), result.background.to_html(false)]
		)
		if not passes:
			item.set_custom_color(Column.RESULT, get_theme_color("error_color", "Editor"))
	_summary.text = _summarize(results.size(), low, unknown)


static func _summarize(total: int, low: int, unknown: int) -> String:
	if total == 0:
		return "This scene has no visible text."
	return (
		"Texts checked: %d. Too low: %d. To check by eye: %d." % [total, low, unknown]
	)


func _select_node() -> void:
	var stored: Variant = _tree.get_selected().get_metadata(Column.NODE)
	# The undo history keeps deleted nodes alive outside the tree.
	if not is_instance_valid(stored) or not (stored as Node).is_inside_tree():
		_summary.text = "This node is no longer in the open scene. Check the scene again."
		return
	var node: Node = stored
	var selection := EditorInterface.get_selection()
	selection.clear()
	selection.add_node(node)
	EditorInterface.edit_node(node)
