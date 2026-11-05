# PulseEnergy (TCC) - Monitoramento e Predição de Consumo de Energia

Projeto desenvolvido como Trabalho de Conclusão de Curso (TCC). O sistema monitora medições de consumo de energia em tempo real através de dispositivos IoT via protocolo MQTT, processa eventos com RabbitMQ e Laravel, armazena em banco MySQL, prevê séries temporais com um serviço em Python/FastAPI e exibe dashboards e relatórios através de uma aplicação Flutter.

---

## 🛠️ Arquitetura e Tecnologias

- **Backend API & Worker**: [Laravel 12](https://laravel.com/) (PHP 8.4)
- **Frontend**: [Flutter Web / Mobile](https://flutter.dev/)
- **Serviço de Predição**: [FastAPI](https://fastapi.tiangolo.com/) (Python 3.11 com SQLAlchemy, Pandas e PyMySQL)
- **Message Broker / IoT**: [RabbitMQ](https://www.rabbitmq.com/) com plugins AMQP e MQTT habilitados
- **Banco de Dados**: Cluster Distribuído de Alta Disponibilidade [MySQL 8.0 InnoDB Cluster](https://dev.mysql.com/doc/refman/8.0/en/mysql-innodb-cluster-userguide.html) (3 nós com Group Replication via consenso Paxos) + [MySQL Router](https://dev.mysql.com/doc/mysql-router/8.0/en/) para segregação de Leitura/Escrita (Read/Write Splitting) e Failover Automático
- **Gerenciador de Banco**: [phpMyAdmin](https://www.phpmyadmin.net/)
- **Orquestração**: [Docker Compose](https://docs.docker.com/compose/)

---

## 📋 Pré-requisitos

Antes de iniciar, certifique-se de ter instalado em sua máquina:

- [Git](https://git-scm.com/)
- [Docker](https://docs.docker.com/get-docker/) e **Docker Compose** (versão 2.x recomendada)

---

## 🚀 Passo a Passo: Clonar e Rodar com Docker Compose

### 1. Clonar o Repositório

```bash
git clone https://github.com/PabloKauan-TI/TCC.git
cd TCC
```

---

### 2. Configurar os Arquivos de Ambiente (`.env`)

O projeto é dividido em múltiplos serviços e depende da configuração correta de seus arquivos de ambiente antes de inicializar:

#### A) Backend Laravel (`laravel/.env`)

Copie o arquivo de exemplo para criar o `.env` do Laravel:

```bash
cp laravel/.env.example laravel/.env
```

> [!IMPORTANT]
> **Atenção ao `APP_KEY` do Laravel:**
> O arquivo `.env` do Laravel precisa de uma chave válida definida na variável `APP_KEY` para que as funções de criptografia, sessões e autenticação via tokens Sanctum funcionem.
> 
> Você pode gerar uma chave nova automaticamente assim que subir o contêiner (veja o Passo 4), ou rodar agora se tiver o PHP instalado localmente:
> ```bash
> # Se tiver PHP instalado localmente:
> cd laravel && php artisan key:generate && cd ..
> ```
> Caso contrário, **não se preocupe**, geraremos essa chave diretamente dentro do contêiner Docker no Passo 4.

Verifique se as credenciais de banco e mensageria no `laravel/.env` estão alinhadas com o `docker-compose.yml`:

```dotenv
APP_NAME=PulseEnergy
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:9000

# Conexão com o cluster MySQL gerenciado pelo MySQL Router
DB_CONNECTION=mysql
DB_HOST=mysql-router
DB_PORT=6446
DB_WRITE_HOST=mysql-router
DB_WRITE_PORT=6446
DB_READ_HOST=mysql-router
DB_READ_PORT=6447
DB_DATABASE=app
DB_USERNAME=Pablo_K
DB_PASSWORD=P4bl01234.

# Conexão com o RabbitMQ
RABBITMQ_HOST=rabbitmq
RABBITMQ_PORT=5672
RABBITMQ_USER=admin
RABBITMQ_PASSWORD=P4bl01234
RABBITMQ_VHOST=/
```

#### B) Serviço de Predição (`predictor/app/.env`)

Copie o arquivo de exemplo da aplicação Python/FastAPI:

```bash
cp predictor/app/.env.example predictor/app/.env
```

O arquivo `predictor/app/.env` deve conter a URL de conexão com o banco MySQL via SQLAlchemy:

```dotenv
DATABASE_URL=mysql+pymysql://Pablo_K:P4bl01234.@mysql-router:6447/app
MODEL_DIR=models
```

#### C) Frontend Flutter (`frontend/.env`)

Copie o arquivo de exemplo para o frontend:

```bash
cp frontend/.env.example frontend/.env
```

Configuração padrão da URL da API:

```dotenv
API_URL=http://localhost:9000/api
```

*(Caso for rodar no emulador Android fora do Docker, use `http://10.0.2.2:9000/api`).*

---

### 3. Construir e Iniciar os Contêineres

Execute o comando para construir as imagens e subir os contêineres em segundo plano (`-d`):

```bash
docker compose up -d --build
```

Para verificar se todos os serviços subiram com sucesso e se os healthchecks estão saudáveis:

```bash
docker compose ps
```

---

### 4. Configurar a Chave da Aplicação (`APP_KEY`) e o Banco de Dados

Com os contêineres em execução, execute os comandos do Laravel dentro do contêiner `laravel-backend`:

#### 🔑 Gerar a `APP_KEY` do Laravel
Se você não gerou o `APP_KEY` previamente, gere agora com o comando:

```bash
docker compose exec backend php artisan key:generate
```

#### 📦 Executar as Migrações do Banco de Dados
Crie as tabelas necessárias no MySQL:

```bash
docker compose exec backend php artisan migrate
```

*(Opcional)* Para rodar com dados iniciais de teste (seeders):

```bash
docker compose exec backend php artisan migrate --seed
```

#### 🔒 Ajustar Permissões de Armazenamento e Cache
Caso ocorram erros de escrita em logs ou sessão:

```bash
docker compose exec backend chmod -R 777 storage bootstrap/cache
```

---

## 🌐 Serviços e Portas de Acesso

Com tudo em execução, os seguintes serviços estarão disponíveis:

| Serviço | Descrição | Endereço / Porta | Credenciais Padrão |
| :--- | :--- | :--- | :--- |
| **Frontend Web** | Aplicação Flutter Web | [http://localhost:8080](http://localhost:8080) | Email: `admin@example.com`<br>Senha: `password` |
| **Backend API** | API REST Laravel | [http://localhost:9000](http://localhost:9000) | — |
| **Swagger API (Laravel)** | Documentação Swagger da API | [http://localhost:9000/api/documentation](http://localhost:9000/api/documentation) | Bearer Token (Sanctum) |
| **phpMyAdmin** | Painel Web do MySQL | [http://localhost:8081](http://localhost:8081) | Servidor: `mysql-router`<br>Porta: `6446`<br>Usuário: `Pablo_K`<br>Senha: `P4bl01234.` |
| **RabbitMQ UI** | Painel de Gestão RabbitMQ | [http://localhost:15672](http://localhost:15672) | Usuário: `admin`<br>Senha: `P4bl01234` |
| **RabbitMQ MQTT** | Broker MQTT para IoT | `localhost:1883` | Usuário: `admin`<br>Senha: `P4bl01234` |
| **Predictor API** | Serviço de Machine Learning / Docs | [http://localhost:8002/docs](http://localhost:8002/docs) | Swagger interativo |
| **MySQL Cluster (Router R/W)** | Entrada de Escrita do Cluster | `localhost:6446` (ou `3306`) | Banco: `app`<br>Usuário: `Pablo_K`<br>Senha: `P4bl01234.` |
| **MySQL Cluster (Router R/O)** | Entrada de Leitura Balanceada | `localhost:6447` | Banco: `app`<br>Usuário: `Pablo_K`<br>Senha: `P4bl01234.` |
| **Worker MQTT** | Consumidor de filas Laravel | Contêiner em segundo plano (`laravel-worker`) | — |

---

## 🛠️ Comandos Úteis do Dia a Dia

- **Visualizar logs de todos os serviços em tempo real:**
  ```bash
  docker compose logs -f
  ```

- **Visualizar logs de um serviço específico (ex: backend ou worker):**
  ```bash
  docker compose logs -f backend
  docker compose logs -f worker
  ```

- **Acessar o terminal interativo do backend:**
  ```bash
  docker compose exec backend bash
  ```

- **Limpar caches do Laravel:**
  ```bash
  docker compose exec backend php artisan config:clear
  docker compose exec backend php artisan cache:clear
  docker compose exec backend php artisan route:clear
  ```

- **Parar todos os serviços:**
  ```bash
  docker compose stop
  ```

- **Parar e remover os contêineres e redes:**
  ```bash
  docker compose down
  ```

- **Remover contêineres junto com os volumes de dados (Reset geral do banco):**
  > [!WARNING]
  > Esse comando apagará todos os dados salvos no MySQL (`mysql-data`).
  ```bash
  docker compose down -v
  ```

---

## ❓ Resolução de Problemas Comuns

1. **Erro `No application encryption key has been specified`**:
   - Causa: A variável `APP_KEY` no `laravel/.env` está vazia ou ausente.
   - Solução: Execute `docker compose exec backend php artisan key:generate` e reinicie o contêiner com `docker compose restart backend`.

2. **Erro `SQLSTATE[HY000] [2002] Connection refused`**:
   - Causa: O Laravel tentou se conectar antes do MySQL concluir a inicialização.
   - Solução: Aguarde alguns segundos até o healthcheck do MySQL ficar `healthy` (`docker compose ps`) e tente novamente.

3. **Falha de Permissões nas pastas `storage` ou `bootstrap/cache`**:
   - Solução: Execute `docker compose exec backend chmod -R 777 storage bootstrap/cache`.
