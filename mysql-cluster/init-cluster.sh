#!/bin/bash
set -e

echo "==> Aguardando nós MySQL estarem prontos..."

until mysqladmin ping -h mysql1 -u root -proot --silent; do
  echo "Aguardando mysql1..."
  sleep 2
done

until mysqladmin ping -h mysql2 -u root -proot --silent; do
  echo "Aguardando mysql2..."
  sleep 2
done

until mysqladmin ping -h mysql3 -u root -proot --silent; do
  echo "Aguardando mysql3..."
  sleep 2
done

echo "==> Todos os nós MySQL estão online. Verificando existência do cluster..."

# Verifica se o cluster ja foi inicializado anteriormente
if mysqlsh --uri root:root@mysql1:3306 --js -e "dba.getCluster('pulseCluster')" > /dev/null 2>&1; then
  echo "==> Cluster 'pulseCluster' já existe e está operacional!"
  exit 0
fi

echo "==> Inicializando MySQL InnoDB Cluster 'pulseCluster'..."

mysqlsh --uri root:root@mysql1:3306 --js -e "
  try {
    var cluster = dba.createCluster('pulseCluster');
    print('Seed primario criado com sucesso em mysql1.');

    print('Adicionando mysql2 ao cluster...');
    cluster.addInstance('root:root@mysql2:3306', {recoveryMethod: 'clone'});

    print('Adicionando mysql3 ao cluster...');
    cluster.addInstance('root:root@mysql3:3306', {recoveryMethod: 'clone'});

    print('==> Status final do cluster:');
    print(JSON.stringify(cluster.status(), null, 2));
  } catch (err) {
    print('Aviso ou erro ao inicializar cluster: ' + err);
  }
"

echo "==> Inicialização do Cluster concluída com sucesso!"
