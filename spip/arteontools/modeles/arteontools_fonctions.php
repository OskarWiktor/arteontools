<?php

/**
 * Filtre du modèle arteontools
 *
 * @package SPIP\Arteontools\Modeles
 */

if (!defined('_ECRIRE_INC_VERSION')) {
	return;
}

/**
 * Calcule le HTML d'un outil à partir des paramètres du modèle.
 *
 * Une erreur de saisie donne un message dans l'espace privé seulement.
 * Le site public remplace une valeur erronée par la valeur par défaut et n'affiche rien si l'outil n'existe pas.
 *
 * @param string $env Environnement sérialisé (#ENV**)
 */
function arteontools_widget($env) {
	include_spip('inc/arteontools');

	$env = @unserialize((string) $env, ['allowed_classes' => false]);
	$widget = arteontools_preparer(is_array($env) ? $env : [], $GLOBALS['spip_lang'] ?? 'fr');

	return (test_espace_prive() ? arteontools_html_erreurs($widget['erreurs']) : '')
		. ($widget['outil'] ? arteontools_html($widget) : '');
}
