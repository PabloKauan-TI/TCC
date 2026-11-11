#!/usr/bin/env bash
# ==============================================================================
# Script de Preparação e Instalação: K3s Single-Node + KEDA + Cert-Manager
# Foco: Baixo Consumo de Recursos, Alta Resiliência e Autoscaling
# ==============================================================================

set -euo pipefail

# Cores para feedback no terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}======================================================${NC}"
echo -e "${BLUE}>>> Iniciando provisionamento do cluster K3s Single-Node <<<${NC}"
echo -e "${BLUE}======================================================${NC}"

# 1. Instalação do K3s
# Otimizações para nó único:
# - Permissões 644 no kubeconfig para acesso simplificado
# - Redução de timeouts de tolerância para recuperação rápida de pods
# - Mantém Traefik (Ingress nativo), Local-Path (armazenamento leve) e Metrics-Server
echo -e "\n${YELLOW}[1/4] Instalando K3s com flags de otimização de recursos...${NC}"
curl -sfL https://get.k3s.io | sh -s - \
  --write-kubeconfig-mode 644 \
  --kube-apiserver-arg="default-not-ready-toleration-seconds=10" \
  --kube-apiserver-arg="default-unreachable-toleration-seconds=10"

# Configura KUBECONFIG para o usuário atual
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
mkdir -p "$HOME/.kube"
sudo cp /etc/rancher/k3s/k3s.yaml "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"

echo -e "${GREEN}✓ K3s instalado com sucesso.${NC}"
echo -e "Aguardando o nó atingir o status Ready..."
kubectl wait --for=condition=Ready node --all --timeout=60s

# 2. Instalação do Cert-Manager (SSL gratuito Let's Encrypt)
#echo -e "\n${YELLOW}[2/4] Instalando Cert-Manager v1.17.1 para automação de certificados SSL...${NC}"
#kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.17.1/cert-manager.yaml

#echo -e "Aguardando cert-manager estar pronto..."
#kubectl rollout status deployment/cert-manager -n cert-manager --timeout=120s
#kubectl rollout status deployment/cert-manager-webhook -n cert-manager --timeout=120s
#echo -e "${GREEN}✓ Cert-Manager instalado e operacional.${NC}"

# 3. Instalação do KEDA (Kubernetes Event-driven Autoscaling)
echo -e "\n${YELLOW}[3/4] Instalando KEDA v2.16.1 para autoscaling orientado a filas (RabbitMQ)...${NC}"
kubectl apply --server-side -f https://github.com/kedacore/keda/releases/download/v2.16.1/keda-2.16.1.yaml

echo -e "Aguardando pods do KEDA..."
kubectl rollout status deployment/keda-operator -n keda --timeout=120s
kubectl rollout status deployment/keda-metrics-apiserver -n keda --timeout=120s
echo -e "${GREEN}✓ KEDA instalado e operacional.${NC}"

# 4. Verificação de Integridade
echo -e "\n${YELLOW}[4/4] Verificando componentes do cluster...${NC}"
kubectl get nodes -o wide
echo ""
kubectl get pods -A

echo -e "\n${GREEN}======================================================${NC}"
echo -e "${GREEN}✓ Instalação concluída com sucesso!${NC}"
echo -e "${GREEN}Você já pode aplicar os manifestos com:${NC}"
echo -e "${BLUE}  kubectl apply -f k8s/${NC}"
echo -e "${GREEN}======================================================${NC}"
