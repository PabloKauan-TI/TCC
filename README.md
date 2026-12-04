# Pulse Energy — Monitoramento e Previsão de Consumo de Energia (TCC)

Plataforma IoT para monitorar e prever o consumo de energia elétrica. Dispositivos ESP32 + PZEM-004T
publicam medições via **MQTT** no **RabbitMQ**; um *worker* Laravel (padrão *Observer*) consome a fila
e grava no **MySQL**; uma **API REST** (Laravel) expõe os dados; um serviço **FastAPI** gera previsões
de séries temporais; e um app **Flutter** exibe os dashboards.

```
ESP32/PZEM ──MQTT──▶ RabbitMQ ──fila "dados"──▶ Worker Laravel ──▶ MySQL ◀── API Laravel ◀── Frontend Flutter
                                                                     ▲
                                                         Predictor FastAPI (modelos .pkl)
```

| Pasta | Conteúdo |
|---|---|
| `laravel/` | API REST, worker MQTT (`php artisan mqtt:consume`), migrations e **seeders** |
| `frontend/` | App Flutter (web/mobile) |
| `predictor/` | Serviço de previsão FastAPI (modelos diário e semanal em `app/models/`) |
| `RabbitMQ/` | Configuração do broker (plugin MQTT, fila `dados`, binding `energy.#`) |
| `mysql-cluster/` | Configuração do MySQL InnoDB Cluster (3 nós), usada **só no Docker Compose** |
| `k3s/` | Manifestos Kubernetes (K3s): apps, autoescalonamento (HPA/KEDA), ingress, observabilidade |
| `tests/` | Scripts de carga avulsos (MQTT e HTTP) |
| `artigo/` | Testes de carga e cálculo de custos usados no artigo (ver `artigo/README.md`) |

