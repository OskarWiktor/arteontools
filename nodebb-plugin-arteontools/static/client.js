'use strict';

// Each tool reports the height of its content once, so the frame can grow and never scrolls inside
// the forum. The listener is added first and only then the frames get their address, because a tool
// that loads faster than this script would report its height to nobody.
window.addEventListener('message', function (event) {
	const { type, height } = event.data || {};
	const newHeight = Math.ceil(Number(height));
	if (type !== 'arteon-embed-height' || !(newHeight > 0 && newHeight < 20000)) {
		return;
	}

	const frame = Array.from(document.querySelectorAll('iframe[data-arteontools-src]'))
		.find(candidate => candidate.contentWindow === event.source);
	if (frame && frame.src.startsWith(event.origin + '/')) {
		frame.style.height = newHeight + 'px';
	}
});

// NodeBB fires this event after the first load and after every change of page.
$(window).on('action:ajaxify.end', function () {
	document.querySelectorAll('iframe[data-arteontools-src]:not([src])').forEach(function (frame) {
		frame.src = frame.dataset.arteontoolsSrc;
	});
});
