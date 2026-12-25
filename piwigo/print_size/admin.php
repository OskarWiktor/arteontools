<?php
defined('PRINT_SIZE_PATH') or die('Hacking attempt!');

check_status(ACCESS_ADMINISTRATOR);
load_language('plugin.lang', PRINT_SIZE_PATH);

$settings = print_size_settings();
$form = array('dpi' => array_pad($settings['dpi'], 2, ''), 'unit' => $settings['unit']);

if (isset($_POST['save']))
{
  check_pwg_token();

  $first = isset($_POST['dpi_first']) ? $_POST['dpi_first'] : '';
  $second = isset($_POST['dpi_second']) ? $_POST['dpi_second'] : '';
  $unit = isset($_POST['unit']) ? $_POST['unit'] : '';
  list($new_settings, $error) = PrintSize::read_form($first, $second, $unit);

  if ($error === null)
  {
    conf_update_param('print_size', $new_settings, true);
    $page['infos'][] = l10n('Your configuration settings are saved');
    $form = array('dpi' => array_pad($new_settings['dpi'], 2, ''), 'unit' => $new_settings['unit']);
  }
  else
  {
    $page['errors'][] = $error;
    $form = array(
      'dpi' => array(is_string($first) ? stripslashes($first) : '', is_string($second) ? stripslashes($second) : ''),
      'unit' => in_array($unit, PrintSize::UNITS, true) ? $unit : 'auto',
      );
  }
}

$template->assign(array(
  'PRINT_SIZE' => $form,
  'PRINT_SIZE_UNITS' => array(
    'auto' => l10n('Inches in American English, centimetres in other languages'),
    'cm' => l10n('Centimetres'),
    'in' => l10n('Inches'),
    ),
  'PRINT_SIZE_MIN' => PrintSize::MIN_DPI,
  'PRINT_SIZE_MAX' => PrintSize::MAX_DPI,
  'PWG_TOKEN' => get_pwg_token(),
  ));
$template->set_filename('print_size_admin', realpath(PRINT_SIZE_PATH . 'template/admin.tpl'));
$template->assign_var_from_handle('ADMIN_CONTENT', 'print_size_admin');
