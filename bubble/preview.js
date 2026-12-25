function(instance, properties) {
  var box = document.createElement('div');
  box.style.cssText = 'box-sizing:border-box;height:100%;min-height:80px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;padding:12px;border:1px dashed #8a928c;border-radius:8px;background:#f5f6f2;color:#1d2420;font:14px sans-serif;text-align:center';
  var name = document.createElement('strong');
  name.textContent = properties.other_tool ? 'ArteonTools' : properties.tool || 'px-to-rem';
  var hint = document.createElement('span');
  hint.textContent = 'The tool appears in the preview of your app.';
  box.append(name, hint);
  instance.canvas.append(box);
}
