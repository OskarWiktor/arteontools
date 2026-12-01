<?php

/**
 * @package     Arteon Tools Widget
 * @copyright   (C) 2026 Arteon
 * @license     GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Arteon\Module\ArteonTools\Site\Helper;

\defined('_JEXEC') or die;

/**
 * Builds the widget HTML: the tool from arteontools.com in a frame and, when
 * the site owner turns it on, a line with a link to the tool page. The rules
 * are the same as in the WordPress plugin and the embed code on the site.
 */
final class WidgetHelper
{
    public const DEFAULT_HEIGHT   = 640;
    public const MIN_HEIGHT       = 200;
    public const MAX_HEIGHT       = 3000;
    public const THEMES           = ['light', 'dark', 'auto'];
    public const COLORS           = ['default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite'];
    public const CORNERS          = ['rounded', 'square'];
    public const TEXT_SIZES       = ['normal', 'large'];
    public const FRAMES           = ['none', 'line'];
    public const FRAME_LINE_COLOR = '#c9ccc2';

    private static ?array $catalog = null;

    /** Reads catalog.json once per request. */
    public static function catalog(): array
    {
        if (self::$catalog === null) {
            $raw     = @file_get_contents(\dirname(__DIR__, 2) . '/catalog.json');
            $decoded = \is_string($raw) ? json_decode($raw, true) : null;

            self::$catalog = \is_array($decoded) && isset($decoded['locales'])
                ? $decoded
                : ['origin' => 'https://arteontools.com', 'brand' => 'Arteon Tools', 'locales' => []];
        }

        return self::$catalog;
    }

    /** Slug, title and page path of a tool in a language, or null. */
    public static function findTool(string $slug, string $lang): ?array
    {
        foreach (self::catalog()['locales'][$lang]['tools'] ?? [] as $tool) {
            if ($tool[0] === $slug) {
                return $tool;
            }
        }

        return null;
    }

    /** The requested language, then the site language, then English, then any language with the tool. */
    public static function resolveLang(string $slug, string $lang, string $siteLang): ?string
    {
        $candidates = array_merge([$lang, $siteLang, 'en'], array_keys(self::catalog()['locales']));

        foreach ($candidates as $candidate) {
            if ($candidate !== '' && self::findTool($slug, $candidate) !== null) {
                return $candidate;
            }
        }

        return null;
    }

    /** Cleans settings; anything unknown falls back to the default. */
    public static function clean(array $raw): array
    {
        $text = static fn (string $key): string => isset($raw[$key]) && \is_scalar($raw[$key])
            ? strtolower(trim((string) $raw[$key]))
            : '';
        $pick = static fn (string $value, array $allowed): string => \in_array($value, $allowed, true) ? $value : $allowed[0];

        $color = ltrim($text('color'), '#');
        $color = preg_match('/^[0-9a-f]{6}$/', $color) ? $color : $pick($text('color'), self::COLORS);

        $height = isset($raw['height']) && is_numeric($raw['height']) ? (int) round((float) $raw['height']) : self::DEFAULT_HEIGHT;
        $lang   = $text('lang');

        return [
            'tool'    => preg_replace('/[^a-z0-9-]/', '', $text('tool')),
            'lang'    => preg_match('/^[a-z]{2}$/', $lang) ? $lang : '',
            'theme'   => $pick($text('theme'), self::THEMES),
            'color'   => $color,
            'corners' => $pick($text('corners'), self::CORNERS),
            'text'    => $pick($text('text'), self::TEXT_SIZES),
            'frame'   => $pick($text('frame'), self::FRAMES),
            'height'  => max(self::MIN_HEIGHT, min(self::MAX_HEIGHT, $height)),
            'credit'  => !empty($raw['credit']),
        ];
    }

    /** Frame address; default values stay out of the query. */
    public static function frameSrc(string $lang, array $atts): string
    {
        $query = array_filter([
            'theme'   => $atts['theme'] !== 'light' ? $atts['theme'] : null,
            'color'   => $atts['color'] !== 'default' ? $atts['color'] : null,
            'corners' => $atts['corners'] !== 'rounded' ? $atts['corners'] : null,
            'text'    => $atts['text'] !== 'normal' ? $atts['text'] : null,
        ]);
        $src = self::catalog()['origin'] . '/embed/' . $lang . '/' . $atts['tool'];

        return $query ? $src . '?' . http_build_query($query) : $src;
    }

    public static function frameStyle(array $atts): string
    {
        $rules = ['display:block', 'width:100%', 'height:' . (int) $atts['height'] . 'px'];

        if ($atts['frame'] === 'line') {
            $rules[] = 'border:1px solid ' . self::FRAME_LINE_COLOR;
            $rules[] = 'border-radius:' . ($atts['corners'] === 'square' ? 0 : 12) . 'px';
        } else {
            $rules[] = 'border:0';
        }

        return implode(';', $rules);
    }

    /** The widget HTML, or an empty string when the tool does not exist. */
    public static function render(array $raw, string $siteLang): string
    {
        $atts = self::clean($raw);
        $lang = $atts['tool'] === '' ? null : self::resolveLang($atts['tool'], $atts['lang'], $siteLang);

        if ($lang === null) {
            return '';
        }

        $catalog = self::catalog();
        $tool    = self::findTool($atts['tool'], $lang);
        $esc     = static fn (string $value): string => htmlspecialchars($value, ENT_QUOTES, 'UTF-8');

        $html = '<iframe src="' . $esc(self::frameSrc($lang, $atts)) . '" title="' . $esc($tool[1])
            . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $esc(self::frameStyle($atts)) . '"></iframe>';

        if ($atts['credit']) {
            $parts = explode('{brand}', $catalog['locales'][$lang]['credit'], 2);
            $link  = '<a href="' . $esc($catalog['origin'] . $tool[2]) . '">' . $esc($catalog['brand']) . '</a>';
            $html .= '<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">'
                . $esc($parts[0]) . $link . $esc($parts[1] ?? '') . '</p>';
        }

        $dir = $lang === 'ar' ? 'rtl' : 'ltr';

        return '<div class="arteon-tools-widget" lang="' . $esc($lang) . '" dir="' . $dir . '">' . $html . '</div>';
    }
}
