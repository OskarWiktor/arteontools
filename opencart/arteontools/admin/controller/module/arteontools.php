<?php
namespace Opencart\Admin\Controller\Extension\Arteontools\Module;

use Opencart\System\Library\Extension\Arteontools\Widget;
/**
 * Settings form of the widget module.
 */
class Arteontools extends \Opencart\System\Engine\Controller {
	private const ROUTE = 'extension/arteontools/module/arteontools';

	private const DEFAULTS = [
		'name'    => '',
		'tool'    => '',
		'locale'  => '',
		'theme'   => 'light',
		'color'   => 'default',
		'hex'     => '',
		'corners' => 'rounded',
		'text'    => 'normal',
		'height'  => Widget::HEIGHT_DEFAULT,
		'border'  => 0,
		'credit'  => 0,
		'heading' => [],
		'status'  => 1
	];

	public function index(): void {
		$this->load->language(self::ROUTE);
		$this->load->model('setting/module');
		$this->load->model('localisation/language');

		$this->document->setTitle($this->language->get('heading_title'));

		$module_id = (int)($this->request->get['module_id'] ?? 0);
		$token = 'user_token=' . $this->session->data['user_token'];
		$module = $module_id ? '&module_id=' . $module_id : '';
		$back = $this->url->link('marketplace/extension', $token . '&type=module');

		$data = array_merge(self::DEFAULTS, $module_id ? $this->model_setting_module->getModule($module_id) : []);

		$data['breadcrumbs'] = [
			['text' => $this->language->get('text_home'), 'href' => $this->url->link('common/dashboard', $token)],
			['text' => $this->language->get('text_extension'), 'href' => $back],
			['text' => $this->language->get('heading_title'), 'href' => $this->url->link(self::ROUTE, $token . $module)]
		];

		$data['save'] = $this->url->link(self::ROUTE . $this->getSeparator() . 'save', $token . $module);
		$data['back'] = $back;
		$data['module_id'] = $module_id;
		$data['languages'] = $this->model_localisation_language->getLanguages();
		$data['height_min'] = Widget::HEIGHT_MIN;
		$data['height_max'] = Widget::HEIGHT_MAX;
		$data['gallery'] = Widget::ORIGIN . '/widgets';

		$data['locales'] = [];

		foreach (Widget::getLocales() as $code => $locale) {
			$data['locales'][] = ['code' => $code, 'name' => $this->language->get('text_locale_' . $code)];
			$data['tools'][$code] = array_map(fn(array $tool): array => [$tool[0], $tool[1]], $locale['tools']);
		}

		usort($data['locales'], fn(array $a, array $b): int => strcmp($a['name'], $b['name']));

		$data['tools'] = json_encode($data['tools'], JSON_UNESCAPED_UNICODE | JSON_HEX_TAG);

		$data['choices'] = [];

		foreach (Widget::CHOICES as $name => $values) {
			if ($name === 'color') {
				$values[] = 'custom';
			}

			foreach ($values as $value) {
				$data['choices'][$name][] = ['value' => $value, 'text' => $this->language->get('text_' . $name . '_' . $value)];
			}
		}

		$data['header'] = $this->load->controller('common/header');
		$data['column_left'] = $this->load->controller('common/column_left');
		$data['footer'] = $this->load->controller('common/footer');

		$this->response->setOutput($this->load->view(self::ROUTE, $data));
	}

	public function save(): void {
		$this->load->language(self::ROUTE);

		$json = [];

		if (!$this->user->hasPermission('modify', self::ROUTE)) {
			$json['error']['warning'] = $this->language->get('error_permission');
		}

		$setting = array_intersect_key($this->request->post, self::DEFAULTS) + ['name' => '', 'height' => ''];
		$setting['name'] = is_string($setting['name']) ? trim($setting['name']) : '';

		$length = mb_strlen(html_entity_decode($setting['name'], ENT_QUOTES, 'UTF-8'));

		if ($length < 3 || $length > 64) {
			$json['error']['name'] = $this->language->get('error_name');
		}

		foreach (Widget::validate($setting) as $name) {
			$json['error'][$name] = $this->language->get('error_' . $name);
		}

		if (isset($json['error']) && !isset($json['error']['warning'])) {
			$json['error']['warning'] = $this->language->get('error_warning');
		}

		if (!$json) {
			$this->load->model('setting/module');

			$module_id = (int)($this->request->post['module_id'] ?? 0);

			if ($module_id) {
				$this->model_setting_module->editModule($module_id, $setting);
			} else {
				$json['module_id'] = $this->model_setting_module->addModule('arteontools.arteontools', $setting);
			}

			$json['success'] = $this->language->get('text_success');
		}

		$this->response->addHeader('Content-Type: application/json');
		$this->response->setOutput(json_encode($json));
	}

	/**
	 * OpenCart 4.0.2.0 changed the character between a route and its method from "|" to ".".
	 */
	private function getSeparator(): string {
		return version_compare(VERSION, '4.0.2.0', '>=') ? '.' : '|';
	}
}
