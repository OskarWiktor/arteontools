<?php

namespace ArteonTools;

class Catalog
{
    private static ?array $locales = null;

    /**
     * @return array language code => ['credit' => string, 'tools' => [[slug, title, path], ...]]
     */
    public static function locales(): array
    {
        return self::$locales ??= json_decode(
            file_get_contents(dirname(__DIR__) . '/config/catalog.json'),
            true
        )['locales'];
    }

    public static function find(string $lang, string $slug): ?array
    {
        foreach (self::locales()[$lang]['tools'] ?? [] as $tool) {
            if ($tool[0] === $slug) {
                return $tool;
            }
        }
        return null;
    }
}
