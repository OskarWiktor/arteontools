<?php
if (!defined('PLX_ROOT')) {
	exit;
}

plxToken::validateFormToken($_POST);

if (!empty($_POST)) {
	$plxPlugin->saveSettings($_POST);
	header('Location: parametres_plugin.php?p=arteontools');
	exit;
}
?>
<p><?php $plxPlugin->lang('L_HELP') ?></p>

<fieldset>
	<p>
		<label for="arteontools-search"><?php $plxPlugin->lang('L_SEARCH') ?></label>
		<input id="arteontools-search" type="search" autocomplete="off">
	</p>
	<p>
		<label for="arteontools-tool"><?php $plxPlugin->lang('L_TOOL') ?></label>
		<select id="arteontools-tool">
			<?php foreach ($plxPlugin->tools() as $tool) : ?>
			<option value="<?php echo $tool[0] ?>"><?php echo plxUtils::strCheck($tool[1]) ?></option>
			<?php endforeach ?>
		</select>
	</p>
	<p>
		<label for="arteontools-code"><?php $plxPlugin->lang('L_CODE') ?></label>
		<input id="arteontools-code" type="text" size="50" readonly onfocus="this.select()">
	</p>
</fieldset>

<form action="parametres_plugin.php?p=arteontools" method="post">
	<fieldset>
		<h3><?php $plxPlugin->lang('L_LOOK') ?></h3>
		<p>
			<label for="arteontools-color"><?php $plxPlugin->lang('L_COLOR') ?></label>
			<input id="arteontools-color" name="color" type="text" value="<?php echo $plxPlugin->value('color') ?>">
		</p>
		<p><?php $plxPlugin->lang('L_COLOR_HELP') ?></p>
		<?php foreach (arteontools::CHOICES as $option => $values) : ?>
		<p>
			<label for="arteontools-<?php echo $option ?>"><?php $plxPlugin->lang('L_' . strtoupper($option)) ?></label>
			<select id="arteontools-<?php echo $option ?>" name="<?php echo $option ?>">
				<?php foreach ($values as $value) : ?>
				<option value="<?php echo $value ?>"<?php echo $plxPlugin->value($option) === $value ? ' selected' : '' ?>><?php $plxPlugin->lang('L_' . strtoupper(in_array($value, array('yes', 'no')) ? $value : $option . '_' . $value)) ?></option>
				<?php endforeach ?>
			</select>
		</p>
		<?php endforeach ?>
		<p class="in-action-bar">
			<?php echo plxToken::getTokenPostMethod() ?>
			<input type="submit" value="<?php $plxPlugin->lang('L_SAVE') ?>">
		</p>
	</fieldset>
</form>

<script>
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
