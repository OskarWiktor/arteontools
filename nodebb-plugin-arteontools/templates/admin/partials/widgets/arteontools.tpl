<div class="mb-3">
	<label class="form-label">Tool
		<select class="form-select" name="tool">
			{{{ each tools }}}
			<option value="{./slug}">{./name}</option>
			{{{ end }}}
		</select>
	</label>
</div>
<div class="mb-3">
	<label class="form-label">Language
		<select class="form-select" name="language">
			<option value="viewer">The language of the person reading the forum</option>
			{{{ each languages }}}
			<option value="{./code}">{./name}</option>
			{{{ end }}}
		</select>
	</label>
	<p class="form-text">A tool that is not available in that language opens in English.</p>
</div>
<div class="mb-3">
	<label class="form-label">Colors
		<select class="form-select" name="theme">
			<option value="light">Light</option>
			<option value="dark">Dark</option>
			<option value="auto">Light or dark, as set on the reader's device</option>
		</select>
	</label>
</div>
<div class="form-check mb-3">
	<label class="form-check-label">
		<input class="form-check-input" type="checkbox" name="credit">
		Show a line with a link to ArteonTools under the tool
	</label>
</div>
