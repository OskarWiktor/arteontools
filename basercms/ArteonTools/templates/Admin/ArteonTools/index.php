<?php
/**
 * @var \BaserCore\View\BcAdminAppView $this
 * @var array $tools language code => [slug => title]
 */
$this->BcAdmin->setTitle('ArteonTools');

$languages = [];
foreach (array_keys($tools) as $lang) {
    $languages[$lang] = Locale::getDisplayLanguage($lang, 'ja');
}
$siteLang = 'ja';

$fields = [
    'lang' => ['ツールの言語', $languages],
    'tool' => ['ツール', []],
    'theme' => ['テーマ', ['light' => 'ライト', 'dark' => 'ダーク', 'auto' => '閲覧者の端末に合わせる']],
    'color' => ['色', ['default' => '標準', 'blue' => '青', 'violet' => '紫', 'red' => '赤', 'orange' => 'オレンジ', 'pink' => 'ピンク', 'graphite' => 'グレー']],
    'corners' => ['角の形', ['rounded' => '丸い', 'square' => '四角い']],
    'text' => ['文字の大きさ', ['normal' => '標準', 'large' => '大きい']],
    'border' => ['枠線', ['no' => 'なし', 'yes' => 'あり']],
    'credit' => ['ツールの下のArteonToolsへのリンク', ['no' => 'なし', 'yes' => 'あり']],
];
?>
<p>ツールと見た目を選び、ショートコードをコピーして、固定ページやブログ記事に貼り付けてください。</p>

<table class="form-table bca-form-table" id="arteontools-form">
  <?php foreach ($fields as $name => [$label, $options]) : ?>
  <tr>
    <th class="bca-form-table__label"><label for="arteontools-<?php echo $name ?>"><?php echo $label ?></label></th>
    <td class="bca-form-table__input">
      <select id="arteontools-<?php echo $name ?>" class="bca-select__select" data-option="<?php echo $name ?>">
        <?php foreach ($options as $value => $text) : ?>
        <option value="<?php echo $value ?>"<?php echo $name === 'lang' && $value === $siteLang ? ' selected' : '' ?>><?php echo h($text) ?></option>
        <?php endforeach ?>
      </select>
    </td>
  </tr>
  <?php endforeach ?>
  <tr>
    <th class="bca-form-table__label"><label for="arteontools-code">ショートコード</label></th>
    <td class="bca-form-table__input"><input id="arteontools-code" class="bca-textbox__input" type="text" size="60" readonly onfocus="this.select()"></td>
  </tr>
</table>

<script>
(function () {
  var tools = <?php echo json_encode($tools, JSON_HEX_TAG | JSON_UNESCAPED_UNICODE) ?>;
  var siteLang = '<?php echo $siteLang ?>';
  var fields = Array.prototype.slice.call(document.querySelectorAll('#arteontools-form select'));
  var lang = document.getElementById('arteontools-lang');
  var tool = document.getElementById('arteontools-tool');

  function showTools() {
    var chosen = tool.value;
    tool.options.length = 0;
    Object.keys(tools[lang.value]).forEach(function (slug) {
      tool.add(new Option(tools[lang.value][slug], slug, false, slug === chosen));
    });
  }

  // Default values stay out of the short code
  function showCode() {
    var parts = [tool.value];
    fields.forEach(function (field) {
      var isDefault = field === lang ? field.value === siteLang : field.selectedIndex === 0;
      if (field !== tool && !isDefault) {
        parts.push(field.dataset.option + '|' + field.value);
      }
    });
    document.getElementById('arteontools-code').value = '[ArteonTools.tool ' + parts.join(',') + ']';
  }

  lang.addEventListener('change', showTools);
  document.getElementById('arteontools-form').addEventListener('change', showCode);
  showTools();
  showCode();
})();
</script>
