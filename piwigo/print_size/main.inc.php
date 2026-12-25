<?php
/*
Plugin Name: Print Size
Version: 16.a
Description: Shows how large each photo can be printed, its aspect ratio and megapixels
Plugin URI: auto
Author: ArteonTools
Author URI: https://arteontools.com
Has Settings: true
*/

defined('PHPWG_ROOT_PATH') or die('Hacking attempt!');

define('PRINT_SIZE_ID', basename(dirname(__FILE__)));
define('PRINT_SIZE_PATH', PHPWG_PLUGINS_PATH . PRINT_SIZE_ID . '/');

require_once(PRINT_SIZE_PATH . 'include/PrintSize.php');

add_event_handler('loc_end_picture', 'print_size_add_to_picture');

/** Adds the lines to the "Dimensions" field and shows it, because a new gallery has it hidden. */
function print_size_add_to_picture()
{
  global $template, $picture, $user;

  $dimensions = $template->get_template_vars('INFO_DIMENSIONS');
  if (empty($dimensions))
  {
    return;
  }

  load_language('plugin.lang', PRINT_SIZE_PATH);

  $print_size = new PrintSize(
    (int) $picture['current']['width'],
    (int) $picture['current']['height'],
    l10n('print_size_decimal_separator')
    );
  $display_info = (array) $template->get_template_vars('display_info');
  $display_info['dimensions'] = true;
  $template->assign('display_info', $display_info);

  $lines = $print_size->describe(print_size_settings(), $user['language']);
  $template->assign('INFO_DIMENSIONS', $dimensions . '<br>' . implode('<br>', array_map('htmlspecialchars', $lines)));
}

/** Returns the saved settings, with the default for anything missing. */
function print_size_settings()
{
  global $conf;

  $saved = isset($conf['print_size']) ? safe_unserialize($conf['print_size']) : array();
  return array_merge(PrintSize::DEFAULTS, is_array($saved) ? $saved : array());
}
