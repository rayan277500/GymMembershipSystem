#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

UPDATE_IP_ONLY=false

if [[ "${1:-}" == "--ip-only" ]]; then
  UPDATE_IP_ONLY=true
  SQL_ADDRESS=gymmembership.database.windows.net
  SQL_DATABASE=GymMembershipDB
else
  if ! command -v dotnet >/dev/null 2>&1; then
    echo "Install the .NET 10 SDK first."
    exit 1
  fi

  echo "SQL Server connection"
  read -r -p "SQL Server address [gymmembership.database.windows.net]: " SQL_ADDRESS
  SQL_ADDRESS=${SQL_ADDRESS:-gymmembership.database.windows.net}
  read -r -p "Database [GymMembershipDB]: " SQL_DATABASE
  SQL_DATABASE=${SQL_DATABASE:-GymMembershipDB}
fi

SQL_HOST=${SQL_ADDRESS#tcp:}
SQL_HOST=${SQL_HOST%%,*}

if [[ "$SQL_HOST" == *.database.windows.net ]]; then
  if ! command -v az >/dev/null 2>&1; then
    echo "Azure CLI is required for automatic IP updates."
    echo "Install it once on your Mac: brew install azure-cli"
    exit 1
  fi

  if ! command -v curl >/dev/null 2>&1; then
    echo "curl is required to detect the public IP address."
    exit 1
  fi

  if ! az account show --output none >/dev/null 2>&1; then
    echo "Sign in to Azure with the account that owns the SQL server."
    az login --output none
  fi

  AZURE_SUBSCRIPTION=${AZURE_SUBSCRIPTION:-Azure for Students}
  AZURE_RESOURCE_GROUP=${AZURE_RESOURCE_GROUP:-GymMembership-RG}
  AZURE_SERVER=${SQL_HOST%.database.windows.net}
  AZURE_RULE_NAME=GymMacCurrentIP

  if ! az account set --subscription "$AZURE_SUBSCRIPTION"; then
    echo "Could not select Azure subscription: $AZURE_SUBSCRIPTION"
    echo "Check your subscriptions with: az account list --output table"
    exit 1
  fi

  if ! PUBLIC_IP=$(curl -4 -fsS --connect-timeout 8 --max-time 15 https://api.ipify.org); then
    echo "Could not detect your public IPv4 address."
    exit 1
  fi

  if [[ ! "$PUBLIC_IP" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
    echo "Invalid IPv4 address returned: $PUBLIC_IP"
    exit 1
  fi

  echo "Current public IP: $PUBLIC_IP"
  echo "Updating the Azure SQL firewall for $AZURE_SERVER"

  if ! EXISTING_RULE=$(az sql server firewall-rule list \
    --resource-group "$AZURE_RESOURCE_GROUP" \
    --server "$AZURE_SERVER" \
    --query "[?name=='$AZURE_RULE_NAME'].name" \
    --output tsv); then
    echo "Could not read Azure SQL firewall rules. Check Azure permissions and subscription."
    exit 1
  fi

  if [[ "$EXISTING_RULE" == "$AZURE_RULE_NAME" ]]; then
    az sql server firewall-rule update \
      --resource-group "$AZURE_RESOURCE_GROUP" \
      --server "$AZURE_SERVER" \
      --name "$AZURE_RULE_NAME" \
      --start-ip-address "$PUBLIC_IP" \
      --end-ip-address "$PUBLIC_IP" \
      --output none
  else
    az sql server firewall-rule create \
      --resource-group "$AZURE_RESOURCE_GROUP" \
      --server "$AZURE_SERVER" \
      --name "$AZURE_RULE_NAME" \
      --start-ip-address "$PUBLIC_IP" \
      --end-ip-address "$PUBLIC_IP" \
      --output none
  fi

  echo "Azure SQL firewall updated for $PUBLIC_IP."
  SQL_TRUST_CERT=False
else
  SQL_TRUST_CERT=True
fi

if [[ "$UPDATE_IP_ONLY" == true ]]; then
  echo "IP update complete. Refresh your website in the browser."
  exit 0
fi

read -r -p "SQL Server user [gymadminsql]: " SQL_USER
SQL_USER=${SQL_USER:-gymadminsql}
read -r -s -p "SQL Server password: " SQL_PASSWORD
echo

if [ -z "$SQL_PASSWORD" ]; then
  echo "Password is required."
  exit 1
fi

export ASPNETCORE_ENVIRONMENT=Development

if [[ "$SQL_ADDRESS" == *,* ]]; then
  SQL_ENDPOINT=${SQL_ADDRESS#tcp:}
else
  SQL_ENDPOINT="$SQL_HOST,1433"
fi

dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=tcp:$SQL_ENDPOINT;Database=$SQL_DATABASE;User Id=$SQL_USER;Password=$SQL_PASSWORD;Encrypt=True;TrustServerCertificate=$SQL_TRUST_CERT;Connection Timeout=30;ConnectRetryCount=3;ConnectRetryInterval=10"

unset SQL_PASSWORD

dotnet restore
dotnet run -- --seed-demo
dotnet run
