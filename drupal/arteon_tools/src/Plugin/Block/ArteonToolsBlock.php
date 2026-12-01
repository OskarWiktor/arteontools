<?php

declare(strict_types=1);

namespace Drupal\arteon_tools\Plugin\Block;

use Drupal\arteon_tools\WidgetRenderer;
use Drupal\Core\Block\Attribute\Block;
use Drupal\Core\Block\BlockBase;
use Drupal\Core\Form\FormStateInterface;
use Drupal\Core\Language\LanguageInterface;
use Drupal\Core\Render\Markup;
use Drupal\Core\StringTranslation\TranslatableMarkup;

/**
 * A block with one tool from arteontools.com.
 */
#[Block(
  id: 'arteon_tools_widget',
  admin_label: new TranslatableMarkup('Arteon Tools widget'),
  category: new TranslatableMarkup('Arteon Tools'),
)]
final class ArteonToolsBlock extends BlockBase {

  /**
   * Language names for the language list, in their own language.
   */
  private const LANGUAGE_NAMES = [
    'pl' => 'Polski',
    'en' => 'English',
    'de' => 'Deutsch',
    'es' => 'Español',
    'fr' => 'Français',
    'pt' => 'Português',
    'it' => 'Italiano',
    'cs' => 'Čeština',
    'ar' => 'العربية',
    'el' => 'Ελληνικά',
    'hi' => 'हिन्दी',
    'id' => 'Bahasa Indonesia',
    'ja' => '日本語',
    'ro' => 'Română',
    'th' => 'ไทย',
    'tr' => 'Türkçe',
    'uk' => 'Українська',
    'vi' => 'Tiếng Việt',
  ];

  public function defaultConfiguration(): array {
    return [
      'tool' => '',
      'lang' => '',
      'theme' => 'light',
      'color' => 'default',
      'corners' => 'rounded',
      'text' => 'normal',
      'frame' => 'none',
      'height' => WidgetRenderer::DEFAULT_HEIGHT,
      'credit' => FALSE,
    ];
  }

  public function blockForm($form, FormStateInterface $form_state): array {
    $config = $this->getConfiguration();
    $color = (string) $config['color'];
    $isCustom = preg_match('/^[0-9a-f]{6}$/', $color) === 1;

    $form['tool'] = [
      '#type' => 'select',
      '#title' => $this->t('Tool'),
      '#options' => $this->toolOptions(),
      '#default_value' => $config['tool'],
      '#required' => TRUE,
    ];
    $form['lang'] = [
      '#type' => 'select',
      '#title' => $this->t('Language'),
      '#options' => ['' => $this->t('Same as the site')] + $this->languageOptions(),
      '#default_value' => $config['lang'],
      '#description' => $this->t('If the tool is not available in this language, it shows in the site language or in English.'),
    ];
    $form['theme'] = [
      '#type' => 'select',
      '#title' => $this->t('Theme'),
      '#options' => [
        'light' => $this->t('Light'),
        'dark' => $this->t('Dark'),
        'auto' => $this->t('Match system'),
      ],
      '#default_value' => $config['theme'],
    ];
    $form['color'] = [
      '#type' => 'select',
      '#title' => $this->t('Widget color'),
      '#options' => [
        'default' => $this->t('Default'),
        'blue' => $this->t('Blue'),
        'violet' => $this->t('Violet'),
        'red' => $this->t('Red'),
        'orange' => $this->t('Orange'),
        'pink' => $this->t('Pink'),
        'graphite' => $this->t('Graphite'),
        'custom' => $this->t('Custom color'),
      ],
      '#default_value' => $isCustom ? 'custom' : $color,
    ];
    $form['custom_color'] = [
      '#type' => 'color',
      '#title' => $this->t('Custom color'),
      '#default_value' => $isCustom ? '#' . $color : '#1d4ed8',
      '#states' => [
        'visible' => [':input[name="settings[color]"]' => ['value' => 'custom']],
      ],
    ];
    $form['corners'] = [
      '#type' => 'select',
      '#title' => $this->t('Corners'),
      '#options' => [
        'rounded' => $this->t('Rounded'),
        'square' => $this->t('Square'),
      ],
      '#default_value' => $config['corners'],
    ];
    $form['text'] = [
      '#type' => 'select',
      '#title' => $this->t('Text size'),
      '#options' => [
        'normal' => $this->t('Standard'),
        'large' => $this->t('Larger'),
      ],
      '#default_value' => $config['text'],
    ];
    $form['frame'] = [
      '#type' => 'select',
      '#title' => $this->t('Border'),
      '#options' => [
        'none' => $this->t('No border'),
        'line' => $this->t('Thin line'),
      ],
      '#default_value' => $config['frame'],
    ];
    $form['height'] = [
      '#type' => 'number',
      '#title' => $this->t('Starting height (px)'),
      '#min' => WidgetRenderer::MIN_HEIGHT,
      '#max' => WidgetRenderer::MAX_HEIGHT,
      '#default_value' => $config['height'],
      '#description' => $this->t('On the published page the height adjusts to the tool by itself.'),
    ];
    $form['credit'] = [
      '#type' => 'checkbox',
      '#title' => $this->t('Link under the widget'),
      '#default_value' => $config['credit'],
      '#description' => $this->t('Shows a short line such as "This tool is provided by Arteon Tools" with a link to the tool page.'),
    ];
    return $form;
  }

  public function blockSubmit($form, FormStateInterface $form_state): void {
    $color = (string) $form_state->getValue('color');
    if ($color === 'custom') {
      $color = (string) $form_state->getValue('custom_color');
    }
    $clean = WidgetRenderer::clean([
      'tool' => $form_state->getValue('tool'),
      'lang' => $form_state->getValue('lang'),
      'theme' => $form_state->getValue('theme'),
      'color' => $color,
      'corners' => $form_state->getValue('corners'),
      'text' => $form_state->getValue('text'),
      'frame' => $form_state->getValue('frame'),
      'height' => $form_state->getValue('height'),
      'credit' => $form_state->getValue('credit'),
    ]);
    foreach ($clean as $key => $value) {
      $this->configuration[$key] = $value;
    }
  }

  public function build(): array {
    $html = WidgetRenderer::render($this->getConfiguration(), $this->siteLanguage(LanguageInterface::TYPE_CONTENT));
    if ($html === '') {
      return [];
    }
    return [
      // The renderer escapes every value it puts into the HTML.
      '#markup' => Markup::create($html),
      '#attached' => ['library' => ['arteon_tools/resize']],
      '#cache' => ['contexts' => ['languages:' . LanguageInterface::TYPE_CONTENT]],
    ];
  }

  /**
   * Tools named in the administration language when the tool has it, then in English.
   */
  private function toolOptions(): array {
    $locales = WidgetRenderer::catalog()['locales'];
    $userLang = $this->siteLanguage(LanguageInterface::TYPE_INTERFACE);
    $order = array_merge(array_diff(array_keys($locales), ['en', $userLang]), ['en', $userLang]);
    $names = [];
    foreach ($order as $lang) {
      foreach ($locales[$lang]['tools'] ?? [] as $tool) {
        $names[$tool[0]] = $tool[1];
      }
    }
    natcasesort($names);
    return $names;
  }

  private function languageOptions(): array {
    $available = WidgetRenderer::catalog()['locales'];
    return array_intersect_key(self::LANGUAGE_NAMES, $available);
  }

  private function siteLanguage(string $type): string {
    return substr(\Drupal::languageManager()->getCurrentLanguage($type)->getId(), 0, 2);
  }

}
