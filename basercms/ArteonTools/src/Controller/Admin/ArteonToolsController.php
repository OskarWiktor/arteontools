<?php

namespace ArteonTools\Controller\Admin;

use ArteonTools\Catalog;
use BaserCore\Controller\Admin\BcAdminAppController;

class ArteonToolsController extends BcAdminAppController
{
    /**
     * Helps to choose a tool and gives its short code
     */
    public function index(): void
    {
        $tools = array_map(fn(array $locale) => array_column($locale['tools'], 1, 0), Catalog::locales());
        $this->set(['tools' => $tools]);
    }
}
