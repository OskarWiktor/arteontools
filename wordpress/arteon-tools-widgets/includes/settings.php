<?php
/**
 * Settings page with the only option of the plugin: the link under widgets.
 *
 * WordPress.org guideline 10 asks for links on the public site to be off
 * until the site owner turns them on, so the option starts unchecked.
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

const ARTEON_TOOLS_WIDGETS_CREDIT_OPTION = 'arteon_tools_widgets_show_credit';

/**
 * Whether the site owner turned on the link under widgets.
 *
 * @return bool
 */
function arteon_tools_widgets_show_credit() {
	return '1' === get_option( ARTEON_TOOLS_WIDGETS_CREDIT_OPTION, '0' );
}

add_action( 'admin_init', 'arteon_tools_widgets_register_settings' );

/**
 * Registers the option and its field.
 */
function arteon_tools_widgets_register_settings() {
	register_setting(
		'arteon_tools_widgets',
		ARTEON_TOOLS_WIDGETS_CREDIT_OPTION,
		array(
			'type'              => 'string',
			'default'           => '0',
			'sanitize_callback' => static function ( $value ) {
				return '1' === $value ? '1' : '0';
			},
		)
	);

	add_settings_section( 'arteon_tools_widgets_main', '', '__return_false', 'arteon-tools-widgets' );

	add_settings_field(
		ARTEON_TOOLS_WIDGETS_CREDIT_OPTION,
		__( 'Link under widgets', 'arteon-tools-widgets' ),
		'arteon_tools_widgets_credit_field',
		'arteon-tools-widgets',
		'arteon_tools_widgets_main'
	);
}

/**
 * Prints the checkbox.
 */
function arteon_tools_widgets_credit_field() {
	printf(
		'<label><input type="checkbox" name="%1$s" value="1" %2$s> %3$s</label><p class="description">%4$s</p>',
		esc_attr( ARTEON_TOOLS_WIDGETS_CREDIT_OPTION ),
		checked( arteon_tools_widgets_show_credit(), true, false ),
		esc_html__( 'Show a link to the tool on Arteon Tools under each widget', 'arteon-tools-widgets' ),
		esc_html__( 'The link is off by default. When you turn it on, visitors see a short line such as "This tool is provided by Arteon Tools" under every widget.', 'arteon-tools-widgets' )
	);
}

add_action( 'admin_menu', 'arteon_tools_widgets_menu' );

/**
 * Adds Settings > Arteon Tools Widgets.
 */
function arteon_tools_widgets_menu() {
	add_options_page(
		__( 'Arteon Tools Widgets', 'arteon-tools-widgets' ),
		__( 'Arteon Tools Widgets', 'arteon-tools-widgets' ),
		'manage_options',
		'arteon-tools-widgets',
		'arteon_tools_widgets_settings_page'
	);
}

/**
 * Prints the settings page.
 */
function arteon_tools_widgets_settings_page() {
	if ( ! current_user_can( 'manage_options' ) ) {
		return;
	}
	echo '<div class="wrap"><h1>' . esc_html__( 'Arteon Tools Widgets', 'arteon-tools-widgets' ) . '</h1>';
	echo '<p>' . esc_html__( 'Add a widget with the "Arteon Tools widget" block or with the [arteon_tool] shortcode.', 'arteon-tools-widgets' ) . '</p>';
	echo '<form action="options.php" method="post">';
	settings_fields( 'arteon_tools_widgets' );
	do_settings_sections( 'arteon-tools-widgets' );
	submit_button();
	echo '</form></div>';
}

add_filter( 'plugin_action_links_' . plugin_basename( ARTEON_TOOLS_WIDGETS_FILE ), 'arteon_tools_widgets_action_links' );

/**
 * Adds a Settings link on the Plugins screen.
 *
 * @param array<int,string> $links Existing links.
 * @return array<int,string>
 */
function arteon_tools_widgets_action_links( $links ) {
	$url = admin_url( 'options-general.php?page=arteon-tools-widgets' );
	array_unshift( $links, '<a href="' . esc_url( $url ) . '">' . esc_html__( 'Settings', 'arteon-tools-widgets' ) . '</a>' );
	return $links;
}
