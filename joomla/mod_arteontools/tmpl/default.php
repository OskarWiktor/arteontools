<?php

/**
 * @package     Arteon Tools Widget
 * @copyright   (C) 2026 Arteon
 * @license     GNU General Public License version 2 or later; see LICENSE.txt
 */

\defined('_JEXEC') or die;

/** @var string $widget HTML from WidgetHelper::render(), already escaped. */
if ($widget === '') {
    return;
}

$app->getDocument()->getWebAssetManager()
    ->registerAndUseScript('mod_arteontools.resize', 'mod_arteontools/resize.js', [], ['defer' => true]);

echo $widget;
