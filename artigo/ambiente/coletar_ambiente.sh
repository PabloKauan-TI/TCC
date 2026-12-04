#!/usr/bin/env bash
# Coleta a descrição do ambiente experimental (Seção 4.2 do artigo: nós, hardware, rede, MySQL, RabbitMQ).
# Uso: bash artigo/ambiente/coletar_ambiente.sh > artigo/resultados/ambiente.txt
set -u
NS=pulse
sec() { printf '\n===== %s =====\n' "$1"; }

sec "Data";                date -Iseconds
sec "Nós do cluster K3s";  kubectl get nodes -o wide
sec "Versão K3s";          k3s --version 2>/dev/null | head -1
sec "CPU";                 lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core|Socket|MHz'
sec "Memória";             free -h
sec "Armazenamento (/)";   df -h / | tail -1; lsblk -d -o NAME,SIZE,ROTA,MODEL 2>/dev/null | grep -v loop
sec "Sistema operacional"; grep PRETTY_NAME /etc/os-release; uname -r
sec "Rede do cluster (CNI / pods / serviços)"
kubectl get nodes -o jsonpath='{.items[*].spec.podCIDR}{"\n"}'
kubectl -n kube-system get pods -o name | grep -E 'traefik|svclb|coredns|metrics' || true
ip -br addr | grep -E 'flannel|cni|wl|en' || true

sec "Workloads do namespace $NS (réplicas, requests/limits)"
kubectl -n $NS get deploy,statefulset -o custom-columns='KIND:.kind,NAME:.metadata.name,REPLICAS:.spec.replicas,IMAGE:.spec.template.spec.containers[0].image,CPU_REQ:.spec.template.spec.containers[0].resources.requests.cpu,CPU_LIM:.spec.template.spec.containers[0].resources.limits.cpu,MEM_REQ:.spec.template.spec.containers[0].resources.requests.memory,MEM_LIM:.spec.template.spec.containers[0].resources.limits.memory'
sec "Autoescalonamento (HPA / KEDA)"
kubectl -n $NS get hpa
kubectl -n $NS get scaledobject -o custom-columns='NAME:.metadata.name,MIN:.spec.minReplicaCount,MAX:.spec.maxReplicaCount,POLL:.spec.pollingInterval,QUEUE:.spec.triggers[0].metadata.queueName,MSGS_PER_REPLICA:.spec.triggers[0].metadata.value'

sec "MySQL"
kubectl -n $NS exec mysql-0 -- sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -N -e "SELECT VERSION(); SHOW VARIABLES WHERE Variable_name IN (\"innodb_buffer_pool_size\",\"max_connections\",\"gtid_mode\",\"group_replication_group_name\",\"performance_schema\",\"innodb_flush_log_at_trx_commit\");" 2>/dev/null'
sec "RabbitMQ"
kubectl -n $NS exec rabbitmq-0 -c rabbitmq -- rabbitmqctl version 2>/dev/null
kubectl -n $NS exec rabbitmq-0 -c rabbitmq -- rabbitmqctl list_queues -q name type durable arguments 2>/dev/null
kubectl -n $NS exec rabbitmq-0 -c rabbitmq -- rabbitmqctl list_bindings -q source_name destination_name routing_key 2>/dev/null | grep dados
kubectl -n $NS exec rabbitmq-0 -c rabbitmq -- rabbitmq-plugins list -e -m 2>/dev/null
sec "Consumidor (prefetch)"
grep -n 'basic_qos' "$(dirname "$0")/../../laravel/app/Services/RabbitMQService.php"
