<?php
/**
 * Removes the plugin option when the plugin is deleted.
 *
 * @package ArteonToolsWidgets
 */

if ( ! defined( 'WP_UNINSTALL_PLUGIN' ) ) {
	exit;
}

delete_option( 'arteon_tools_widgets_show_credit' );
