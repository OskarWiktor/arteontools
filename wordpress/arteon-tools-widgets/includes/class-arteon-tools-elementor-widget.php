<?php
/**
 * The "Arteon Tools widget" for Elementor. It renders the same HTML as the
 * block and the shortcode (includes/render.php).
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

/**
 * Elementor widget with the tool, language and appearance settings.
 */
class Arteon_Tools_Elementor_Widget extends \Elementor\Widget_Base {

	/**
	 * Widget name.
	 *
	 * @return string
	 */
	public function get_name() {
		return 'arteon-tools-widget';
	}

	/**
	 * Widget title in the panel.
	 *
	 * @return string
	 */
	public function get_title() {
		return __( 'Arteon Tools widget', 'arteon-tools-widgets' );
	}

	/**
	 * Widget icon.
	 *
	 * @return string
	 */
	public function get_icon() {
		return 'eicon-number-field';
	}

	/**
	 * Panel category.
	 *
	 * @return array<int,string>
	 */
	public function get_categories() {
		return array( 'general' );
	}

	/**
	 * Search keywords.
	 *
	 * @return array<int,string>
	 */
	public function get_keywords() {
		return array( 'converter', 'calculator', 'contrast', 'unit', 'arteon' );
	}

	/**
	 * Settings in the Elementor panel.
	 */
	protected function register_controls() {
		$this->start_controls_section( 'tool_section', array( 'label' => __( 'Tool', 'arteon-tools-widgets' ) ) );
		$this->add_control(
			'tool',
			array(
				'label'   => __( 'Tool', 'arteon-tools-widgets' ),
				'type'    => \Elementor\Controls_Manager::SELECT2,
				'options' => arteon_tools_widgets_tool_options(),
				'default' => 'px-to-rem',
			)
		);
		$this->add_control(
			'lang',
			array(
				'label'       => __( 'Language', 'arteon-tools-widgets' ),
				'type'        => \Elementor\Controls_Manager::SELECT,
				'options'     => arteon_tools_widgets_language_options(),
				'default'     => '',
				'description' => __( 'If the tool is not available in this language, it shows in the site language or in English.', 'arteon-tools-widgets' ),
			)
		);
		$this->end_controls_section();

		$this->start_controls_section( 'appearance_section', array( 'label' => __( 'Appearance', 'arteon-tools-widgets' ) ) );
		$this->add_control(
			'theme',
			array(
				'label'   => __( 'Theme', 'arteon-tools-widgets' ),
				'type'    => \Elementor\Controls_Manager::SELECT,
				'options' => array(
					'light' => __( 'Light', 'arteon-tools-widgets' ),
					'dark'  => __( 'Dark', 'arteon-tools-widgets' ),
					'auto'  => __( 'Match system', 'arteon-tools-widgets' ),
				),
				'default' => 'light',
			)
		);
		$this->add_control(
			'color',
			array(
				'label'   => __( 'Widget color', 'arteon-tools-widgets' ),
				'type'    => \Elementor\Controls_Manager::SELECT,
				'options' => array(
					'default'  => __( 'Default', 'arteon-tools-widgets' ),
					'blue'     => __( 'Blue', 'arteon-tools-widgets' ),
					'violet'   => __( 'Violet', 'arteon-tools-widgets' ),
					'red'      => __( 'Red', 'arteon-tools-widgets' ),
					'orange'   => __( 'Orange', 'arteon-tools-widgets' ),
					'pink'     => __( 'Pink', 'arteon-tools-widgets' ),
					'graphite' => __( 'Graphite', 'arteon-tools-widgets' ),
					'custom'   => __( 'Custom color', 'arteon-tools-widgets' ),
				),
				'default' => 'default',
			)
		);
		$this->add_control(
			'custom_color',
			array(
				'label'     => __( 'Custom color', 'arteon-tools-widgets' ),
				'type'      => \Elementor\Controls_Manager::COLOR,
				'alpha'     => false,
				'default'   => '#1d4ed8',
				'condition' => array( 'color' => 'custom' ),
			)
		);
		$this->add_control(
			'corners',
			array(
				'label'   => __( 'Corners', 'arteon-tools-widgets' ),
				'type'    => \Elementor\Controls_Manager::SELECT,
				'options' => array(
					'rounded' => __( 'Rounded', 'arteon-tools-widgets' ),
					'square'  => __( 'Square', 'arteon-tools-widgets' ),
				),
				'default' => 'rounded',
			)
		);
		$this->add_control(
			'text',
			array(
				'label'   => __( 'Text size', 'arteon-tools-widgets' ),
				'type'    => \Elementor\Controls_Manager::SELECT,
				'options' => array(
					'normal' => __( 'Standard', 'arteon-tools-widgets' ),
					'large'  => __( 'Larger', 'arteon-tools-widgets' ),
				),
				'default' => 'normal',
			)
		);
		$this->add_control(
			'frame',
			array(
				'label'   => __( 'Border', 'arteon-tools-widgets' ),
				'type'    => \Elementor\Controls_Manager::SELECT,
				'options' => array(
					'none' => __( 'No border', 'arteon-tools-widgets' ),
					'line' => __( 'Thin line', 'arteon-tools-widgets' ),
				),
				'default' => 'none',
			)
		);
		$this->add_control(
			'height',
			array(
				'label'       => __( 'Starting height (px)', 'arteon-tools-widgets' ),
				'type'        => \Elementor\Controls_Manager::NUMBER,
				'min'         => 200,
				'max'         => 3000,
				'default'     => 640,
				'description' => __( 'On the published page the height adjusts to the tool by itself.', 'arteon-tools-widgets' ),
			)
		);
		$this->end_controls_section();
	}

	/**
	 * Front end and editor preview.
	 */
	protected function render() {
		$settings = $this->get_settings_for_display();
		if ( isset( $settings['color'] ) && 'custom' === $settings['color'] ) {
			$settings['color'] = isset( $settings['custom_color'] ) ? $settings['custom_color'] : 'default';
		}
		$html = arteon_tools_widgets_render( $settings );
		if ( \Elementor\Plugin::$instance->editor->is_edit_mode() ) {
			// In the editor a click on the tool must select the widget, not use the tool.
			$html = '<div style="pointer-events:none">' . $html . '</div>';
		}
		echo $html; // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped -- escaped in arteon_tools_widgets_render().
	}
}
