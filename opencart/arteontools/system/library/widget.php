<?php
namespace Opencart\System\Library\Extension\Arteontools;
/**
 * Checks the settings of one widget and works out its address and look.
 *
 * Shared by the admin form and the storefront, so both read the same rules.
 */
class Widget {
	public const ORIGIN = 'https://arteontools.com';
	public const BRAND = 'ArteonTools';
	public const HEIGHT_MIN = 200;
	public const HEIGHT_MAX = 3000;
	public const HEIGHT_DEFAULT = 640;

	/** Options with a fixed list of values. The first value is the default. */
	public const CHOICES = [
		'theme'   => ['light', 'dark', 'auto'],
		'color'   => ['default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite'],
		'corners' => ['rounded', 'square'],
		'text'    => ['normal', 'large']
	];

	/** @var array<string, mixed>|null */
	private static ?array $catalog = null;

	/**
	 * @return array<string, mixed> language code => ['credit' => string, 'tools' => [[slug, title, path], ...]]
	 */
	public static function getLocales(): array {
		if (self::$catalog === null) {
			$catalog = json_decode((string)file_get_contents(__DIR__ . '/catalog.json'), true);

			self::$catalog = $catalog['locales'] ?? [];
		}

		return self::$catalog;
	}

	/**
	 * @return array{slug: string, title: string, path: string}|null
	 */
	public static function getTool(string $locale, string $slug): ?array {
		foreach (self::getLocales()[$locale]['tools'] ?? [] as [$tool_slug, $title, $path]) {
			if ($tool_slug === $slug) {
				return ['slug' => $slug, 'title' => $title, 'path' => $path];
			}
		}

		return null;
	}

	/**
	 * Picks the language of the widget: the chosen one, then the language of the store, then English.
	 */
	public static function pickLocale(string $slug, string $chosen, string $store_language): string {
		foreach ([$chosen, substr(strtolower($store_language), 0, 2), 'en'] as $locale) {
			if ($locale !== '' && self::getTool($locale, $slug)) {
				return $locale;
			}
		}

		return '';
	}

	/**
	 * Returns the keys of the settings that are wrong.
	 *
	 * @param array<string, mixed> $setting
	 *
	 * @return array<int, string>
	 */
	public static function validate(array $setting): array {
		$errors = [];

		$locale = self::text($setting, 'locale');

		if ($locale !== '' && !isset(self::getLocales()[$locale])) {
			$errors[] = 'locale';
		}

		if (self::pickLocale(self::text($setting, 'tool'), $locale, 'en') === '') {
			$errors[] = 'tool';
		}

		foreach (self::CHOICES as $name => $values) {
			$value = self::text($setting, $name);

			if ($value !== '' && !in_array($value, $values, true) && !($name === 'color' && $value === 'custom')) {
				$errors[] = $name;
			}
		}

		if (self::text($setting, 'color') === 'custom' && self::hex($setting) === '') {
			$errors[] = 'hex';
		}

		if (!self::height($setting)) {
			$errors[] = 'height';
		}

		return $errors;
	}

	/**
	 * Builds the data for the storefront template. Returns an empty array when the tool does not exist.
	 *
	 * @param array<string, mixed> $setting
	 *
	 * @return array<string, mixed>
	 */
	public static function build(array $setting, string $store_language): array {
		$slug = self::text($setting, 'tool');
		$locale = self::pickLocale($slug, self::text($setting, 'locale'), $store_language);

		if ($locale === '') {
			return [];
		}

		$tool = self::getTool($locale, $slug);
		$query = [];

		foreach (self::CHOICES as $name => $values) {
			$value = self::text($setting, $name);

			if ($name === 'color' && $value === 'custom') {
				$value = self::hex($setting);
			} elseif (!in_array($value, array_slice($values, 1), true)) {
				$value = '';
			}

			if ($value !== '') {
				$query[$name] = $value;
			}
		}

		ksort($query);

		$border = !empty($setting['border']);
		$style = 'display:block;width:' . ($border ? 'calc(100% - 2px)' : '100%') . ';height:' . (self::height($setting) ?: self::HEIGHT_DEFAULT) . 'px;';
		$style .= $border ? 'border:1px solid #c9ccc2;border-radius:' . (($query['corners'] ?? '') === 'square' ? '0' : '12px') : 'border:0';

		$credit = explode('{brand}', self::getLocales()[$locale]['credit'], 2);

		return [
			'locale'        => $locale,
			'direction'     => $locale === 'ar' ? 'rtl' : 'ltr',
			'src'           => self::ORIGIN . '/embed/' . $locale . '/' . $slug . ($query ? '?' . http_build_query($query) : ''),
			'script'        => self::ORIGIN . '/embed.js',
			'title'         => $tool['title'],
			'style'         => $style,
			'credit'        => !empty($setting['credit']),
			'credit_before' => $credit[0],
			'credit_after'  => $credit[1] ?? '',
			'brand'         => self::BRAND,
			'link'          => self::ORIGIN . $tool['path']
		];
	}

	/**
	 * @param array<string, mixed> $setting
	 */
	private static function text(array $setting, string $name): string {
		return isset($setting[$name]) && is_scalar($setting[$name]) ? strtolower(trim((string)$setting[$name])) : '';
	}

	/**
	 * @param array<string, mixed> $setting
	 */
	private static function hex(array $setting): string {
		return preg_match('/^#?([0-9a-f]{6})$/', self::text($setting, 'hex'), $match) ? $match[1] : '';
	}

	/**
	 * @param array<string, mixed> $setting
	 */
	private static function height(array $setting): int {
		$value = self::text($setting, 'height');

		if (!preg_match('/^\d{3,4}$/', $value)) {
			return 0;
		}

		$height = (int)$value;

		return $height >= self::HEIGHT_MIN && $height <= self::HEIGHT_MAX ? $height : 0;
	}
}
