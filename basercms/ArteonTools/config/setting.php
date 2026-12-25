<?php

return [
    'BcApp' => [
        'adminNavigation' => [
            'Plugins' => [
                'menus' => [
                    'ArteonTools' => [
                        'title' => 'ArteonTools',
                        'url' => ['prefix' => 'Admin', 'plugin' => 'ArteonTools', 'controller' => 'ArteonTools', 'action' => 'index'],
                    ],
                ],
            ],
        ],
    ],
    // [ArteonTools.tool px-to-rem,theme|dark]
    'BcShortCode' => [
        'ArteonTools' => ['ArteonTools.tool'],
    ],
];
