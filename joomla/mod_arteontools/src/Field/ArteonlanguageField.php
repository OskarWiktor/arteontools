<?php

/**
 * @package     Arteon Tools Widget
 * @copyright   (C) 2026 Arteon
 * @license     GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Arteon\Module\ArteonTools\Site\Field;

use Arteon\Module\ArteonTools\Site\Helper\WidgetHelper;
use Joomla\CMS\Form\Field\ListField;
use Joomla\CMS\HTML\HTMLHelper;
use Joomla\CMS\Language\Text;

\defined('_JEXEC') or die;

/**
 * Languages the widgets exist in, with "same as the site" first.
 */
class ArteonlanguageField extends ListField
{
    protected $type = 'Arteonlanguage';

    private const NAMES = [
        'pl' => 'Polski', 'en' => 'English', 'de' => 'Deutsch', 'es' => 'Español', 'fr' => 'Français',
        'pt' => 'Português', 'it' => 'Italiano', 'cs' => 'Čeština', 'ar' => 'العربية', 'id' => 'Bahasa Indonesia',
        'tr' => 'Türkçe', 'el' => 'Ελληνικά', 'uk' => 'Українська', 'ro' => 'Română', 'th' => 'ไทย',
        'ja' => '日本語', 'vi' => 'Tiếng Việt', 'hi' => 'हिन्दी',
    ];

    protected function getOptions()
    {
        $options = [HTMLHelper::_('select.option', '', Text::_('MOD_ARTEONTOOLS_LANGUAGE_SITE'))];

        foreach (array_keys(WidgetHelper::catalog()['locales']) as $code) {
            $options[] = HTMLHelper::_('select.option', $code, self::NAMES[$code] ?? $code);
        }

        return array_merge(parent::getOptions(), $options);
    }
}
