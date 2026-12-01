<?php

/**
 * @package     Arteon Tools Widget
 * @copyright   (C) 2026 Arteon
 * @license     GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Arteon\Module\ArteonTools\Site\Dispatcher;

use Arteon\Module\ArteonTools\Site\Helper\WidgetHelper;
use Joomla\CMS\Dispatcher\AbstractModuleDispatcher;

\defined('_JEXEC') or die;

/**
 * Gives the layout the ready widget HTML.
 */
class Dispatcher extends AbstractModuleDispatcher
{
    /** A module with an unknown tool shows nothing, not even its title. */
    public function dispatch()
    {
        if ($this->getLayoutData()['widget'] === '') {
            return;
        }

        parent::dispatch();
    }

    protected function getLayoutData(): array
    {
        $data     = parent::getLayoutData();
        $params   = $data['params'];
        $siteLang = substr((string) $this->getApplication()->getLanguage()->getTag(), 0, 2);
        $color    = $params->get('color', 'default');

        $data['widget'] = WidgetHelper::render(
            [
                'tool'    => $params->get('tool', 'px-to-rem'),
                'lang'    => $params->get('lang', ''),
                'theme'   => $params->get('theme', 'light'),
                'color'   => $color === 'custom' ? $params->get('custom_color', 'default') : $color,
                'corners' => $params->get('corners', 'rounded'),
                'text'    => $params->get('text', 'normal'),
                'frame'   => $params->get('frame', 'none'),
                'height'  => $params->get('height', 640),
                'credit'  => (string) $params->get('credit', '0') === '1',
            ],
            $siteLang
        );

        return $data;
    }
}
