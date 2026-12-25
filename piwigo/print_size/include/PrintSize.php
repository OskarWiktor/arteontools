<?php
defined('PHPWG_ROOT_PATH') or die('Hacking attempt!');

/** Calculates and describes the print size, aspect ratio and megapixels of one photo. */
class PrintSize
{
  const DEFAULTS = array('dpi' => array(300, 150), 'unit' => 'auto');
  const UNITS = array('auto', 'cm', 'in');
  const MIN_DPI = 30;
  const MAX_DPI = 2400;
  const CM_PER_INCH = 2.54;

  /** Common photo and screen formats, the longer side first. */
  const RATIOS = array(
    array(1, 1), array(5, 4), array(4, 3), array(7, 5), array(3, 2),
    array(16, 10), array(16, 9), array(2, 1), array(21, 9), array(3, 1),
    );
  /** Cameras round the number of pixels, so 5184 x 3456 and 6016 x 4016 are both 3:2. */
  const RATIO_TOLERANCE = 0.005;

  private $width;
  private $height;
  private $separator;

  public function __construct($width, $height, $separator = '.')
  {
    $this->width = $width;
    $this->height = $height;
    $this->separator = $separator;
  }

  /** Returns the translated lines for the photo page. */
  public function describe($settings, $language)
  {
    if ($this->width < 1 or $this->height < 1)
    {
      return array();
    }

    $unit = $settings['unit'] == 'auto' ? self::unit_for($language) : $settings['unit'];
    $lines = array($this->ratio() . ', ' . l10n('%s megapixels', $this->megapixels()));
    foreach ($settings['dpi'] as $dpi)
    {
      $lines[] = l10n('Print at %d DPI: %s', $dpi, $this->size($dpi, $unit));
    }
    return $lines;
  }

  /** Returns for example "50.8 × 33.9 cm". */
  public function size($dpi, $unit)
  {
    $per_dot = ($unit == 'cm' ? self::CM_PER_INCH : 1) / $dpi;
    return $this->number($this->width * $per_dot) . ' × ' . $this->number($this->height * $per_dot) . ' '
      . ($unit == 'cm' ? l10n('print_size_cm') : l10n('print_size_in'));
  }

  /** Returns a common ratio such as "3:2" when the photo is close to it, otherwise for example "1.62:1". */
  public function ratio()
  {
    $value = max($this->width, $this->height) / min($this->width, $this->height);
    $portrait = $this->height > $this->width;
    foreach (self::RATIOS as list($long, $short))
    {
      if (abs($value - $long / $short) / $value < self::RATIO_TOLERANCE)
      {
        return $portrait ? $short . ':' . $long : $long . ':' . $short;
      }
    }
    $value = number_format($value, 2, $this->separator, '');
    return $portrait ? '1:' . $value : $value . ':1';
  }

  public function megapixels()
  {
    $value = $this->width * $this->height / 1000000;
    return $value < 0.1 ? number_format($value, 2, $this->separator, '') : $this->number($value);
  }

  /** Checks the values from the settings form. Returns array(settings, error), one of them null. */
  public static function read_form($first_dpi, $second_dpi, $unit)
  {
    $dpi = array();
    foreach (array($first_dpi, $second_dpi) as $position => $value)
    {
      $value = is_string($value) ? trim($value) : '';
      if ($value === '' and $position == 1)
      {
        continue;
      }
      if (!preg_match('/^\d{1,4}$/', $value) or $value < self::MIN_DPI or $value > self::MAX_DPI)
      {
        return array(null, l10n('Enter a whole number from %d to %d.', self::MIN_DPI, self::MAX_DPI));
      }
      $dpi[] = (int) $value;
    }
    if (!in_array($unit, self::UNITS, true))
    {
      $unit = self::DEFAULTS['unit'];
    }
    return array(array('dpi' => array_values(array_unique($dpi)), 'unit' => $unit), null);
  }

  /** Inches for visitors who read the American version, centimetres for everyone else. */
  private static function unit_for($language)
  {
    return $language == 'en_US' ? 'in' : 'cm';
  }

  private function number($value)
  {
    return number_format($value, 1, $this->separator, '');
  }
}
