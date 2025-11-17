# n8n Deployment - Recent Updates

## Changes Summary (November 17, 2025)

### 🎯 Major Changes

#### 1. **Updated Container Images**
- **PostgreSQL**: `postgres:14` → `postgres:16-alpine`
  - Latest stable PostgreSQL version (until Nov 2028)
  - Alpine base for smaller image size (~240MB vs ~380MB)
  - Better performance and advanced features
  
- **n8n**: `n8nio/n8n` → `n8nio/n8n:stable`
  - Explicit stable tag for production reliability
  - Avoids unexpected updates from latest tag
  
- **Caddy**: `caddy:2` → `caddy:2-alpine`
  - Alpine base for lightweight deployment (~50MB)
  - Same features with reduced attack surface

#### 2. **Storage Architecture Changed**

**Before**: Docker Named Volumes
```yaml
volumes:
  postgres_data:
  n8n_data:
  caddy_data:
```

**After**: Local Directory Bind Mounts
```yaml
volumes:
  - ./data/postgres:/var/lib/postgresql/data
  - ./data/n8n:/home/node/.n8n
  - ./data/caddy/data:/data
```

**Benefits**:
- ✅ All data in `/home/user/n8n/data/` directory
- ✅ Simple backups with standard tools (cp, tar, rsync)
- ✅ Direct filesystem access without Docker commands
- ✅ Easy migration between servers
- ✅ Clear visibility of data location

#### 3. **Directory Structure**
```
/home/user/n8n/
├── docker-compose.yml
├── Caddyfile
├── .env
├── .env.example
├── README.md
├── INSTRUCTIONS.md
└── data/                    # All persistent data here
    ├── postgres/           # PostgreSQL database
    │   └── pgdata/
    ├── n8n/               # n8n workflows & config
    │   ├── credentials/
    │   └── workflows/
    └── caddy/            # SSL certificates
        ├── data/
        └── config/
```

#### 4. **Enhanced Security Configuration**

Added comprehensive security environment variables:

**Session Management**:
- `N8N_USER_MANAGEMENT_JWT_DURATION_HOURS=24`
- `N8N_USER_MANAGEMENT_JWT_REFRESH_TIMEOUT_HOURS=24`
- `N8N_USER_MANAGEMENT_JWT_SECRET=<unique-secret>`

**Login Protection**:
- `N8N_LOGIN_MAX_ATTEMPTS=5`
- `N8N_LOGIN_LOCKOUT_DURATION=30`

**Password Policy**:
- `N8N_USER_MANAGEMENT_PASSWORD_MIN_LENGTH=12`
- `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_UPPERCASE=true`
- `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_LOWERCASE=true`
- `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_NUMBER=true`
- `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_SPECIAL=true`

**Workflow Security**:
- `EXECUTIONS_TIMEOUT=600` (10 minutes)
- `EXECUTIONS_TIMEOUT_MAX=3600` (1 hour)

**Production Logging**:
- `N8N_LOG_LEVEL=warn`
- `N8N_LOG_OUTPUT=json`

#### 5. **Simplified Backup Process**

**Old Method** (Docker volumes):
```bash
docker run --rm -v n8n_postgres_data:/data ... tar czf ...
```

**New Method** (Local directories):
```bash
# Simple tar backup
tar -czf backup.tar.gz data/

# Or just copy
cp -r data/ ~/backups/
```

#### 6. **Updated Documentation**

- ✅ Complete docker-compose.yml line-by-line explanation
- ✅ Comprehensive security configuration guide
- ✅ Updated backup/restore procedures
- ✅ Image version justifications
- ✅ Local directory benefits explained

---

## Migration Guide (If Upgrading from Old Setup)

### From Docker Volumes to Local Directories

```bash
# 1. Stop services
docker compose down

# 2. Create data directories
mkdir -p data/{postgres,n8n,caddy/{data,config}}

# 3. Copy data from volumes to local directories
docker run --rm \
  -v n8n_postgres_data:/source \
  -v $(pwd)/data/postgres:/dest \
  alpine cp -a /source/. /dest/

docker run --rm \
  -v n8n_n8n_data:/source \
  -v $(pwd)/data/n8n:/dest \
  alpine cp -a /source/. /dest/

docker run --rm \
  -v n8n_caddy_data:/source \
  -v $(pwd)/data/caddy/data:/dest \
  alpine cp -a /source/. /dest/

# 4. Update docker-compose.yml (use new version)
# 5. Start services
docker compose up -d

# 6. Verify everything works
docker compose ps

# 7. Remove old volumes (after confirming)
docker volume rm n8n_postgres_data n8n_n8n_data n8n_caddy_data n8n_caddy_config
```

---

## Quick Deployment (Fresh Install)

```bash
# Navigate to directory
cd /home/user/n8n

# Copy environment template
cp .env.example .env

# Generate secrets
echo "N8N_ENCRYPTION_KEY=$(openssl rand -base64 32)" >> .env
echo "N8N_USER_MANAGEMENT_JWT_SECRET=$(openssl rand -base64 32)" >> .env

# Edit other settings
nano .env

# Deploy
docker compose up -d

# Check status
docker compose ps
```

---

## What to Update

### Required Changes in .env

1. Generate new JWT secret (separate from encryption key):
   ```bash
   openssl rand -base64 32
   ```

2. Set in `.env`:
   ```env
   N8N_USER_MANAGEMENT_JWT_SECRET=<generated-jwt-secret>
   ```

### Optional Security Hardening

Review and configure security variables in `.env` based on your security requirements. See README.md "Enhanced Security Configuration" section for detailed explanations.

---

## Rollback Plan

If issues occur, rollback steps:

```bash
# Stop new setup
docker compose down

# Restore from backup
tar -xzf ~/n8n-backups/latest/backup.tar.gz -C /home/user/n8n

# Start services
docker compose up -d
```

---

## Support

- **Documentation**: See README.md for comprehensive guide
- **Instructions**: See INSTRUCTIONS.md for deployment steps
- **Security**: See README.md "Enhanced Security Configuration" section
