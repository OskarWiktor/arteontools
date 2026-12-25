<?php
namespace Opencart\Catalog\Controller\Extension\Arteontools\Module;

use Opencart\System\Library\Extension\Arteontools\Widget;
/**
 * Shows the chosen tool in a layout position.
 */
class Arteontools extends \Opencart\System\Engine\Controller {
	/**
	 * @param array<string, mixed> $setting
	 */
	public function index(array $setting): string {
		$data = Widget::build($setting, (string)$this->config->get('config_language'));

		if (!$data) {
			return '';
		}

		$data['heading'] = html_entity_decode((string)($setting['heading'][$this->config->get('config_language_id')] ?? ''), ENT_QUOTES, 'UTF-8');

		return $this->load->view('extension/arteontools/module/arteontools', $data);
	}
}
