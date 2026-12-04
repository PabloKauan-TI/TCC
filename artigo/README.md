# Artigo WebMedia 2026 — Testes e dados para os `\preencher{}`

Esta pasta reúne **tudo o que gera os números** que faltavam no artigo *Pulse Energy*
(scripts, parâmetros, resultados brutos e trechos LaTeX prontos), para que qualquer
valor do texto possa ser rastreado e reproduzido.

```
artigo/
├── README.md                 ← este plano
├── requirements.txt          ← deps Python dos testes (venv em .venv/, ignorado pelo git)
├── ambiente/coletar_ambiente.sh   → descreve nós, hardware, rede, MySQL, RabbitMQ (Seç. 4.2)
├── carga/
│   ├── fixtures.py           → cria/remove 1000 terminais simulados (prefixo loadtest-)
│   ├── load_test.py          → 1 cenário: N dispositivos MQTT + U usuários da API
│   ├── run_all.sh            → campanha completa (10/100/1000 disp. × 3 repetições)
│   └── summarize.py          → resumo.csv + tabela_carga.tex (Tabela tab:carga)
├── tco/
│   ├── parametros.json       → C_mod, C_srv, tarifa, câmbio, premissas (com fontes)
│   ├── medir_potencia.sh     → potência média do nó via RAPL (requer sudo)
│   └── tco.py                → tco.json + tco.tex (Eq. tco)
├── latex/artigo.tex          → artigo com os campos preenchidos
└── resultados/
    ├── carga/<run_id>/       → ambiente.txt, d<N>_r<k>/{summary.json,messages.csv,api.csv,queue.csv,pods.csv}
    └── tco/                  → potencia_medida.json, tco.json, tco.tex
```

## 1. Mapa: campo `\preencher{}` → origem do dado

| Seção do artigo | Campo | Como é obtido | Status |
|---|---|---|---|
| 4.2 Test Environment | nº de nós, CPU, RAM, disco, SO, rede | `ambiente/coletar_ambiente.sh` | ✅ preenchido |
| 4.2 | réplicas do MySQL | manifesto `k3s/01-storage-db.yaml` + `SHOW VARIABLES` | automático (**1 instância**, ver §4) |
| 4.2 | instâncias/filas do RabbitMQ | `rabbitmqctl list_queues/list_bindings` | automático |
| 4.3 Device Evaluation | posição do alicate, nº e intervalo das leituras | **procedimento de campo** — não está em nenhum dado do repositório | **autores** |
| 5.4 Scalability | ferramenta, intervalo, nº de requisições | parâmetros de `run_all.sh` | automático |
| 5.4 | Tabela `tab:carga` | `carga/run_all.sh` → `tabela_carga.tex` | ✅ preenchido (`resultados/carga/ultimo`) |
| 5.4 | discussão do gargalo | `resumo.csv`, `queue.csv`, `pods.csv` | redigido a partir dos dados |
| 5.5 TCO | C_srv, C_op, T, TCO(N=10/50/100) | `tco/tco.py` | automático; potência **estimada** até rodar `medir_potencia.sh` |

## 2. Desenho do teste de carga

**Sistema sob teste:** a implantação real em K3s (`k3s/*.yaml`), sem alterações.

**Gerador de carga** (`load_test.py`), executado no mesmo host:

- **Dispositivos simulados:** N clientes MQTT independentes (`paho-mqtt`), um por terminal,
  com o **mesmo tópico (`energy.<mac>`), payload JSON e QoS 0 do firmware**
  (`IoT-Energy-Monitoring-Device/src/main.cpp`). Os dispositivos começam em instantes
  aleatórios dentro do intervalo, ou seja, não são sincronizados.
- **Intervalo de publicação:** 1 s por dispositivo. O firmware real publica a cada 10 min, e
  a esse ritmo 1000 dispositivos gerariam apenas 1,7 msg/s, o que não estressa o sistema. Com
  1 s, as taxas ofertadas são de 10, 100 e 1000 msg/s, equivalentes em vazão a 6 mil, 60 mil e
  600 mil dispositivos reais. Essa equivalência vale para a taxa de mensagens, não para o
  número de conexões TCP.
