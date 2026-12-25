<?php

// The backend shows the codes, so editors see what they typed
if (rex::isFrontend()) {
    rex_extension::register('ART_CONTENT', static function (rex_extension_point $ep) {
        return arteontools::replaceCodes($ep->getSubject());
    });
}
