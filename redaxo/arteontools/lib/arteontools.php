<?php

/**
 * Replaces [arteontool px-to-rem] in the content of articles with a tool from arteontools.com.
 *
 * A code can change the look set in the settings:
 * [arteontool px-to-rem lang=de theme=dark color=1a73e8 corners=square text=large border=yes credit=no height=640]
 */
class arteontools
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

    private static $locales = null;

    public static function replaceCodes($text)
    {
        if (strpos($text, '[arteontool ') === false) {
            return $text;
        }
        // The first part keeps examples inside <pre> and <code> as they are
        $pattern = '~<(pre|code)\b.*?</\1>|(?:<p>\s*)?\[arteontool\s+([^\]<>]+)\](?:\s*</p>)?~is';
        $result = preg_replace_callback($pattern, static function ($match) {
            return isset($match[2]) ? self::widget($match[2]) : $match[0];
        }, $text);

        return $result === null ? $text : $result;
    }

    private static function widget($code)
    {
        $code = str_replace(array('"', "'", '“', '”'), '', html_entity_decode($code, ENT_QUOTES, 'UTF-8'));
        $words = preg_split('/[\s\x{00A0}]+/u', $code, -1, PREG_SPLIT_NO_EMPTY);
        $slug = strtolower((string) array_shift($words));

        $options = array('lang' => '', 'height' => self::HEIGHT);
        foreach (array_merge(array('color'), array_keys(self::CHOICES)) as $option) {
            $options[$option] = self::value($option);
        }
        foreach ($words as $word) {
            $parts = explode('=', strtolower($word), 2);
            $value = isset($parts[1]) ? self::checkOption($parts[0], $parts[1]) : null;
            if ($value !== null) {
                $options[$parts[0]] = $value;
            }
        }

        foreach (array($options['lang'], self::siteLang(), 'en') as $lang) {
            $tool = self::findTool($lang, $slug);
            if ($tool) {
                return self::html($lang, $tool, $options);
            }
        }

        return '<!-- ArteonTools: there is no tool with this name -->';
    }

    // Returns the value in its final form or null when it is wrong
    public static function checkOption($option, $value)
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
            return isset(self::locales()[$value]) ? $value : null;
        }

        return isset(self::CHOICES[$option]) && in_array($value, self::CHOICES[$option], true) ? $value : null;
    }

    private static function html($lang, $tool, $options)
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
        $html .= '<iframe src="' . $src . '" title="' . rex_escape($title) . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $style . '"></iframe>';
        if ($options['credit'] === 'yes') {
            $link = '<a href="' . self::ORIGIN . $path . '">ArteonTools</a>';
            $html .= '<p style="margin:8px 0 0;font-size:14px">' . str_replace('{brand}', $link, rex_escape(self::locales()[$lang]['credit'])) . '</p>';
        }

        return $html . '<script src="' . self::ORIGIN . '/embed.js" defer></script></div>';
    }

    private static function findTool($lang, $slug)
    {
        if (isset(self::locales()[$lang])) {
            foreach (self::locales()[$lang]['tools'] as $tool) {
                if ($tool[0] === $slug) {
                    return $tool;
                }
            }
        }
        return false;
    }

    // The saved setting or the default when somebody changed it to a wrong value
    private static function value($option)
    {
        $default = $option === 'color' ? self::COLORS[0] : self::CHOICES[$option][0];
        return self::checkOption($option, rex_config::get('arteontools', $option, $default)) ?? $default;
    }

    private static function siteLang()
    {
        return strtolower(substr(rex_clang::getCurrent()->getCode(), 0, 2));
    }

    // Tools in the language of the backend: slug => title
    public static function toolNames()
    {
        $locales = self::locales();
        $lang = substr(rex_i18n::getLocale(), 0, 2);
        return array_column($locales[isset($locales[$lang]) ? $lang : 'en']['tools'], 1, 0);
    }

    // Language code => array('credit' => string, 'tools' => array(array(slug, title, path), ...))
    private static function locales()
    {
        if (self::$locales === null) {
            $catalog = json_decode(file_get_contents(rex_addon::get('arteontools')->getPath('catalog.json')), true);
            self::$locales = $catalog['locales'];
        }
        return self::$locales;
    }
}
