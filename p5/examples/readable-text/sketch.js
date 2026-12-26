// Move the mouse to change the background. The text switches between black
// and white so it stays readable, and shows the WCAG contrast of the pair.

function setup() {
  createCanvas(400, 240);
  colorMode(HSB, 360, 100, 100);
  textAlign(CENTER, CENTER);
  textSize(28);
}

function draw() {
  const bg = color(map(mouseX, 0, width, 0, 360, true), 80, map(mouseY, 0, height, 30, 100, true));
  const ink = readableColor(bg);
  background(bg);
  fill(ink);
  text(contrastRatio(ink, bg).toFixed(2) + ':1  ' + contrastLevel(ink, bg), width / 2, height / 2);
}
