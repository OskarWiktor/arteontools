<?php
/**
 * The list of tools that can be embedded, per language.
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

/**
 * Reads catalog.json once per request.
 *
 * @return array{origin:string,brand:string,locales:array<string,array{credit:string,tools:array<int,array{0:string,1:string,2:string}>}>}
 */
function arteon_tools_widgets_catalog() {
	static $catalog = null;
	if ( null === $catalog ) {
		$raw     = file_get_contents( ARTEON_TOOLS_WIDGETS_DIR . 'catalog.json' ); // phpcs:ignore WordPress.WP.AlternativeFunctions.file_get_contents_file_get_contents -- local file.
		$decoded = is_string( $raw ) ? json_decode( $raw, true ) : null;
		$catalog = is_array( $decoded ) && isset( $decoded['locales'] ) ? $decoded : array(
			'origin'  => 'https://arteontools.com',
			'brand'   => 'Arteon Tools',
			'locales' => array(),
		);
	}
	return $catalog;
}

/**
 * Finds a tool in a language.
 *
 * @param string $slug Tool slug, for example "px-to-rem".
 * @param string $lang Language code, for example "de".
 * @return array{0:string,1:string,2:string}|null Slug, title and page path.
 */
function arteon_tools_widgets_find_tool( $slug, $lang ) {
	$catalog = arteon_tools_widgets_catalog();
	if ( ! isset( $catalog['locales'][ $lang ] ) ) {
		return null;
	}
	foreach ( $catalog['locales'][ $lang ]['tools'] as $tool ) {
		if ( $tool[0] === $slug ) {
			return $tool;
		}
	}
	return null;
}

/**
 * Language of the site as a catalog code: "de_DE" gives "de", "pt_BR" gives "pt".
 *
 * @return string
 */
function arteon_tools_widgets_site_lang() {
	$code = strtolower( substr( (string) get_locale(), 0, 2 ) );
	$catalog = arteon_tools_widgets_catalog();
	return isset( $catalog['locales'][ $code ] ) ? $code : 'en';
}

/**
 * Picks the language to show: the requested one, then the site language,
 * then English, then any language that has the tool.
 *
 * @param string $slug Tool slug.
 * @param string $lang Requested language, may be empty.
 * @return string|null Language code, or null when no language has the tool.
 */
function arteon_tools_widgets_resolve_lang( $slug, $lang ) {
	$candidates = array( $lang, arteon_tools_widgets_site_lang(), 'en' );
	foreach ( $candidates as $candidate ) {
		if ( '' !== $candidate && arteon_tools_widgets_find_tool( $slug, $candidate ) ) {
			return $candidate;
		}
	}
	$catalog = arteon_tools_widgets_catalog();
	foreach ( array_keys( $catalog['locales'] ) as $candidate ) {
		if ( arteon_tools_widgets_find_tool( $slug, $candidate ) ) {
			return $candidate;
		}
	}
	return null;
}
