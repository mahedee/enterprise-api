#!/usr/bin/env bash
set -euo pipefail
: "${SUBSCRIPTION_ID:?}"; : "${RESOURCE_GROUP:?}"; : "${ACR_NAME:?}"; : "${AKS_NAME:?}"; : "${GITHUB_ORG:?}"; : "${GITHUB_REPO:?}"
IDENTITY_NAME="id-github-aks-deploy"
AKS_ID=$(az aks show -g "$RESOURCE_GROUP" -n "$AKS_NAME" --query id -o tsv)
az identity create -g "$RESOURCE_GROUP" -n "$IDENTITY_NAME"
CLIENT_ID=$(az identity show -g "$RESOURCE_GROUP" -n "$IDENTITY_NAME" --query clientId -o tsv)
PRINCIPAL_ID=$(az identity show -g "$RESOURCE_GROUP" -n "$IDENTITY_NAME" --query principalId -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)
ACR_ID=$(az acr show -n "$ACR_NAME" --query id -o tsv)
az role assignment create --assignee-object-id "$PRINCIPAL_ID" --assignee-principal-type ServicePrincipal --role "AcrPush" --scope "$ACR_ID"
az role assignment create --assignee-object-id "$PRINCIPAL_ID" --assignee-principal-type ServicePrincipal --role "Azure Kubernetes Service Cluster User Role" --scope "$AKS_ID"
az role assignment create --assignee-object-id "$PRINCIPAL_ID" --assignee-principal-type ServicePrincipal --role "Azure Kubernetes Service RBAC Cluster Admin" --scope "$AKS_ID"
# Configure a federated credential for each GitHub Environment subject.
for env in dev qa uat staging production; do
  cat > "${env}-federated-credential.json" <<JSON
{"name":"github-${env}","issuer":"https://token.actions.githubusercontent.com","subject":"repo:${GITHUB_ORG}/${GITHUB_REPO}:environment:${env}","description":"GitHub Actions ${env} deployment","audiences":["api://AzureADTokenExchange"]}
JSON
  az identity federated-credential create --resource-group "$RESOURCE_GROUP" --identity-name "$IDENTITY_NAME" --name "github-${env}" --parameters "@${env}-federated-credential.json"
  rm "${env}-federated-credential.json"
done
printf 'AZURE_CLIENT_ID=%s\nAZURE_TENANT_ID=%s\nAZURE_SUBSCRIPTION_ID=%s\n' "$CLIENT_ID" "$TENANT_ID" "$SUBSCRIPTION_ID"
