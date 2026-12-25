(function () {
  var field = document.getElementById("arteontools_search");
  var rows = document.querySelectorAll("#arteontools_list tbody tr");
  var empty = document.getElementById("arteontools_empty");

  field.addEventListener("input", function () {
    var words = field.value.toLowerCase().split(/\s+/);
    var found = 0;
    Array.prototype.forEach.call(rows, function (row) {
      var text = row.textContent.toLowerCase();
      row.hidden = !words.every(function (word) {
        return text.indexOf(word) !== -1;
      });
      if (!row.hidden) found++;
    });
    empty.hidden = found > 0;
  });
})();
