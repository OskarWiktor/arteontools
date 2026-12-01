<?php
/**
 * HTML of a widget: the tool in a frame and, if the site owner turned it on,
 * a link to the tool page under it.
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

const ARTEON_TOOLS_WIDGETS_DEFAULT_HEIGHT = 640;
const ARTEON_TOOLS_WIDGETS_MIN_HEIGHT     = 200;
const ARTEON_TOOLS_WIDGETS_MAX_HEIGHT     = 3000;
const ARTEON_TOOLS_WIDGETS_THEMES         = array( 'light', 'dark', 'auto' );
const ARTEON_TOOLS_WIDGETS_COLORS         = array( 'default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite' );
const ARTEON_TOOLS_WIDGETS_CORNERS        = array( 'rounded', 'square' );
const ARTEON_TOOLS_WIDGETS_TEXT_SIZES     = array( 'normal', 'large' );
const ARTEON_TOOLS_WIDGETS_FRAMES         = array( 'none', 'line' );
const ARTEON_TOOLS_WIDGETS_FRAME_LINE_COLOR = '#c9ccc2';

/**
 * Cleans settings from a block or a shortcode. Anything unknown falls back
 * to the default, so a typo never breaks the page.
 *
 * @param array<string,mixed> $raw Raw attributes.
 * @return array{tool:string,lang:string,theme:string,color:string,corners:string,text:string,frame:string,height:int}
 */
function arteon_tools_widgets_clean_attributes( $raw ) {
	$text = static function ( $key ) use ( $raw ) {
		return isset( $raw[ $key ] ) && is_scalar( $raw[ $key ] ) ? strtolower( trim( (string) $raw[ $key ] ) ) : '';
	};
	$pick = static function ( $value, $allowed ) {
		return in_array( $value, $allowed, true ) ? $value : $allowed[0];
	};

	$color = $text( 'color' );
	$hex   = ltrim( $color, '#' );
	if ( preg_match( '/^[0-9a-f]{6}$/', $hex ) ) {
		$color = $hex;
	} else {
		$color = $pick( $color, ARTEON_TOOLS_WIDGETS_COLORS );
	}

	$height = isset( $raw['height'] ) && is_numeric( $raw['height'] ) ? (int) round( (float) $raw['height'] ) : ARTEON_TOOLS_WIDGETS_DEFAULT_HEIGHT;
	$height = max( ARTEON_TOOLS_WIDGETS_MIN_HEIGHT, min( ARTEON_TOOLS_WIDGETS_MAX_HEIGHT, $height ) );

	$lang = $text( 'lang' );

	return array(
		'tool'    => preg_replace( '/[^a-z0-9-]/', '', $text( 'tool' ) ),
		'lang'    => preg_match( '/^[a-z]{2}$/', $lang ) ? $lang : '',
		'theme'   => $pick( $text( 'theme' ), ARTEON_TOOLS_WIDGETS_THEMES ),
		'color'   => $color,
		'corners' => $pick( $text( 'corners' ), ARTEON_TOOLS_WIDGETS_CORNERS ),
		'text'    => $pick( $text( 'text' ), ARTEON_TOOLS_WIDGETS_TEXT_SIZES ),
		'frame'   => $pick( $text( 'frame' ), ARTEON_TOOLS_WIDGETS_FRAMES ),
		'height'  => $height,
	);
}

/**
 * Address of the frame. Default values stay out of the query, the same way
 * the embed code on arteontools.com builds it.
 *
 * @param string                $origin Site address without a trailing slash.
 * @param string                $lang   Language code.
 * @param array<string,mixed>   $atts   Clean attributes.
 * @return string
 */
function arteon_tools_widgets_frame_src( $origin, $lang, $atts ) {
	$query = array();
	if ( 'light' !== $atts['theme'] ) {
		$query['theme'] = $atts['theme'];
	}
	if ( 'default' !== $atts['color'] ) {
		$query['color'] = $atts['color'];
	}
	if ( 'rounded' !== $atts['corners'] ) {
		$query['corners'] = $atts['corners'];
	}
	if ( 'normal' !== $atts['text'] ) {
		$query['text'] = $atts['text'];
	}
	$src = $origin . '/embed/' . $lang . '/' . $atts['tool'];
	return $query ? $src . '?' . http_build_query( $query ) : $src;
}

