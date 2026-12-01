/*
 * Arteon Tools: dopasowanie wysokości osadzonego narzędzia.
 *
 * Skrypt stoi w kodzie do wklejenia z okna „Dodaj to narzędzie do swojej
 * strony”. Słucha wiadomości `arteon-embed-height` z ramek oznaczonych
 * atrybutem `data-arteon-embed` i ustawia im wysokość treści. Przyjmuje
 * wiadomość tylko od okna tej ramki i tylko z adresu, pod którym ramka stoi.
 * Bez tego skryptu ramka ma stałą wysokość z kodu i przewija się w środku.
 * Plik nie przechodzi przez bundler, więc jest pisany w ES5.
 */
(function () {
  if (window.__arteonEmbedResize) return;
  window.__arteonEmbedResize = true;

  window.addEventListener('message', function (event) {
    var data = event.data;
    if (!data || data.type !== 'arteon-embed-height') return;
    var height = Math.ceil(Number(data.height));
    if (!(height > 0 && height < 20000)) return;

    var frames = document.querySelectorAll('iframe[data-arteon-embed]');
    for (var i = 0; i < frames.length; i++) {
      var frame = frames[i];
      if (frame.contentWindow !== event.source) continue;
      if (frame.src.indexOf(event.origin + '/') !== 0) return;
      frame.style.height = height + 'px';
      return;
    }
  });
})();
