#!/usr/bin/env bash
#
# Open WebUI + LiteLLM + Caddy on an Ubuntu EC2 instance, connected to Amazon Bedrock.
# Run ON THE EC2 INSTANCE (AWS Console -> EC2 -> Connect):
#
#   curl -fsSL https://raw.githubusercontent.com/TheResilientCollective/Guide-to-LLMs-in-Public-Health/HEAD/scripts/aws-openwebui.sh | bash
#
# Safe to re-run after a typo. If you change this file, keep docs/AWS - Bedrock.md in sync.

PUBLIC_IP=$(curl -s ifconfig.me)
echo ""
echo "=== YOUR SERVER IP ==="
echo "  $PUBLIC_IP"
echo "======================"
echo ""

# Prompts read from /dev/tty because "curl | bash" feeds the script itself on stdin.
read -p "1. Enter your AWS Region (press Enter for us-west-2): " AWS_REGION < /dev/tty
AWS_REGION=$(printf '%s' "$AWS_REGION" | tr -d '[:space:]')
AWS_REGION=${AWS_REGION:-us-west-2}

BEDROCK_API_KEY=""
while [ -z "$BEDROCK_API_KEY" ]; do
  read -p "2. Paste your Bedrock API key (starts with ABSK): " BEDROCK_API_KEY < /dev/tty
  BEDROCK_API_KEY=$(printf '%s' "$BEDROCK_API_KEY" | tr -d '[:space:]')
done

read -p "3. Do you already own a domain name (e.g., chat.myagency.org)? (yes/no): " HAS_DOMAIN < /dev/tty
HAS_DOMAIN=$(printf '%s' "$HAS_DOMAIN" | tr -d '[:space:]')
case "$HAS_DOMAIN" in
  [yY]|[yY][eE][sS])
    USE_DOMAIN="yes"
    echo ""
    echo "IMPORTANT: Create an A record for your domain pointing to:"
    echo "  $PUBLIC_IP"
    echo ""
    read -p "Press Enter once you have created the A record..." < /dev/tty
    DOMAIN=""
    while [ -z "$DOMAIN" ]; do
      read -p "Enter your domain name (e.g., chat.myagency.org): " DOMAIN < /dev/tty
      DOMAIN=$(printf '%s' "$DOMAIN" | sed -E 's#^https?://##; s#/.*$##' | tr -d '[:space:]')
    done
    ;;
  *)
    USE_DOMAIN="no"
    ;;
esac

echo ""
echo "Installing Docker, Caddy, LiteLLM Proxy, and Open WebUI (this takes 2-3 minutes)..."
sudo apt update && sudo apt install -y docker.io caddy openssl curl
sudo systemctl enable --now docker
sudo usermod -a -G docker "$USER"

sudo mkdir -p /etc/litellm
if [ -f /etc/litellm/master_key ]; then
  LITELLM_MASTER_KEY=$(sudo cat /etc/litellm/master_key)
else
  LITELLM_MASTER_KEY="sk-$(openssl rand -hex 32)"
  printf '%s' "$LITELLM_MASTER_KEY" | sudo tee /etc/litellm/master_key > /dev/null
fi

sudo tee /etc/litellm/config.yaml > /dev/null <<EOF
model_list:
  - model_name: "*"
    litellm_params:
      model: bedrock/*
      aws_region_name: $AWS_REGION
      api_key: os.environ/AWS_BEARER_TOKEN_BEDROCK

litellm_settings:
  check_provider_endpoint: true
EOF

sudo tee /etc/litellm/litellm.env > /dev/null <<EOF
LITELLM_MASTER_KEY=$LITELLM_MASTER_KEY
AWS_BEARER_TOKEN_BEDROCK=$BEDROCK_API_KEY
EOF
sudo chmod 644 /etc/litellm/config.yaml   # container runs as a non-root user and must read this
sudo chmod 600 /etc/litellm/master_key /etc/litellm/litellm.env

sudo docker network create open-webui-net 2>/dev/null || true
sudo docker rm -f litellm open-webui 2>/dev/null || true

sudo docker run -d --name litellm \
  --network open-webui-net \
  -p 127.0.0.1:4000:4000 \
  --env-file /etc/litellm/litellm.env \
  -v /etc/litellm/config.yaml:/app/config.yaml:ro \
  --restart always \
  ghcr.io/berriai/litellm:main-latest \
  --config /app/config.yaml

sudo docker run -d --name open-webui \
  --network open-webui-net \
  -p 127.0.0.1:8080:8080 \
  -e ENABLE_OLLAMA_API=false \
  -e ENABLE_PERSISTENT_CONFIG=false \
  -e OPENAI_API_BASE_URL="http://litellm:4000/v1" \
  -e OPENAI_API_KEY="$LITELLM_MASTER_KEY" \
  -v open-webui:/app/backend/data \
  --restart always \
  ghcr.io/open-webui/open-webui:main

if [ "$USE_DOMAIN" = "yes" ]; then
  printf '%s {\n    reverse_proxy localhost:8080\n}\n' "$DOMAIN" | sudo tee /etc/caddy/Caddyfile > /dev/null
  sudo systemctl restart caddy
  TARGET_URL="https://$DOMAIN"
else
  sudo mkdir -p /etc/caddy/certs
  sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/caddy/certs/selfsigned.key \
    -out /etc/caddy/certs/selfsigned.crt \
    -subj "/CN=$PUBLIC_IP" 2>/dev/null
  printf '%s {\n    reverse_proxy localhost:8080\n    tls /etc/caddy/certs/selfsigned.crt /etc/caddy/certs/selfsigned.key\n}\n' "$PUBLIC_IP" | sudo tee /etc/caddy/Caddyfile > /dev/null
  sudo systemctl restart caddy
  TARGET_URL="https://$PUBLIC_IP"
fi

echo ""
echo "Verifying connection to AWS Bedrock ($AWS_REGION)..."
MODEL_COUNT=0
for i in $(seq 1 30); do
  if curl -sf -H "Authorization: Bearer $LITELLM_MASTER_KEY" http://127.0.0.1:4000/v1/models > /tmp/bedrock_models.json 2>/dev/null; then
    MODEL_COUNT=$(grep -o '"id"' /tmp/bedrock_models.json 2>/dev/null | wc -l | tr -d ' ')
    if [ "${MODEL_COUNT:-0}" -gt 0 ]; then
      break
    fi
  fi
  sleep 2
done
rm -f /tmp/bedrock_models.json

echo ""
echo "=========================================="
if [ "${MODEL_COUNT:-0}" -gt 0 ]; then
  echo "SUCCESS: Discovered $MODEL_COUNT Bedrock models in $AWS_REGION!"
else
  echo "WARNING: 0 Bedrock models were discovered. Check your Bedrock API key and region ($AWS_REGION), then re-run this script."
fi
echo "Open WebUI is available at: $TARGET_URL"
if [ "$USE_DOMAIN" = "yes" ]; then
  echo "Wait ~30 seconds for the HTTPS certificate to be issued, then open the URL above."
else
  echo "NOTE: Your browser will show a security warning (self-signed certificate)."
  echo "Click 'Advanced' -> 'Proceed anyway' to continue."
fi
echo "=========================================="