- **Usuários da API:** 20 usuários virtuais concorrentes, autenticados via Sanctum, com tempo
  de pensamento de 1 s. A carga é dividida meio a meio entre `GET /api/terminals/{id}/dados?limit=100`
  e `GET /api/dado/consumo-setor?setor_id=X`, os dois endpoints do dashboard, aplicados sobre os
  dados seed (24 terminais, cerca de 32 mil medições).
- **Duração:** 120 s de publicação por cenário, seguidos de dreno até todas as mensagens
  serem gravadas (limite de 15 min).
- **Repetições:** 3 por cenário. Cada repetição só começa com o sistema em repouso: fila vazia,
  1 worker e 1 réplica do backend.

**Métricas**

| Métrica | Definição |
|---|---|
| Vazão (msg/s) | medições persistidas ÷ (última gravação − primeira publicação) |
| Latência fim a fim | t(linha visível no MySQL) − t(publicação). Cada mensagem carrega um marcador único (`terminal_id`, `consumo` = nº de sequência). Um *poller* lê `dados` a cada 25 ms, então a resolução é de ~25 ms |
| Resposta da API p95 | percentil 95 das requisições com HTTP 200 |
| Perda | publicadas − persistidas (QoS 0, igual ao firmware) |
| Apoio à discussão | profundidade da fila e réplicas do worker/backend a cada 5 s; CPU e memória por pod a cada 15 s (`kubectl top`) |

**Controle de interferência:** os containers Docker de outro projeto (`qimed*`) são parados
durante a campanha e religados no `trap` de saída. A lista fica em `containers_pausados.txt`.

**Limpeza:** todos os registros de teste usam o prefixo `loadtest-` e MACs `02:00:00:00:xx:xx`
(localmente administrados). `fixtures.py cleanup` apaga esses terminais e suas medições.

## 3. Como reproduzir

```bash
cd artigo
uv venv .venv && uv pip install -p .venv/bin/python -r requirements.txt
bash carga/run_all.sh                     # ~1 h; DEVICES="10 100 1000" REPS=3 DURATION=120
sudo bash tco/medir_potencia.sh 300       # com a pilha ociosa, depois da campanha
python3 tco/tco.py
```

## 4. Ameaças à validade (declarar no artigo)

1. **Banco de dados:** o K3s executa **uma instância MySQL** (`replicas: 1`, GTID desligado).
   O InnoDB Cluster de 3 nós com MySQL Router existe só no `docker-compose.yml`. Por decisão
   dos autores, o texto do artigo foi corrigido para descrever a implantação testada e trata a
   replicação como trabalho futuro.
2. **Nó único:** gerador de carga e cluster dividem o mesmo host (i5-13450HX, 7,4 GiB de RAM),
   então a CPU do gerador compete com a do sistema. Os números são um limite inferior de
   desempenho.
3. **Intervalo acelerado (1 s):** é um teste de estresse, não o regime nominal (10 min).
4. **Resolução da latência:** ~25 ms, por causa do período do *poller*.
5. **TCO:** a potência é medida só no domínio RAPL `psys`, sem tela nem perdas da fonte. O preço
   do servidor usa como referência um notebook de varejo com a mesma CPU, a tarifa é a B3 da
   Enel CE com tributos estimados em 25%, e manutenção (10% a.a.) e conectividade (0) são
   premissas. Tudo isso está em `tco/parametros.json`.

## 5. Registro da execução (04/12/2026)

- Campanha 10/100 disp.: `resultados/carga/20261204-153602` (link `ultimo`).
- Cenário 1000 disp.: a primeira tentativa falhou porque o paho 1.6 usa `select()`, que não
  aceita descritores acima de 1024 (FD_SETSIZE). O `load_test.py` passou a usar processos
  publicadores de até 200 clientes cada. A campanha de 1000 foi refeita e as pastas `d1000_r*`
  foram movidas para a mesma execução (`ambiente_campanha_1000.txt` descreve o ambiente dela).
- `drain_after_publish_s` das execuções de 1000 foi recalculado a partir de `messages.csv`.
  A referência anterior era o fim da coleta dos resultados e não a última publicação; a
  correção já está no script. Vazão e latências não foram afetadas.
- Pendentes: dados do alicate (Seç. 4.3, autores) e potência medida (`tco/medir_potencia.sh`).
