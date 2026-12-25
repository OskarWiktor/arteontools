<?php

/**
 * Lecture du catalogue et vérification des paramètres du modèle
 *
 * @package SPIP\Arteontools\Inc
 */

if (!defined('_ECRIRE_INC_VERSION')) {
	return;
}

define('_ARTEONTOOLS_URL', 'https://arteontools.com');
define('_ARTEONTOOLS_HAUTEUR', 640);

/** Options à choix fixe : option du modèle => paramètre et valeurs de l'adresse. La première valeur est celle par défaut. */
define('_ARTEONTOOLS_CHOIX', [
	'theme' => ['theme', ['clair' => 'light', 'sombre' => 'dark', 'auto' => 'auto']],
	'couleur' => ['color', [
		'vert' => 'default', 'bleu' => 'blue', 'violet' => 'violet', 'rouge' => 'red',
		'orange' => 'orange', 'rose' => 'pink', 'graphite' => 'graphite',
	]],
	'coins' => ['corners', ['arrondis' => 'rounded', 'carres' => 'square']],
	'texte' => ['text', ['normal' => 'normal', 'grand' => 'large']],
]);

/**
 * @return array code de langue => ['credit' => string, 'tools' => [[nom, titre, chemin], ...]]
 */
function arteontools_catalogue() {
	static $catalogue = null;
	if ($catalogue === null) {
		$json = json_decode((string) file_get_contents(__DIR__ . '/arteontools_catalogue.json'), true);
		$catalogue = $json['locales'] ?? [];
	}

	return $catalogue;
}

/**
 * @return array|null [nom, titre, chemin]
 */
function arteontools_outil(string $langue, string $nom) {
	foreach (arteontools_catalogue()[$langue]['tools'] ?? [] as $outil) {
		if ($outil[0] === $nom) {
			return $outil;
		}
	}

	return null;
}

/**
 * Vérifie les paramètres du modèle.
 *
 * La langue est celle demandée, puis celle de l'article, puis l'anglais.
 */
function arteontools_preparer(array $env, string $langue_article): array {
	$lire = fn(string $option): string =>
		isset($env[$option]) && is_scalar($env[$option]) ? strtolower(trim((string) $env[$option])) : '';
	$widget = ['outil' => null, 'langue' => '', 'requete' => [], 'erreurs' => []];
	$refuser = function (string $option, string $valeur, string $choix) use (&$widget) {
		$widget['erreurs'][] = [
			'message' => 'erreur_valeur',
			'valeurs' => ['option' => $option, 'valeur' => $valeur, 'choix' => $choix],
		];
	};

	$langue = $lire('langue');
	if ($langue !== '' && !isset(arteontools_catalogue()[$langue])) {
		$refuser('langue', $langue, implode(', ', array_keys(arteontools_catalogue())));
	}

	foreach ([$langue, substr(strtolower($langue_article), 0, 2), 'en'] as $code) {
		if ($widget['outil'] = arteontools_outil($code, $lire('outil'))) {
			$widget['langue'] = $code;
			break;
		}
	}
	if (!$widget['outil']) {
		$widget['erreurs'][] = ['message' => 'erreur_outil', 'valeurs' => ['valeur' => $lire('outil')]];
	}

	foreach (_ARTEONTOOLS_CHOIX as $option => [$parametre, $valeurs]) {
		$valeur = str_replace('é', 'e', $lire($option));
		if ($valeur === '' || $valeur === array_key_first($valeurs)) {
			continue;
		}
		if (isset($valeurs[$valeur])) {
			$widget['requete'][$parametre] = $valeurs[$valeur];
		} elseif ($option === 'couleur' && preg_match('/^#?([0-9a-f]{6})$/', $valeur, $code)) {
			$widget['requete'][$parametre] = $code[1];
		} else {
			$refuser($option, $valeur, implode(', ', array_keys($valeurs)) . ($option === 'couleur' ? ', 1a73e8' : ''));
		}
	}
	ksort($widget['requete']);

	$widget['hauteur'] = _ARTEONTOOLS_HAUTEUR;
	$hauteur = $lire('hauteur');
	if ($hauteur !== '') {
		if (preg_match('/^\d{3,4}$/', $hauteur) && $hauteur >= 200 && $hauteur <= 3000) {
			$widget['hauteur'] = (int) $hauteur;
		} else {
			$refuser('hauteur', $hauteur, '200-3000');
		}
	}

	foreach (['bordure', 'credit'] as $option) {
		$valeur = $lire($option);
		$widget[$option] = $valeur === 'oui';
		if (!in_array($valeur, ['', 'oui', 'non'], true)) {
			$refuser($option, $valeur, 'oui, non');
		}
	}

	return $widget;
}

/** Messages pour le rédacteur, affichés dans l'espace privé seulement. */
function arteontools_html_erreurs(array $erreurs): string {
	$html = '';
	foreach ($erreurs as $erreur) {
		$html .= '<p><strong>ArteonTools.</strong> ' . _T('arteontools:' . $erreur['message'], array_map('spip_htmlspecialchars', $erreur['valeurs'])) . "</p>\n";
	}

	return $html;
}

function arteontools_html(array $widget): string {
	[$nom, $titre, $chemin] = $widget['outil'];
	$langue = $widget['langue'];

	$src = _ARTEONTOOLS_URL . "/embed/$langue/$nom" . ($widget['requete'] ? '?' . http_build_query($widget['requete'], '', '&') : '');
	$style = 'display:block;width:' . ($widget['bordure'] ? 'calc(100% - 2px)' : '100%') . ";max-width:none;height:{$widget['hauteur']}px;";
	$style .= $widget['bordure']
		? 'border:1px solid #c9ccc2;border-radius:' . (($widget['requete']['corners'] ?? '') === 'square' ? '0' : '12px')
		: 'border:0';

	$html = '<div class="arteontools" lang="' . $langue . '" dir="' . ($langue === 'ar' ? 'rtl' : 'ltr') . '">'
		. '<iframe src="' . spip_htmlspecialchars($src) . '" title="' . spip_htmlspecialchars($titre)
		. '" data-arteon-embed loading="lazy" allow="clipboard-write" style="' . $style . '"></iframe>';

	if ($widget['credit']) {
		$lien = '<a href="' . spip_htmlspecialchars(_ARTEONTOOLS_URL . $chemin) . '">ArteonTools</a>';
		$html .= '<p class="arteontools_credit" style="margin:8px 0 0;font-size:14px">'
			. str_replace('{brand}', $lien, spip_htmlspecialchars(arteontools_catalogue()[$langue]['credit'])) . '</p>';
	}

	return $html . '<script src="' . _ARTEONTOOLS_URL . '/embed.js" defer></script></div>';
}