Firmware do dispositivo: [PabloKauan-TI/IoT-Energy-Monitoring-Device](https://github.com/PabloKauan-TI/IoT-Energy-Monitoring-Device).

---

## 1. Como rodar o sistema

Há duas formas. Use **Docker Compose** para desenvolvimento e **K3s** para a implantação com
autoescalonamento e observabilidade. Não rode as duas ao mesmo tempo, porque elas usam as mesmas
portas (1883, 9000…).

### Opção A — Docker Compose (desenvolvimento)

**Pré-requisitos:** Git, Docker e Docker Compose v2.

```bash
git clone https://github.com/PabloKauan-TI/TCC.git
cd TCC

# Arquivos de ambiente
cp laravel/.env.example laravel/.env
cp predictor/app/.env.example predictor/app/.env
cp frontend/.env.example frontend/.env     # ajuste API_URL (ver abaixo)

# Sobe tudo (MySQL InnoDB Cluster de 3 nós + Router, RabbitMQ, backend, worker, predictor, frontend)
docker compose up -d --build
docker compose ps                          # aguarde mysql-router e rabbitmq ficarem "healthy"
```

Na primeira execução, gere a chave e crie as tabelas:

```bash
docker compose exec backend php artisan key:generate
docker compose exec backend php artisan migrate
docker compose restart backend worker
```

> **`frontend/.env`:** a API do Compose responde em `http://localhost:9000/api`. No emulador
> Android, use `http://10.0.2.2:9000/api`. O `.env.example` traz a porta 8100, que não é a usada
> pelo Compose.

**Serviços (Docker Compose)**

| Serviço | Endereço |
|---|---|
| Frontend web | http://localhost:8080 |
| API REST | http://localhost:9000/api |
| Swagger da API | http://localhost:9000/api/documentation |
| Predictor (Swagger) | http://localhost:8002/docs |
| RabbitMQ (painel) | http://localhost:15672 — `admin` / `P4bl01234` |
| MQTT (dispositivos) | `localhost:1883` — `admin` / `P4bl01234` |
| phpMyAdmin | http://localhost:8081 |
| MySQL R/W · R/O (Router) | `localhost:6446` · `localhost:6447` — `Pablo_K` / `P4bl01234.`, banco `app` |

Para parar: `docker compose stop`. Para apagar também os dados: `docker compose down -v`
(**isso apaga o banco**).

### Opção B — K3s (implantação)

A implantação K3s usa **uma instância** de MySQL e de RabbitMQ (StatefulSets com volume
persistente), HPA na API e no predictor, e KEDA para escalar o worker de 1 a 10 réplicas conforme
o tamanho da fila.

**1. Instalar o K3s e o KEDA** (nó único; pede `sudo`):

```bash
bash k3s/install-k3s.sh
```

**2. Construir as imagens e importá-las no K3s.** Os manifestos usam `pulse-backend:latest`,
`pulse-predictor:latest` e `pulse-frontend:latest` com `imagePullPolicy: IfNotPresent`, então as
imagens precisam estar no containerd do K3s:

```bash
docker build -t pulse-backend:latest   laravel
docker build -t pulse-predictor:latest predictor
docker build -t pulse-frontend:latest  frontend
for img in pulse-backend pulse-predictor pulse-frontend; do
  docker save $img:latest | sudo k3s ctr images import -
done
```

**3. Aplicar os manifestos** (para uso local, aplique `04-ingress-local.yaml` e não `04-ingress.yaml`,
que exige domínio próprio e cert-manager):

```bash
kubectl apply -f k3s/00-config.yaml
kubectl apply -f k3s/01-storage-db.yaml
kubectl apply -f k3s/02-apps.yaml
kubectl apply -f k3s/03-autoscaling.yaml
kubectl apply -f k3s/04-ingress-local.yaml
kubectl apply -f k3s/05-monitoring.yaml
kubectl -n pulse get pods -w            # aguarde todos ficarem Running/Ready
```

As migrations rodam sozinhas: o `initContainer` do backend executa `php artisan migrate --force`.

**Serviços (K3s, via Traefik)**

| Serviço | Endereço |
|---|---|
| Frontend | http://app.localhost ou http://localhost |
| API REST | http://api.localhost/api (também em `http://localhost:9000/api`) |
| phpMyAdmin | http://pma.localhost |
| Grafana | http://grafana.localhost (`admin` / `admin`) |
| Prometheus | http://prometheus.localhost |
| MQTT (dispositivos) | porta `1883` do nó |

**Parar e religar sem perder dados**

```bash
# parar
kubectl -n pulse annotate scaledobject laravel-worker-scaler autoscaling.keda.sh/paused-replicas="0" --overwrite
kubectl -n pulse scale deploy --all --replicas=0
kubectl -n pulse scale statefulset --all --replicas=0

# religar
kubectl -n pulse scale statefulset --all --replicas=1
kubectl -n pulse scale deploy --all --replicas=1
kubectl -n pulse annotate scaledobject laravel-worker-scaler autoscaling.keda.sh/paused-replicas-
```

---

## 2. Como popular o banco (seeds) para visualizar no sistema

Os seeders criam um ambiente de demonstração completo, para que os dashboards já mostrem dados:

| Seeder | O que cria |
|---|---|
| `UserSeeder` | Usuários `pablo@example.com` e `admin@pulseenergy.com` |
| `SetorSeeder` | 4 setores **para cada usuário**: Produção Industrial, Climatização & HVAC, Data Center & TI, Administrativo & Iluminação |
| `AparelhoSeeder` | Aparelhos por setor (ex.: Torno CNC Romi, Chiller Carrier…) |
| `TerminalSeeder` | Um terminal (ESP32) por aparelho, com MAC `AA:BB:CC:…` |
| `DadoSeeder` | Medições sintéticas dos **últimos ~5 meses** (do início do mês de 5 meses atrás até agora), em intervalos de 15 min a 4 h, com perfis por hora do dia e fim de semana |

**Rodar os seeds**

```bash
# Docker Compose
docker compose exec backend php artisan db:seed

# K3s (APP_ENV=production exige --force)
kubectl -n pulse exec deploy/backend -- php artisan db:seed --force
```

Para **recriar o banco do zero** e popular (apaga todos os dados):

```bash
docker compose exec backend php artisan migrate:fresh --seed
kubectl -n pulse exec deploy/backend -- php artisan migrate:fresh --seed --force   # K3s
```

> O `DadoSeeder` gera dezenas de milhares de linhas e pode levar alguns minutos.
> Rodar `db:seed` duas vezes **duplica as medições**. Para repetir, use `migrate:fresh --seed`.

**Visualizar no sistema:** abra o frontend e entre com um dos usuários:

| Usuário | Senha | Observação |
|---|---|---|
| `admin@example.com` | `password` | criado pela *migration* de usuários; recebe os setores/terminais do seed |
| `pablo@example.com` | `P4bl01234.` | criado pelo `UserSeeder` |
| `admin@pulseenergy.com` | `password123` | criado pelo `UserSeeder` |

No dashboard, escolha um setor ou terminal para ver o histórico de consumo, os gráficos por hora e
por dia e as previsões.

---

## 3. Como testar o sistema

### 3.1 Testes automatizados

**Backend (Laravel / PHPUnit).** Roda em SQLite em memória (`phpunit.xml`), sem tocar no banco real:

```bash
docker compose exec backend php artisan test     # ou, com PHP local: cd laravel && composer test
```

**Frontend (Flutter).** Testes de widgets, modelos, gráficos e da calculadora de energia em `frontend/test/`:

```bash
cd frontend
flutter pub get
flutter test
```

### 3.2 Teste fim a fim: simular um dispositivo

Publique uma medição como o ESP32 faria e confira se ela chega ao banco e ao dashboard.
O exemplo usa o terminal `1` do seed (MAC `AA:BB:CC:11:01:01`). O tópico segue o firmware
(`energy.<mac>`), e o payload usa os mesmos campos:

```bash
mosquitto_pub -h localhost -p 1883 -u admin -P P4bl01234 \
  -t 'energy.AA:BB:CC:11:01:01' \
  -m '{"terminal_id":1,"aparelho_id":1,"data":"04/12/2026 10:00:00",
       "tensao":220.1,"corrente":0.94,"potencia":130.5,"consumo":12.3,
       "frequencia":60.0,"fator_potencia":0.62}'
```

Depois confira:

1. **Fila:** no painel do RabbitMQ, a fila `dados` recebe e esvazia a mensagem.
2. **Worker:** `docker compose logs -f worker` mostra `Medicao MQTT salva com sucesso`.
   No K3s, use `kubectl -n pulse logs deploy/laravel-worker -f`.
3. **API:** faça login e consulte as medições do terminal:

```bash
TOKEN=$(curl -s -X POST http://localhost:9000/api/login -H 'Accept: application/json' \
  -d email=admin@example.com -d password=password | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')
curl -s -H "Authorization: Bearer $TOKEN" -H 'Accept: application/json' \
  'http://localhost:9000/api/terminals/1/dados?limit=5'
```

4. **Previsão:** em `http://localhost:8002/docs` (Compose), chame `POST /prediction/` com, por
   exemplo, `{"terminal_id": 1, "frequency": "daily"}`. Use `"weekly"` para a previsão semanal.
5. **Dashboard:** a nova medição aparece no histórico do terminal no frontend.

> Sem `mosquitto_pub`, use qualquer cliente MQTT (MQTT Explorer, `paho-mqtt` em Python) com os
> mesmos tópico, usuário e payload.

### 3.3 Testes de carga e escalabilidade

| Script | O que faz |
|---|---|
| `artigo/carga/run_all.sh` | **Campanha completa do artigo** no K3s: simula 10/100/1000 dispositivos MQTT + 20 usuários da API, mede vazão, latência fim a fim e p95 da API, e gera a tabela LaTeX. Cria e remove os próprios terminais de teste (`loadtest-*`). Instruções em `artigo/README.md`. |
| `tests/test_iot_load.py` | Rajada simples: 30 sensores × 100 mensagens MQTT |
| `tests/load_test_http.py` | Estresse HTTP em estágios (20 → 80 → 10 usuários) contra a API |

```bash
# campanha do artigo (K3s rodando; ~1 h)
cd artigo
uv venv .venv && uv pip install -p .venv/bin/python -r requirements.txt
bash carga/run_all.sh
```

Durante os testes de carga no K3s, acompanhe fila, réplicas e CPU no **Grafana** (dashboard
*PulseEnergy — Monitoramento Integrado & Métricas IoT*).

---

## 4. Problemas comuns

| Sintoma | Solução |
|---|---|
| `No application encryption key has been specified` | `docker compose exec backend php artisan key:generate` e reinicie `backend`/`worker` |
| `SQLSTATE[HY000] [2002] Connection refused` | O MySQL ainda está iniciando. Aguarde `mysql-router` ficar `healthy` (`docker compose ps`) |
| Erro de escrita em `storage/` ou `bootstrap/cache` | `docker compose exec backend chmod -R 777 storage bootstrap/cache` |
| Mensagem MQTT não aparece no banco | O terminal precisa existir (`terminal_id` do payload ou MAC do tópico). Verifique os logs do worker |
| Pods `ErrImagePull` / `ImagePullBackOff` no K3s | As imagens `pulse-*` não foram importadas no K3s (Opção B, passo 2) |
| Worker não escala no K3s | Verifique se o KEDA está instalado (`kubectl get pods -n keda`) e se o ScaledObject não está pausado |
| Dashboard vazio | Rode os seeds (seção 2) e entre com um usuário que tenha setores |
