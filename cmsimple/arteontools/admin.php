<?php

if (!defined('CMSIMPLE_XH_VERSION') || !defined('XH_ADM') || !XH_ADM) {
    header('HTTP/1.1 403 Forbidden');
    exit;
}

XH_registerStandardPluginMenuItems(true);

if (XH_wantsPluginAdministration('arteontools')) {
    $o .= print_plugin_admin('on');
    if ($admin === '' || $admin === 'plugin_main') {
        $o .= Arteontools_list();
    } else {
        $o .= plugin_admin_common();
    }
}

/**
 * Lists the tools in the language of the site with a ready code for each.
 *
 * @return string HTML
 */
function Arteontools_list()
{
    global $sl, $plugin_tx, $pth;

    $text = $plugin_tx['arteontools'];
    $locales = Arteontools_locales();
    $lang = isset($locales[$sl]) ? $sl : 'en';

    $html = '<h1>ArteonTools ' . ARTEONTOOLS_VERSION . '</h1>'
        . '<p>' . XH_hsc($text['intro']) . '</p>'
        . '<p><label>' . XH_hsc($text['search']) . ' <input type="search" id="arteontools_search" autocomplete="off"></label></p>'
        . '<table class="xh_table" id="arteontools_list"><thead><tr><th>' . XH_hsc($text['tool']) . '</th><th>' . XH_hsc($text['code']) . '</th></tr></thead><tbody>';
    foreach ($locales[$lang]['tools'] as $tool) {
        $html .= '<tr><td><a href="' . ARTEONTOOLS_ORIGIN . $tool[2] . '" target="_blank" rel="noopener">' . XH_hsc($tool[1]) . '</a></td>'
            . "<td><code>{{{arteontools('" . $tool[0] . "')}}}</code></td></tr>";
    }
    return $html . '</tbody></table>'
        . '<p id="arteontools_empty" hidden>' . XH_hsc($text['no_results']) . '</p>'
        . '<script src="' . $pth['folder']['plugins'] . 'arteontools/admin.js"></script>';
}
