<?php

return [
    'enabled' => env('PROMETHEUS_ENABLED', true),

    /*
     * A URL onde as métricas serão expostas (ex: http://backend:9000/prometheus)
     */
    'urls' => [
        'default' => 'prometheus',
    ],

    /*
     * Lista de IPs autorizados. Definir como null para permitir o scrape
     * a partir de qualquer IP interno do cluster K3s (subnet de pods).
     */
    'allowed_ips' => null,

    /*
     * Middlewares aplicados à rota de métricas.
     * Deixado vazio para simplificar o scrape pelo Prometheus interno.
     */
    'middleware' => [],

    /*
     * Coletores customizados de métricas
     */
    'collectors' => [
        //
    ],
];
