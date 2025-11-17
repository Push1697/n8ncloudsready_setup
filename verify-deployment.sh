#!/bin/bash

# n8n Deployment Verification Script
# This script checks if the deployment is properly configured

echo "======================================"
echo "n8n Deployment Verification"
echo "======================================"
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if .env exists
echo -n "Checking .env file... "
if [ -f ".env" ]; then
    echo -e "${GREEN}✓ Found${NC}"
else
    echo -e "${RED}✗ Missing${NC}"
    echo "Run: cp .env.example .env"
    exit 1
fi

# Check critical environment variables
echo ""
echo "Checking critical environment variables:"

check_env_var() {
    local var_name=$1
    local var_value=$(grep "^${var_name}=" .env | cut -d'=' -f2- | tr -d '"' | tr -d "'")
    
    if [ -z "$var_value" ] || [ "$var_value" = "REPLACE_WITH_YOUR_GENERATED_32_CHAR_KEY" ] || [ "$var_value" = "REPLACE_WITH_UNIQUE_JWT_SECRET_KEY" ] || [ "$var_value" = "CHANGE_THIS_STRONG_DB_PASSWORD_123!" ]; then
        echo -e "  ${YELLOW}⚠${NC} $var_name: ${RED}Not configured${NC}"
        return 1
    else
        echo -e "  ${GREEN}✓${NC} $var_name: Configured"
        return 0
    fi
}

check_env_var "N8N_ENCRYPTION_KEY"
check_env_var "N8N_USER_MANAGEMENT_JWT_SECRET"
check_env_var "POSTGRES_PASSWORD"

# Check data directory structure
echo ""
echo "Checking directory structure:"
for dir in "data" "data/postgres" "data/n8n" "data/caddy" "data/caddy/data" "data/caddy/config"; do
    echo -n "  Checking $dir... "
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓ Exists${NC}"
    else
        echo -e "${YELLOW}⚠ Missing (will be created on first run)${NC}"
    fi
done

# Check Docker and Docker Compose
echo ""
echo "Checking Docker installation:"
echo -n "  Docker... "
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version | cut -d' ' -f3 | tr -d ',')
    echo -e "${GREEN}✓ $DOCKER_VERSION${NC}"
else
    echo -e "${RED}✗ Not installed${NC}"
    exit 1
fi

echo -n "  Docker Compose... "
if docker compose version &> /dev/null; then
    COMPOSE_VERSION=$(docker compose version --short)
    echo -e "${GREEN}✓ $COMPOSE_VERSION${NC}"
else
    echo -e "${RED}✗ Not installed${NC}"
    exit 1
fi

# Check if containers are running
echo ""
echo "Checking container status:"
if docker compose ps &> /dev/null; then
    docker compose ps --format "table {{.Service}}\t{{.Status}}\t{{.Ports}}"
else
    echo -e "${YELLOW}⚠ Containers not running${NC}"
    echo "  Run: docker compose up -d"
fi

# Check ports
echo ""
echo "Checking ports:"
for port in 80 443; do
    echo -n "  Port $port... "
    if sudo ss -tlnp | grep -q ":$port "; then
        PROCESS=$(sudo ss -tlnp | grep ":$port " | awk '{print $6}' | head -1)
        echo -e "${GREEN}✓ In use${NC} ($PROCESS)"
    else
        echo -e "${YELLOW}⚠ Not in use${NC}"
    fi
done

# Summary
echo ""
echo "======================================"
echo "Verification Complete"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. If .env variables not configured, run: nano .env"
echo "2. Generate encryption key: openssl rand -base64 32"
echo "3. Generate JWT secret: openssl rand -base64 32"
echo "4. Deploy: docker compose up -d"
echo "5. Check logs: docker compose logs -f"
echo ""
