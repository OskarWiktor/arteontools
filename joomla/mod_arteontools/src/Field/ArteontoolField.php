<?php

/**
 * @package     Arteon Tools Widget
 * @copyright   (C) 2026 Arteon
 * @license     GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Arteon\Module\ArteonTools\Site\Field;

use Arteon\Module\ArteonTools\Site\Helper\WidgetHelper;
use Joomla\CMS\Factory;
use Joomla\CMS\Form\Field\ListField;
use Joomla\CMS\HTML\HTMLHelper;

\defined('_JEXEC') or die;

/**
 * List of tools, named in the administrator language when the tool has it,
 * then in English.
 */
class ArteontoolField extends ListField
{
    protected $type = 'Arteontool';

    protected function getOptions()
    {
        $locales  = WidgetHelper::catalog()['locales'];
        $userLang = substr((string) Factory::getApplication()->getLanguage()->getTag(), 0, 2);
        // Later languages overwrite earlier ones, so English and then the
        // administrator language go last.
        $order    = array_merge(array_diff(array_keys($locales), ['en', $userLang]), ['en', $userLang]);
        $names    = [];

        foreach ($order as $lang) {
            foreach ($locales[$lang]['tools'] ?? [] as $tool) {
                $names[$tool[0]] = $tool[1];
            }
        }

        natcasesort($names);
        $options = [];

        foreach ($names as $slug => $name) {
            $options[] = HTMLHelper::_('select.option', $slug, $name);
        }

        return array_merge(parent::getOptions(), $options);
    }
}
