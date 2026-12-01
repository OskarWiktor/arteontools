<?php
/**
 * Plugin Name:       Arteon Tools Widgets
 * Plugin URI:        https://arteontools.com/widgets
 * Description:       Add free unit converters, calculators and design tools from Arteon Tools to any post or page with a block, an Elementor widget or a shortcode.
 * Version:           1.0.0
 * Requires at least: 6.3
 * Requires PHP:      7.4
 * Author:            Arteon
 * Author URI:        https://arteontools.com
 * License:           GPL-2.0-or-later
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain:       arteon-tools-widgets
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

define( 'ARTEON_TOOLS_WIDGETS_VERSION', '1.0.0' );
define( 'ARTEON_TOOLS_WIDGETS_FILE', __FILE__ );
define( 'ARTEON_TOOLS_WIDGETS_DIR', plugin_dir_path( __FILE__ ) );

require_once ARTEON_TOOLS_WIDGETS_DIR . 'includes/catalog.php';
require_once ARTEON_TOOLS_WIDGETS_DIR . 'includes/render.php';
require_once ARTEON_TOOLS_WIDGETS_DIR . 'includes/settings.php';
require_once ARTEON_TOOLS_WIDGETS_DIR . 'includes/elementor.php';

add_action( 'init', 'arteon_tools_widgets_init' );

/**
 * Registers the block, the shortcode and the resize script.
 */
function arteon_tools_widgets_init() {
	wp_register_script(
		'arteon-tools-widgets-resize',
		plugins_url( 'assets/resize.js', ARTEON_TOOLS_WIDGETS_FILE ),
		array(),
		ARTEON_TOOLS_WIDGETS_VERSION,
		array(
			'in_footer' => true,
			'strategy'  => 'async',
		)
	);

	register_block_type(
		ARTEON_TOOLS_WIDGETS_DIR . 'blocks/widget',
		array( 'render_callback' => 'arteon_tools_widgets_render_block' )
	);

	add_shortcode( 'arteon_tool', 'arteon_tools_widgets_render_shortcode' );
}

add_action( 'enqueue_block_editor_assets', 'arteon_tools_widgets_editor_data' );

/**
 * Gives the block editor the list of tools and the plugin settings.
 */
function arteon_tools_widgets_editor_data() {
	$handle = generate_block_asset_handle( 'arteon-tools/widget', 'editorScript' );
	$data   = array(
		'catalog'     => arteon_tools_widgets_catalog(),
		'siteLang'    => arteon_tools_widgets_site_lang(),
		'showCredit'  => arteon_tools_widgets_show_credit(),
		'settingsUrl' => admin_url( 'options-general.php?page=arteon-tools-widgets' ),
	);
	wp_add_inline_script(
		$handle,
		'window.arteonToolsWidgets = ' . wp_json_encode( $data ) . ';',
		'before'
	);
	wp_set_script_translations( $handle, 'arteon-tools-widgets' );
}
