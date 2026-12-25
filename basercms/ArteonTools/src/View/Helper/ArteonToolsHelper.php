<?php

namespace ArteonTools\View\Helper;

use ArteonTools\Catalog;
use Cake\Core\Configure;
use Cake\View\Helper;

class ArteonToolsHelper extends Helper
{
    public const ORIGIN = 'https://arteontools.com';
    public const HEIGHT = 640;
    public const COLORS = ['default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite'];

    // The first value is the default one
    public const CHOICES = [
        'theme' => ['light', 'dark', 'auto'],
        'corners' => ['rounded', 'square'],
        'text' => ['normal', 'large'],
        'border' => ['no', 'yes'],
        'credit' => ['no', 'yes'],
    ];

    /**
     * The short code [ArteonTools.tool px-to-rem,lang|en,theme|dark] passes ['lang' => 'en'], ['theme' => 'dark']
     */
    public function tool(mixed $slug = '', mixed ...$pairs): string
    {
        $slug = is_string($slug) ? strtolower(trim($slug)) : '';
        $options = ['lang' => '', 'color' => self::COLORS[0], 'height' => self::HEIGHT] + array_map('current', self::CHOICES);

        foreach (array_filter($pairs, 'is_array') as $pair) {
            foreach ($pair as $option => $value) {
                $option = strtolower(trim((string)$option));
                $options[$option] = $this->checkOption($option, $value) ?? $options[$option] ?? null;
            }
        }

        foreach ([$options['lang'], $this->siteLang(), 'en'] as $lang) {
            $tool = Catalog::find($lang, $slug);
            if ($tool) {
                return $this->html($lang, $tool, $options);
            }
        }

        return '<!-- ArteonTools: there is no tool with this name -->';
    }

    /**
     * baserCMS leaves the language of a Japanese site empty
     */
    private function siteLang(): string
    {
        $site = $this->getView()->getRequest()->getAttribute('currentSite');
        return ($site?->lang ? Configure::read('BcLang.' . $site->lang . '.langs.0') : null) ?? 'ja';
    }

    /**
     * Returns the value in its final form or null when it is wrong
     */
    private function checkOption(string $option, mixed $value): string|int|null
    {
        $value = is_string($value) ? strtolower(trim($value)) : '';

        switch ($option) {
            case 'color':
                $value = ltrim($value, '#');
                return in_array($value, self::COLORS, true) || preg_match('/^[0-9a-f]{6}$/D', $value) ? $value : null;
            case 'height':
                return preg_match('/^\d{3,4}$/D', $value) && $value >= 200 && $value <= 3000 ? (int)$value : null;
            case 'lang':
                return isset(Catalog::locales()[$value]) ? $value : null;
            default:
                return in_array($value, self::CHOICES[$option] ?? [], true) ? $value : null;
        }
    }

    private function html(string $lang, array $tool, array $options): string
    {
        [$slug, $title, $path] = $tool;

        $query = [];
        foreach (['color' => 'default', 'corners' => 'rounded', 'text' => 'normal', 'theme' => 'light'] as $option => $default) {
            if ($options[$option] !== $default) {
                $query[$option] = $options[$option];
            }
        }
        $src = self::ORIGIN . '/embed/' . $lang . '/' . $slug . ($query ? '?' . http_build_query($query) : '');

        $border = $options['border'] === 'yes';
        $style = 'display:block;max-width:none;width:' . ($border ? 'calc(100% - 2px)' : '100%') . ';height:' . $options['height'] . 'px;';
        $style .= $border ? 'border:1px solid #c9ccc2;border-radius:' . ($options['corners'] === 'square' ? '0' : '12px') : 'border:0';

        $html = '<div class="arteontools" lang="' . $lang . '" dir="' . ($lang === 'ar' ? 'rtl' : 'ltr') . '">';
        $html .= '<iframe src="' . h($src) . '" title="' . h($title) . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $style . '"></iframe>';
        if ($options['credit'] === 'yes') {
            $link = '<a href="' . self::ORIGIN . $path . '">ArteonTools</a>';
            $html .= '<p style="margin:8px 0 0;font-size:14px">' . str_replace('{brand}', $link, h(Catalog::locales()[$lang]['credit'])) . '</p>';
        }

        return $html . '<script src="' . self::ORIGIN . '/embed.js" defer></script></div>';
    }
}
