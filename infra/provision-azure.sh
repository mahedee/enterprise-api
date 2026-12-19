#!/usr/bin/env bash
set -euo pipefail

: "${SUBSCRIPTION_ID:?Set SUBSCRIPTION_ID}"
: "${LOCATION:=canadacentral}"
: "${RESOURCE_GROUP:=rg-enterpriseapi-aks}"
: "${ACR_NAME:?Set globally unique ACR_NAME (5-50 lowercase alphanumeric)}"
: "${AKS_NAME:=aks-enterpriseapi}"

az account set --subscription "$SUBSCRIPTION_ID"
az group create --name "$RESOURCE_GROUP" --location "$LOCATION"
az acr create --resource-group "$RESOURCE_GROUP" --name "$ACR_NAME" --sku Basic --admin-enabled false
az aks create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$AKS_NAME" \
  --location "$LOCATION" \
  --node-count 2 \
  --node-vm-size Standard_D2s_v5 \
  --enable-cluster-autoscaler --min-count 2 --max-count 4 \
  --enable-managed-identity \
  --enable-gateway-api \
  --enable-app-routing-istio \
  --attach-acr "$ACR_NAME" \
  --generate-ssh-keys
az aks get-credentials --resource-group "$RESOURCE_GROUP" --name "$AKS_NAME" --overwrite-existing
kubectl get nodes
kubectl get gatewayclass
