<?php
defined('PHPWG_ROOT_PATH') or die('Hacking attempt!');

class print_size_maintain extends PluginMaintain
{
  public function install($plugin_version, &$errors = array())
  {
    global $conf;

    if (!isset($conf['print_size']))
    {
      require_once(dirname(__FILE__) . '/include/PrintSize.php');
      conf_update_param('print_size', PrintSize::DEFAULTS, true);
    }
  }

  public function update($old_version, $new_version, &$errors = array())
  {
    $this->install($new_version, $errors);
  }

  public function uninstall()
  {
    conf_delete_param('print_size');
  }
}
