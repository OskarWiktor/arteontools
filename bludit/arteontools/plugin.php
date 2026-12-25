<?php

/**
 * Replaces [arteontool px-to-rem] in a page with a tool from arteontools.com.
 *
 * A code can change the look set in the settings:
 * [arteontool px-to-rem lang=de theme=dark color=1a73e8 corners=square text=large border=yes credit=no height=640]
 */
class pluginArteontools extends Plugin
{
	const ORIGIN = 'https://arteontools.com';
	const HEIGHT = 640;
	const COLORS = array('default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite');

	// The first value is the default one
	const CHOICES = array(
		'theme' => array('light', 'dark', 'auto'),
		'corners' => array('rounded', 'square'),
		'text' => array('normal', 'large'),
		'border' => array('no', 'yes'),
		'credit' => array('no', 'yes')
	);

	private $locales = null;

	public function init()
	{
		$this->dbFields = array('color' => self::COLORS[0]);
		foreach (self::CHOICES as $option => $values) {
			$this->dbFields[$option] = $values[0];
		}
	}

	// Keeps the last correct value when somebody types a wrong one
	public function post()
	{
		foreach (array_keys($this->dbFields) as $option) {
			$value = isset($_POST[$option]) ? $this->checkOption($option, $_POST[$option]) : null;
			if ($value !== null) {
				$this->db[$option] = $value;
			}
		}
		return $this->save();
	}

	public function form()
	{
		global $L;

		$html  = '<div class="alert alert-primary" role="alert">' . $this->description() . '</div>';

		$html .= '<p>' . $L->get('arteontools-shortcode-help') . '</p>';
		$html .= '<label for="arteontools-search">' . $L->get('arteontools-search') . '</label>';
		$html .= '<input id="arteontools-search" type="search" class="form-control" autocomplete="off">';
		$html .= '<label for="arteontools-tool">' . $L->get('arteontools-tool') . '</label>';
		$html .= '<select id="arteontools-tool" class="form-control">';
		$lang = $this->siteLang();
		$tools = isset($this->locales()[$lang]) ? $this->locales()[$lang]['tools'] : $this->locales()['en']['tools'];
		foreach ($tools as $tool) {
			$html .= '<option value="' . $tool[0] . '">' . Sanitize::html($tool[1]) . '</option>';
		}
		$html .= '</select>';
		$html .= '<label for="arteontools-code">' . $L->get('arteontools-code') . '</label>';
		$html .= '<input id="arteontools-code" type="text" class="form-control" readonly onfocus="this.select()">';

		$html .= '<h4 class="mt-4">' . $L->get('arteontools-look') . '</h4>';
		$html .= '<label for="arteontools-color">' . $L->get('arteontools-color') . '</label>';
		$html .= '<input id="arteontools-color" name="color" type="text" class="form-control" value="' . $this->getValue('color') . '">';
		$html .= '<span class="tip">' . $L->get('arteontools-color-help') . '</span>';
		foreach (self::CHOICES as $option => $values) {
			$html .= '<label for="arteontools-' . $option . '">' . $L->get('arteontools-' . $option) . '</label>';
			$html .= '<select id="arteontools-' . $option . '" name="' . $option . '" class="form-control">';
			foreach ($values as $value) {
				$label = in_array($value, array('yes', 'no')) ? $value : $option . '-' . $value;
				$selected = $this->getValue($option) === $value ? ' selected' : '';
				$html .= '<option value="' . $value . '"' . $selected . '>' . $L->get('arteontools-' . $label) . '</option>';
			}
			$html .= '</select>';
		}

		return $html . <<<'JS'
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
JS;
	}

	public function beforeSiteLoad()
	{
		global $page, $content;

		$pages = is_array($content) ? $content : array();
		if (is_object($page)) {
			$pages[] = $page;
		}
		foreach ($pages as $item) {
			$text = $item->content();
			if (strpos($text, '[arteontool ') !== false) {
				$item->setField('content', $this->replaceCodes($text));
			}
		}
	}

	private function replaceCodes($text)
	{
		// The first part keeps examples inside <pre> and <code> as they are
		$pattern = '~<(pre|code)\b.*?</\1>|(?:<p>\s*)?\[arteontool\s+([^\]<>]+)\](?:\s*</p>)?~is';
		$result = preg_replace_callback($pattern, function ($match) {
			return isset($match[2]) ? $this->widget($match[2]) : $match[0];
		}, $text);

		return $result === null ? $text : $result;
	}

