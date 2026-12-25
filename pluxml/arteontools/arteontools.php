<?php
if (!defined('PLX_ROOT')) {
	exit;
}

/**
 * Replaces [arteontool px-to-rem] in articles and static pages with a tool from arteontools.com.
 *
 * A code can change the look set in the settings:
 * [arteontool px-to-rem lang=de theme=dark color=1a73e8 corners=square text=large border=yes credit=no height=640]
 */
class arteontools extends plxPlugin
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

	private $siteLang;
	private $locales = null;

	public function __construct($default_lang)
	{
		parent::__construct($default_lang);
		// PluXml changes default_lang to French when a translation is missing
		$this->siteLang = $default_lang;

		$this->setConfigProfil(PROFIL_ADMIN);
		$this->addHook('plxMotorDemarrageEnd', 'plxMotorDemarrageEnd');
		$this->addHook('plxShowStaticContent', 'plxShowStaticContent');
		$this->addHook('plxFeedRssArticlesXml', 'plxFeedRssArticlesXml');
	}

	// Hooks print code that PluXml runs in its own method

	public function plxMotorDemarrageEnd()
	{
		echo '<?php $this->plxPlugins->aPlugins["arteontools"]->replaceInArticles($this->plxRecord_arts); ?>';
	}

	public function plxShowStaticContent()
	{
		echo '<?php $output = $this->plxMotor->plxPlugins->aPlugins["arteontools"]->replaceCodes($output); ?>';
	}

	// Feed readers do not show iframes, so the codes disappear there
	public function plxFeedRssArticlesXml()
	{
		echo '<?php $entry = $this->plxPlugins->aPlugins["arteontools"]->removeCodes($entry); ?>';
	}

	public function replaceInArticles($articles)
	{
		if (!is_object($articles) || !is_array($articles->result)) {
			return;
		}
		foreach ($articles->result as $i => $article) {
			foreach (array('chapo', 'content') as $field) {
				if (isset($article[$field])) {
					$articles->result[$i][$field] = $this->replaceCodes($article[$field]);
				}
			}
		}
	}

	// Saves only correct values, so a wrong one leaves the previous setting
	public function saveSettings($values)
	{
		foreach (array_merge(array('color'), array_keys(self::CHOICES)) as $option) {
			$value = isset($values[$option]) ? $this->checkOption($option, $values[$option]) : null;
			if ($value !== null) {
				$this->setParam($option, $value, 'string');
			}
		}
		$this->saveParams();
	}

	public function value($option)
	{
		$value = $this->checkOption($option, $this->getParam($option));
		if ($value !== null) {
			return $value;
		}
		return $option === 'color' ? self::COLORS[0] : self::CHOICES[$option][0];
	}

	// Tools in the language of the site: array(array(slug, title, path), ...)
	public function tools()
	{
		$locales = $this->locales();
		return isset($locales[$this->siteLang]) ? $locales[$this->siteLang]['tools'] : $locales['en']['tools'];
	}

	public function replaceCodes($text)
	{
		if (strpos($text, '[arteontool ') === false) {
			return $text;
		}
		// The first part keeps examples inside <pre> and <code> as they are
		$pattern = '~<(pre|code)\b.*?</\1>|(?:<p>\s*)?\[arteontool\s+([^\]<>]+)\](?:\s*</p>)?~is';
		$result = preg_replace_callback($pattern, function ($match) {
			return isset($match[2]) ? $this->widget($match[2]) : $match[0];
		}, $text);

		return $result === null ? $text : $result;
	}

	// The feed has its HTML escaped
	public function removeCodes($text)
	{
		$pattern = '~&lt;(pre|code)\b.*?&lt;/\1&gt;(*SKIP)(*FAIL)|&lt;p&gt;\s*\[arteontool\s+[^\]<>]+\]\s*&lt;/p&gt;|\[arteontool\s+[^\]<>]+\]~is';
		$result = preg_replace($pattern, '', $text);

		return $result === null ? $text : $result;
	}

	private function widget($code)
	{
		$code = str_replace(array('"', "'", '“', '”'), '', html_entity_decode($code, ENT_QUOTES, 'UTF-8'));
		$words = preg_split('/[\s\x{00A0}]+/u', $code, -1, PREG_SPLIT_NO_EMPTY);
		$slug = strtolower((string) array_shift($words));

		$options = array('lang' => '', 'height' => self::HEIGHT);
		foreach (array_merge(array('color'), array_keys(self::CHOICES)) as $option) {
			$options[$option] = $this->value($option);
		}
		foreach ($words as $word) {
			$parts = explode('=', strtolower($word), 2);
			$value = isset($parts[1]) ? $this->checkOption($parts[0], $parts[1]) : null;
			if ($value !== null) {
				$options[$parts[0]] = $value;
			}
		}

		foreach (array($options['lang'], $this->siteLang, 'en') as $lang) {
			$tool = $this->findTool($lang, $slug);
			if ($tool) {
				return $this->html($lang, $tool, $options);
			}
		}

		return '<!-- ArteonTools: there is no tool with this name -->';
	}

	// Returns the value in its final form or null when it is wrong
	public function checkOption($option, $value)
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
		$html .= '<iframe src="' . $src . '" title="' . plxUtils::strCheck($title) . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $style . '"></iframe>';
		if ($options['credit'] === 'yes') {
			$link = '<a href="' . self::ORIGIN . $path . '">ArteonTools</a>';
			$html .= '<p style="margin:8px 0 0;font-size:14px">' . str_replace('{brand}', $link, plxUtils::strCheck($this->locales()[$lang]['credit'])) . '</p>';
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

	// Language code => array('credit' => string, 'tools' => array(array(slug, title, path), ...))
	private function locales()
	{
		if ($this->locales === null) {
			$catalog = json_decode(file_get_contents(__DIR__ . '/catalog.json'), true);
			$this->locales = $catalog['locales'];
		}
		return $this->locales;
	}
}
