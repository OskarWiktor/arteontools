<?php

/**
 * Free tools from arteontools.com on the pages of CMSimple_XH.
 *
 * {{{arteontools('px-to-rem')}}}
 * {{{arteontools('px-to-rem', 'lang=de theme=dark color=1a73e8 corners=square text=large border=yes credit=no height=640')}}}
 */

if (!defined('CMSIMPLE_XH_VERSION')) {
    header('HTTP/1.1 403 Forbidden');
    exit;
}

const ARTEONTOOLS_VERSION = '1.0.0';
const ARTEONTOOLS_ORIGIN = 'https://arteontools.com';
const ARTEONTOOLS_COLORS = array('default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite');
const ARTEONTOOLS_CHOICES = array(
    'theme' => array('light', 'dark', 'auto'),
    'corners' => array('rounded', 'square'),
    'text' => array('normal', 'large'),
    'border' => array('no', 'yes'),
    'credit' => array('no', 'yes'),
);

/**
 * Language code => array('credit' => string, 'tools' => array(array(slug, title, path), ...))
 *
 * @return array
 */
function Arteontools_locales()
{
    static $locales = null;

    if ($locales === null) {
        $catalog = json_decode((string) file_get_contents(__DIR__ . '/catalog.json'), true);
        $locales = isset($catalog['locales']) ? $catalog['locales'] : array();
    }
    return $locales;
}

/**
 * Returns the value in its final form or null when it is wrong.
 *
 * @param string $option Name of the option.
 * @param mixed  $value  Value written by the editor of the page.
 *
 * @return string|int|null
 */
function Arteontools_checkOption($option, $value)
{
    $value = is_scalar($value) ? strtolower(trim((string) $value)) : '';

    if ($option === 'color') {
        $value = ltrim($value, '#');
        return in_array($value, ARTEONTOOLS_COLORS, true) || preg_match('/^[0-9a-f]{6}$/D', $value) ? $value : null;
    }
    if ($option === 'height') {
        return preg_match('/^\d{3,4}$/D', $value) && $value >= 200 && $value <= 3000 ? (int) $value : null;
    }
    if ($option === 'lang') {
        $locales = Arteontools_locales();
        return isset($locales[$value]) ? $value : null;
    }
    return isset(ARTEONTOOLS_CHOICES[$option]) && in_array($value, ARTEONTOOLS_CHOICES[$option], true) ? $value : null;
}

/**
 * Finds a tool by its name in one language.
 *
 * @param string $lang Language code.
 * @param string $slug Name of the tool.
 *
 * @return array|null
 */
function Arteontools_find($lang, $slug)
{
    $locales = Arteontools_locales();
    if (isset($locales[$lang])) {
        foreach ($locales[$lang]['tools'] as $tool) {
            if ($tool[0] === $slug) {
                return $tool;
            }
        }
    }
    return null;
}

/**
 * Shows a tool on a page.
 *
 * @param mixed $name    Name of the tool, for example px-to-rem.
 * @param mixed $options Changes to the default look, for example "theme=dark height=700".
 *
 * @return string HTML
 */
function arteontools($name = '', $options = '')
{
    global $sl, $plugin_cf, $plugin_tx;

    $slug = is_scalar($name) ? strtolower(trim((string) $name)) : '';
    $settings = array('lang' => '', 'height' => 640, 'color' => 'default');
    foreach (ARTEONTOOLS_CHOICES as $option => $values) {
        $settings[$option] = $values[0];
    }

    $changes = isset($plugin_cf['arteontools']) ? $plugin_cf['arteontools'] : array();
    if (is_scalar($options)) {
        foreach (preg_split('/[\s,;]+/', (string) $options, -1, PREG_SPLIT_NO_EMPTY) as $word) {
            $parts = explode('=', strtolower($word), 2);
            // A wrong value leaves the setting from the configuration
            if (isset($parts[1]) && Arteontools_checkOption($parts[0], $parts[1]) !== null) {
                $changes[$parts[0]] = $parts[1];
            }
        }
    }
    foreach ($settings as $option => $default) {
        $value = isset($changes[$option]) ? Arteontools_checkOption($option, $changes[$option]) : null;
        if ($value !== null) {
            $settings[$option] = $value;
        }
    }

    foreach (array($settings['lang'], $sl, 'en') as $lang) {
        $tool = Arteontools_find($lang, $slug);
        if ($tool !== null) {
            return Arteontools_html($lang, $tool, $settings);
        }
    }
    // Visitors see nothing, the administrator sees what is wrong
    return defined('XH_ADM') && XH_ADM
        ? XH_message('warning', $plugin_tx['arteontools']['unknown_tool'], $slug)
        : '';
}

/**
 * Builds the frame with the tool.
 *
 * @param string $lang     Language code.
 * @param array  $tool     Slug, title and path of the tool.
 * @param array  $settings Checked settings.
 *
 * @return string HTML
 */
function Arteontools_html($lang, array $tool, array $settings)
{
    list($slug, $title, $path) = $tool;

    $query = array();
    foreach (array('color' => 'default', 'corners' => 'rounded', 'text' => 'normal', 'theme' => 'light') as $option => $default) {
        if ($settings[$option] !== $default) {
            $query[$option] = $settings[$option];
        }
    }
    $src = ARTEONTOOLS_ORIGIN . '/embed/' . $lang . '/' . $slug . ($query ? '?' . http_build_query($query, '', '&amp;') : '');

    $border = $settings['border'] === 'yes';
    $style = 'display:block;max-width:none;width:' . ($border ? 'calc(100% - 2px)' : '100%') . ';height:' . $settings['height'] . 'px;'
        . ($border ? 'border:1px solid #c9ccc2;border-radius:' . ($settings['corners'] === 'square' ? '0' : '12px') : 'border:0');

    $html = '<div class="arteontools" lang="' . $lang . '" dir="' . ($lang === 'ar' ? 'rtl' : 'ltr') . '">'
        . '<iframe src="' . $src . '" title="' . XH_hsc($title) . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $style . '"></iframe>';
    if ($settings['credit'] === 'yes') {
        $locales = Arteontools_locales();
        $link = '<a href="' . ARTEONTOOLS_ORIGIN . $path . '">ArteonTools</a>';
        $html .= '<p style="margin:8px 0 0;font-size:14px">' . str_replace('{brand}', $link, XH_hsc($locales[$lang]['credit'])) . '</p>';
    }
    return $html . '<script src="' . ARTEONTOOLS_ORIGIN . '/embed.js" defer></script></div>';
}