	private function widget($code)
	{
		$code = str_replace(array('"', "'", '“', '”'), '', html_entity_decode($code, ENT_QUOTES, 'UTF-8'));
		$words = preg_split('/[\s\x{00A0}]+/u', $code, -1, PREG_SPLIT_NO_EMPTY);
		$slug = strtolower((string) array_shift($words));

		$options = array('lang' => '', 'height' => self::HEIGHT);
		foreach (array_keys($this->dbFields) as $option) {
			$options[$option] = $this->getValue($option);
		}
		foreach ($words as $word) {
			$parts = explode('=', strtolower($word), 2);
			$value = isset($parts[1]) ? $this->checkOption($parts[0], $parts[1]) : null;
			if ($value !== null) {
				$options[$parts[0]] = $value;
			}
		}

		foreach (array($options['lang'], $this->siteLang(), 'en') as $lang) {
			$tool = $this->findTool($lang, $slug);
			if ($tool) {
				return $this->html($lang, $tool, $options);
			}
		}

		return '<!-- ArteonTools: there is no tool with this name -->';
	}

	// Returns the value in its final form or null when it is wrong
	private function checkOption($option, $value)
	{
		$value = is_string($value) ? strtolower(trim($value)) : '';

		if ($option === 'color') {
			$value = ltrim($value, '#');
			return in_array($value, self::COLORS, true) || preg_match('/^[0-9a-f]{6}$/D', $value) ? $value : null;
		}
		if ($option === 'height') {
			return preg_match('/^\d{3,4}$/D', $value) && $value >= 200 && $value <= 3000 ? (int) $value : null;
		}
		if ($option === 'lang') {
			return isset($this->locales()[$value]) ? $value : null;
		}

		return isset(self::CHOICES[$option]) && in_array($value, self::CHOICES[$option], true) ? $value : null;
	}

	private function html($lang, $tool, $options)
	{
		list($slug, $title, $path) = $tool;

		$query = array();
		foreach (array('color' => 'default', 'corners' => 'rounded', 'text' => 'normal', 'theme' => 'light') as $option => $default) {
			if ($options[$option] !== $default) {
				$query[$option] = $options[$option];
			}
		}
		$src = self::ORIGIN . '/embed/' . $lang . '/' . $slug . ($query ? '?' . http_build_query($query, '', '&amp;') : '');

		$border = $options['border'] === 'yes';
		$style = 'display:block;max-width:none;width:' . ($border ? 'calc(100% - 2px)' : '100%') . ';height:' . $options['height'] . 'px;';
		$style .= $border ? 'border:1px solid #c9ccc2;border-radius:' . ($options['corners'] === 'square' ? '0' : '12px') : 'border:0';

		$html  = '<div class="arteontools" lang="' . $lang . '" dir="' . ($lang === 'ar' ? 'rtl' : 'ltr') . '">';
		$html .= '<iframe src="' . $src . '" title="' . Sanitize::html($title) . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $style . '"></iframe>';
		if ($options['credit'] === 'yes') {
			$link = '<a href="' . self::ORIGIN . $path . '">ArteonTools</a>';
			$html .= '<p style="margin:8px 0 0;font-size:14px">' . str_replace('{brand}', $link, Sanitize::html($this->locales()[$lang]['credit'])) . '</p>';
		}

		return $html . '<script src="' . self::ORIGIN . '/embed.js" defer></script></div>';
	}

	private function findTool($lang, $slug)
	{
		if (isset($this->locales()[$lang])) {
			foreach ($this->locales()[$lang]['tools'] as $tool) {
				if ($tool[0] === $slug) {
					return $tool;
				}
			}
		}
		return false;
	}

	private function siteLang()
	{
		global $site;
		$lang = strtolower(substr($site->language(), 0, 2));
		// Bludit names the Greek language file after the country
		return $lang === 'gr' ? 'el' : $lang;
	}

	// Language code => array('credit' => string, 'tools' => array(array(slug, title, path), ...))
	private function locales()
	{
		if ($this->locales === null) {
			$catalog = json_decode(file_get_contents($this->phpPath() . 'catalog.json'), true);
			$this->locales = $catalog['locales'];
		}
		return $this->locales;
	}
}