/**
 * Inline style of the frame, the same as in the embed code on arteontools.com.
 *
 * @param array<string,mixed> $atts Clean attributes.
 * @return string
 */
function arteon_tools_widgets_frame_style( $atts ) {
	$rules = array( 'display:block', 'width:100%', 'height:' . (int) $atts['height'] . 'px' );
	if ( 'line' === $atts['frame'] ) {
		$rules[] = 'border:1px solid ' . ARTEON_TOOLS_WIDGETS_FRAME_LINE_COLOR;
		$rules[] = 'border-radius:' . ( 'square' === $atts['corners'] ? 0 : 12 ) . 'px';
	} else {
		$rules[] = 'border:0';
	}
	return implode( ';', $rules );
}

/**
 * Builds the widget HTML.
 *
 * @param array<string,mixed> $raw Raw attributes from a block or a shortcode.
 * @return string
 */
function arteon_tools_widgets_render( $raw ) {
	$atts = arteon_tools_widgets_clean_attributes( is_array( $raw ) ? $raw : array() );
	$lang = '' === $atts['tool'] ? null : arteon_tools_widgets_resolve_lang( $atts['tool'], $atts['lang'] );

	if ( null === $lang ) {
		if ( current_user_can( 'edit_posts' ) ) {
			return '<p class="arteon-tools-widget-error">' . esc_html(
				sprintf(
					/* translators: %s: tool name typed in the shortcode. */
					__( 'Arteon Tools Widgets: the tool "%s" does not exist. Check its name in the block settings or on arteontools.com/widgets.', 'arteon-tools-widgets' ),
					$atts['tool']
				)
			) . '</p>';
		}
		return '';
	}

	$catalog = arteon_tools_widgets_catalog();
	$tool    = arteon_tools_widgets_find_tool( $atts['tool'], $lang );
	$src     = arteon_tools_widgets_frame_src( $catalog['origin'], $lang, $atts );

	wp_enqueue_script( 'arteon-tools-widgets-resize' );

	$html = sprintf(
		'<iframe src="%1$s" title="%2$s" data-arteon-embed loading="lazy" allow="clipboard-write" style="%3$s"></iframe>',
		esc_url( $src ),
		esc_attr( $tool[1] ),
		esc_attr( arteon_tools_widgets_frame_style( $atts ) )
	);

	if ( arteon_tools_widgets_show_credit() ) {
		$link  = sprintf(
			'<a href="%1$s">%2$s</a>',
			esc_url( $catalog['origin'] . $tool[2] ),
			esc_html( $catalog['brand'] )
		);
		$parts = explode( '{brand}', $catalog['locales'][ $lang ]['credit'], 2 );
		$after = isset( $parts[1] ) ? esc_html( $parts[1] ) : '';
		$html .= '<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">' . esc_html( $parts[0] ) . $link . $after . '</p>';
	}

	$dir = in_array( $lang, array( 'ar' ), true ) ? 'rtl' : 'ltr';
	return '<div class="arteon-tools-widget" lang="' . esc_attr( $lang ) . '" dir="' . $dir . '">' . $html . '</div>';
}

/**
 * Block render callback.
 *
 * @param array<string,mixed> $attributes Block attributes.
 * @return string
 */
function arteon_tools_widgets_render_block( $attributes ) {
	$html = arteon_tools_widgets_render( $attributes );
	if ( '' === $html ) {
		return '';
	}
	return '<div ' . get_block_wrapper_attributes() . '>' . $html . '</div>';
}

/**
 * Shortcode: [arteon_tool tool="px-to-rem" lang="en" theme="dark" color="blue"].
 *
 * @param array<string,string>|string $atts Shortcode attributes.
 * @return string
 */
function arteon_tools_widgets_render_shortcode( $atts ) {
	return arteon_tools_widgets_render( is_array( $atts ) ? $atts : array() );
}
