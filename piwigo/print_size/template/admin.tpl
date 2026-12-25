<div class="titrePage"><h2>Print Size</h2></div>

<form method="post" action="" class="properties">
  <fieldset>
    <legend>{'What visitors see under the dimensions of a photo'|translate}</legend>
    <ul>
      <li>
        <label>
          <span class="property">{'Print resolution (DPI)'|translate}</span>
          <input type="number" name="dpi_first" value="{$PRINT_SIZE.dpi[0]|escape}" min="{$PRINT_SIZE_MIN}" max="{$PRINT_SIZE_MAX}" required>
        </label>
      </li>
      <li>
        <label>
          <span class="property">{'Second resolution, may be empty'|translate}</span>
          <input type="number" name="dpi_second" value="{$PRINT_SIZE.dpi[1]|escape}" min="{$PRINT_SIZE_MIN}" max="{$PRINT_SIZE_MAX}">
        </label>
      </li>
      <li>
        <label>
          <span class="property">{'Unit'|translate}</span>
          {html_options name=unit options=$PRINT_SIZE_UNITS selected=$PRINT_SIZE.unit}
        </label>
      </li>
    </ul>
    <p>{'300 DPI suits prints viewed from up close, 150 DPI suits posters.'|translate}</p>
  </fieldset>
  <p class="formButtons">
    <input type="hidden" name="pwg_token" value="{$PWG_TOKEN}">
    <input type="submit" name="save" value="{'Save Settings'|translate}">
  </p>
</form>
