<?php
/**
 * Elementor widget. Loaded only when Elementor is active.
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

add_action( 'elementor/widgets/register', 'arteon_tools_widgets_register_elementor' );

/**
 * Registers the widget with Elementor.
 *
 * @param \Elementor\Widgets_Manager $widgets_manager Elementor widgets manager.
 */
function arteon_tools_widgets_register_elementor( $widgets_manager ) {
	require_once ARTEON_TOOLS_WIDGETS_DIR . 'includes/class-arteon-tools-elementor-widget.php';
	$widgets_manager->register( new Arteon_Tools_Elementor_Widget() );
}

/**
 * Tools for the select field: every tool once, named in the site language
 * when the tool has it, then in English.
 *
 * @return array<string,string> Slug => name.
 */
function arteon_tools_widgets_tool_options() {
	$catalog = arteon_tools_widgets_catalog();
	$site    = arteon_tools_widgets_site_lang();
	// Later languages overwrite earlier ones, so English and then the site language go last.
	$order   = array_merge( array_diff( array_keys( $catalog['locales'] ), array( 'en', $site ) ), array( 'en', $site ) );
	$options = array();
	foreach ( $order as $lang ) {
		if ( ! isset( $catalog['locales'][ $lang ] ) ) {
			continue;
		}
		foreach ( $catalog['locales'][ $lang ]['tools'] as $tool ) {
			$options[ $tool[0] ] = $tool[1];
		}
	}
	asort( $options, SORT_NATURAL | SORT_FLAG_CASE );
	return $options;
}

/**
 * Languages for the select field.
 *
 * @return array<string,string> Code => name, with "" for the site language.
 */
function arteon_tools_widgets_language_options() {
	$names   = array(
		'pl' => 'Polski',
		'en' => 'English',
		'de' => 'Deutsch',
		'es' => 'Español',
		'fr' => 'Français',
		'pt' => 'Português',
		'it' => 'Italiano',
		'cs' => 'Čeština',
		'ar' => 'العربية',
		'id' => 'Bahasa Indonesia',
		'tr' => 'Türkçe',
		'el' => 'Ελληνικά',
		'uk' => 'Українська',
		'ro' => 'Română',
		'th' => 'ไทย',
		'ja' => '日本語',
		'vi' => 'Tiếng Việt',
		'hi' => 'हिन्दी',
	);
	$options = array( '' => __( 'Same as the site', 'arteon-tools-widgets' ) );
	foreach ( array_keys( arteon_tools_widgets_catalog()['locales'] ) as $code ) {
		$options[ $code ] = isset( $names[ $code ] ) ? $names[ $code ] : $code;
	}
	return $options;
}
