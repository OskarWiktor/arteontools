function(instance, properties, context) {
  var address = instance.data.address(properties);
  // A new address reloads the tool and clears what the visitor typed, so set it only when it changed.
  if (instance.data.frame.getAttribute('src') !== address) {
    instance.data.frame.src = address;
  }
  instance.data.fit();
}
