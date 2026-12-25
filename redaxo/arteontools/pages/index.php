<?php

$addon = rex_addon::get('arteontools');

echo rex_view::title('ArteonTools');

$options = '';
foreach (arteontools::toolNames() as $slug => $name) {
    $options .= '<option value="' . $slug . '">' . rex_escape($name) . '</option>';
}

$elements = [];
foreach ([
    'search' => '<input class="form-control" id="arteontools-search" type="search" autocomplete="off">',
    'tool' => '<select class="form-control" id="arteontools-tool">' . $options . '</select>',
    'code' => '<input class="form-control" id="arteontools-code" type="text" readonly onfocus="this.select()">',
] as $name => $field) {
    $elements[] = [
        'label' => '<label for="arteontools-' . $name . '">' . $addon->i18n($name) . '</label>',
        'field' => $field,
    ];
}
$fragment = new rex_fragment();
$fragment->setVar('elements', $elements, false);

$section = new rex_fragment();
$section->setVar('title', $addon->i18n('choose'));
$section->setVar('body', '<p>' . $addon->i18n('help') . '</p>' . $fragment->parse('core/form/form.php'), false);
echo $section->parse('core/page/section.php');

$form = rex_config_form::factory('arteontools');

$field = $form->addTextField('color', rex_config::get('arteontools', 'color', arteontools::COLORS[0]));
$field->setLabel($addon->i18n('color'));
$field->setNotice($addon->i18n('color_help'));
$field->getValidator()->add('custom', $addon->i18n('color_help'), static function ($value) {
    return arteontools::checkOption('color', $value) !== null;
});

foreach (arteontools::CHOICES as $option => $values) {
    $field = $form->addSelectField($option, rex_config::get('arteontools', $option, $values[0]));
    $field->setLabel($addon->i18n($option));
    foreach ($values as $value) {
        $field->getSelect()->addOption($addon->i18n(in_array($value, ['yes', 'no'], true) ? $value : $option . '_' . $value), $value);
    }
}

$section = new rex_fragment();
$section->setVar('title', $addon->i18n('look'));
$section->setVar('body', $form->get(), false);
echo $section->parse('core/page/section.php');
?>
<script nonce="<?= rex_response::getNonce() ?>">
(function () {
	var search = document.getElementById('arteontools-search');
	var tool = document.getElementById('arteontools-tool');
	var code = document.getElementById('arteontools-code');
	var all = Array.prototype.slice.call(tool.options);

	function showCode() {
		code.value = tool.value ? '[arteontool ' + tool.value + ']' : '';
	}

	search.addEventListener('input', function () {
		var words = search.value.trim().toLowerCase().split(/\s+/);
		tool.options.length = 0;
		all.forEach(function (option) {
			var name = (option.text + ' ' + option.value).toLowerCase();
			if (words.every(function (word) { return name.indexOf(word) !== -1; })) {
				tool.add(option);
			}
		});
		tool.selectedIndex = tool.options.length ? 0 : -1;
		showCode();
	});
	// Enter in the search field would save the settings
	search.addEventListener('keydown', function (event) {
		if (event.key === 'Enter') { event.preventDefault(); }
	});
	tool.addEventListener('change', showCode);
	showCode();
})();
</script>
