# The Comprehensive Guide to Deploying n8n in Production

![n8n Logo](https://raw.githubusercontent.com/n8n-io/n8n/master/assets/n8n-logo.png)

> **Nuanced, Manageable, and Secure Deployment with Docker, PostgreSQL, and Caddy**

---

## Table of Contents

- [Introduction: n8n - The Future of Workflow Automation](#introduction-n8n---the-future-of-workflow-automation)
- [Why This Deployment Architecture?](#why-this-deployment-architecture)
- [Architecture Overview](#architecture-overview)
- [Key Features of This Deployment](#key-features-of-this-deployment)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Detailed Component Breakdown](#detailed-component-breakdown)
- [Security Considerations](#security-considerations)
- [Migration Path: IP to Domain](#migration-path-ip-to-domain)
- [Backup and Recovery](#backup-and-recovery)
- [Monitoring and Maintenance](#monitoring-and-maintenance)
- [Troubleshooting](#troubleshooting)
- [Additional Resources](#additional-resources)

---

## Introduction: n8n - The Future of Workflow Automation

The rapid pace of modern business demands efficiency and seamless data flow. For Micro, Small, and Medium Enterprises (MSMEs), where every hour and resource is critical, manual, repetitive tasks are a massive drain on productivity. This is where **n8n** (pronounced "n-eight-n") emerges as a revolutionary solution.

### What is n8n?

**n8n** is a powerful, self-hostable, and open-source workflow automation platform. It allows users to connect different apps and services to create complex, customized workflows without needing to write extensive code. Think of it as a central nervous system for your business—it makes your applications talk to each other, handling routine operations automatically.

### Why MSMEs Should Embrace n8n

n8n is an ideal tool for MSMEs due to its combination of power, flexibility, and cost-effectiveness:

- **💰 Cost Efficiency**: Being open-source and self-hostable means significantly lower operational costs compared to proprietary, subscription-based automation services. This is a crucial advantage for budget-conscious smaller businesses.

- **🔒 Data Control & Security**: Self-hosting the platform gives MSMEs complete control over their sensitive business data and credentials, ensuring higher security and compliance with internal policies.

- **📈 Scalability for Growth**: n8n's containerized, microservices architecture (as demonstrated in this deployment guide) ensures that the automation platform can scale easily from a single user to an enterprise-level operation as the business grows.

### Automate Your Way to Productivity

n8n is useful for automating nearly any business process:

- **Marketing Automation**: Automatically add new leads from a web form to your CRM, then notify the sales team in Slack and send a welcome email.

- **Data Synchronization**: Keep your inventory numbers, customer lists, or project statuses consistent across different tools like Sheets, databases, and accounting software.

- **Internal Operations**: Automate internal notifications, report generation, and data cleanup tasks, freeing your team to focus on strategic work.

---

## Why This Deployment Architecture?

### The Power of Docker Compose

Docker Compose allows us to define and run multi-container Docker applications. For n8n, this means we can manage the n8n application container, the PostgreSQL database container, and the Caddy reverse proxy as a single, cohesive service.

**Benefits:**

- **Manageability**: Simplifies setup, configuration, and upgrades. The entire configuration is version-controlled in a single `docker-compose.yml` file.
- **Isolation**: Each service runs in its own container with defined resource boundaries.
- **Portability**: The same configuration works on any system with Docker installed.
- **Scalability**: While we start with a single instance, the containerized architecture makes future scaling or migration to orchestration platforms like Kubernetes much simpler.

### Choosing PostgreSQL for Production

While n8n defaults to SQLite for simple setups, a production environment demands a robust database system.

**PostgreSQL (Postgres) is the preferred choice over SQLite because:**

- **🔄 Concurrency**: SQLite locks the entire database file for writes, severely limiting performance under concurrent use. Postgres handles multiple connections and concurrent read/writes efficiently.

- **✅ Reliability & ACID Compliance**: Postgres offers superior transaction management, ensuring data integrity, which is crucial for workflow execution history and sensitive credentials.

- **📦 Data Encapsulation**: Postgres is a separate, dedicated service, providing better separation of concerns and simpler backup/restore processes compared to a file-based SQLite database.

- **🚀 Performance**: Better query optimization, indexing capabilities, and resource management for production workloads.

### Caddy for Automated Security

**Caddy** is an excellent reverse proxy and web server known for its simplicity and automatic HTTPS management using Let's Encrypt.

**Benefits:**

- **🔐 Automatic HTTPS**: When you add a domain, Caddy automatically obtains, installs, and renews SSL certificates from Let's Encrypt.
- **⚡ Zero Configuration SSL**: No manual certificate management required.
- **🛡️ Security Headers**: Caddy includes modern security defaults out of the box.
- **🔄 Graceful Reloads**: Configuration changes can be applied without downtime.
- **📊 HTTP/2 & HTTP/3**: Modern protocol support for better performance.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                         Internet                             │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ HTTP/HTTPS (80/443)
                           │
                  ┌────────▼─────────┐
                  │                  │
                  │  Caddy Proxy     │  (Automatic HTTPS, Reverse Proxy)
                  │  Container       │
                  │                  │
                  └────────┬─────────┘
                           │
                           │ Internal Network
                           │ Port 5678
                  ┌────────▼─────────┐
                  │                  │
                  │  n8n Application │  (Workflow Engine)
                  │  Container       │
                  │                  │
                  └────────┬─────────┘
                           │
                           │ Internal Network
                           │ Port 5432
                  ┌────────▼─────────┐
                  │                  │
                  │  PostgreSQL      │  (Database)
                  │  Container       │
                  │                  │
                  └──────────────────┘
```

### Network Architecture

- **Default Network**: Exposes Caddy to the internet (ports 80 and 443) and connects to n8n.
- **Internal Network**: Isolated network for communication between n8n and PostgreSQL. Not exposed to the internet.

### Data Persistence

All critical data is stored in the local `./data` directory structure:

- `./data/postgres`: PostgreSQL database files
- `./data/n8n`: n8n workflows, credentials, and settings
- `./data/caddy/data`: SSL certificates and Caddy persistent data
- `./data/caddy/config`: Caddy runtime configuration

**Benefits of Local Directory Storage:**
- **Easy Backups**: Simple filesystem operations (`cp`, `rsync`, `tar`)
- **Direct Access**: View and manage data without Docker commands
- **Portability**: Easy migration between servers
- **Transparency**: Clear visibility of data location
- **Version Control**: Can selectively track configuration (excluding sensitive data)

---

## Key Features of This Deployment

✅ **Production-Ready**: Robust PostgreSQL database for reliability and performance  
✅ **Flexible Access**: Supports both IP-based (HTTP) and domain-based (HTTPS) deployment  
✅ **Automated Security**: Caddy handles SSL certificates automatically when domain is added  
✅ **Data Encryption**: All credentials encrypted with `N8N_ENCRYPTION_KEY`  
✅ **Easy Migration**: Simple transition from IP to domain without redeployment  
✅ **Health Checks**: Database health monitoring with automatic dependency management  
✅ **Auto-Recovery**: All containers configured with restart policies  
✅ **Data Retention**: Automatic cleanup of old execution data (configurable)  
✅ **Version Controlled**: Complete infrastructure defined as code  
✅ **Backup Friendly**: All data in named volumes for easy backup/restore

---

## Prerequisites

Before you begin, ensure you have the following components installed on your production server:

### Required Software

- **Docker**: Version 20.10 or higher
  ```bash
  docker --version
  ```

- **Docker Compose**: Version 2.0 or higher
  ```bash
  docker compose version
  ```

### System Requirements

- **OS**: Linux (Ubuntu 20.04+, Debian 11+, CentOS 8+, or similar)
- **RAM**: Minimum 2GB, Recommended 4GB+
- **Storage**: Minimum 10GB free space for containers and data
- **Network**: Public IP address for external access

### Optional (for Domain Deployment)

- **Domain Name**: Pointing to your server's IP address (A record)
- **Firewall**: Ports 80 and 443 open for incoming connections

---

## Quick Start

For step-by-step deployment instructions, see **[INSTRUCTIONS.md](./INSTRUCTIONS.md)**.

**TL;DR:**

```bash
# 1. Clone or navigate to the deployment directory
cd /path/to/n8n

# 2. Create environment file
cp .env.example .env

# 3. Edit .env and set your values (especially encryption key and passwords)
nano .env

# 4. Start the deployment
docker compose up -d

# 5. Access n8n at http://YOUR_SERVER_IP
```

---

## Detailed Component Breakdown

### 1. PostgreSQL Database Service

**Configuration Highlights:**

- **Image**: `postgres:16-alpine` - Latest stable PostgreSQL with minimal Alpine Linux base
- **Health Checks**: Ensures database is ready before n8n starts
- **Persistent Storage**: Data stored in `./data/postgres` directory (local filesystem)
- **Environment Variables**: User, password, and database name from `.env`
- **Network**: Connected only to internal network (not exposed to internet)

**Why PostgreSQL 16 Alpine?**

PostgreSQL 16 is the latest stable major release offering:
- **Performance**: Significant query performance improvements and optimizations
- **Long-term Support**: Will receive support until November 2028
- **Alpine Base**: Smaller image size (~240MB vs ~380MB) with reduced attack surface
- **Production Ready**: Battle-tested, mature release ideal for production deployments
- **Advanced Features**: Enhanced query parallelism, logical replication improvements, and monitoring capabilities

### 2. n8n Application Service

**Configuration Highlights:**

- **Image**: `n8nio/n8n:stable` - Official n8n Docker image (stable release channel)
- **Database Integration**: Configured to use PostgreSQL instead of SQLite
- **Encryption**: Uses `N8N_ENCRYPTION_KEY` for credential encryption
- **Webhook Support**: Properly configured webhook URL for external integrations
- **Data Pruning**: Automatically removes execution data older than 7 days (168 hours)
- **Persistent Storage**: Data stored in `./data/n8n` directory (local filesystem)
- **Networks**: Connected to both internal (database) and default (Caddy) networks

**Why n8n:stable Tag?**

- **Stability**: Only receives thoroughly tested releases
- **Predictability**: Avoids unexpected changes from latest/edge builds
- **Production Safe**: Recommended tag for production deployments
- **Version Control**: Explicit versioning for better deployment tracking

**Important Environment Variables:**

| Variable | Purpose |
|----------|---------|
| `DB_TYPE` | Set to `postgresdb` for PostgreSQL |
| `N8N_ENCRYPTION_KEY` | Encrypts sensitive credentials |
| `N8N_HOST` | Public-facing URL or `:80` for IP access |
| `N8N_PROTOCOL` | `http` or `https` |
| `EXECUTIONS_DATA_PRUNE` | Enables automatic cleanup |
| `EXECUTIONS_DATA_MAX_AGE` | Retention period in hours |

### 3. Caddy Reverse Proxy Service

**Configuration Highlights:**

- **Image**: `caddy:2-alpine` - Modern web server with automatic HTTPS (Alpine Linux base)
- **Port Exposure**: 80 (HTTP) and 443 (HTTPS)
- **Configuration**: Loaded from `Caddyfile`
- **SSL Storage**: Certificates stored in `./data/caddy/data` directory
- **Runtime Config**: Stored in `./data/caddy/config` directory
- **Dependency**: Waits for n8n to be available before starting

**Why Caddy Alpine?**

- **Lightweight**: Smaller image size (~50MB) for faster deployments
- **Security**: Minimal attack surface with Alpine Linux
- **Performance**: Same Caddy features with reduced overhead

**How It Works:**

1. Receives all incoming HTTP/HTTPS requests
2. Terminates SSL (when domain is configured)
3. Forwards requests to n8n container on port 5678
4. Adds proper headers for SSL termination and real IP forwarding

---

## Security Considerations

### 🔐 Encryption Key Management

The `N8N_ENCRYPTION_KEY` is the most critical security parameter:

- **DO NOT LOSE THIS KEY**: All encrypted credentials become unrecoverable
- **Generate Strong Keys**: Use at least 32 characters, random alphanumeric
- **Secure Storage**: Store in a password manager or secrets vault
- **Never Commit**: The `.env` file should never be in version control

**Generate a secure key:**

```bash
# Option 1: Base64 encoded (32 bytes)
openssl rand -base64 32

# Option 2: Hexadecimal (32 bytes)
openssl rand -hex 32

# Option 3: Alphanumeric only
cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 32 | head -n 1
```

### 🔒 Database Security

- **Strong Passwords**: Use complex, unique passwords for `POSTGRES_PASSWORD`
- **Network Isolation**: Database is on internal network only
- **No External Access**: PostgreSQL port (5432) not exposed to internet
- **Regular Backups**: Implement automated backup strategy

### 🛡️ Additional Security Measures

1. **Firewall Configuration**: Only allow ports 80 and 443
2. **SSH Hardening**: Use SSH keys, disable password authentication
3. **Regular Updates**: Keep Docker, OS, and containers updated
4. **Access Control**: Configure n8n user authentication properly
5. **HTTPS Only**: Migrate to domain-based deployment for production use

### 🔐 Enhanced Security Configuration

n8n provides extensive security settings that should be configured in your `.env` file for production deployments:

#### Session Management

**JWT Token Duration** (`N8N_USER_MANAGEMENT_JWT_DURATION_HOURS`):
- **Purpose**: Controls how long users remain logged in without activity
- **Default**: 168 hours (7 days)
- **Production Recommendation**: 
  - Low-security environments: 168 hours (1 week)
  - Standard environments: 24-72 hours (1-3 days)
  - High-security environments: 1-8 hours
- **Impact**: Shorter durations require more frequent logins but improve security
- **Example**: `N8N_USER_MANAGEMENT_JWT_DURATION_HOURS=24`

**JWT Refresh Timeout** (`N8N_USER_MANAGEMENT_JWT_REFRESH_TIMEOUT_HOURS`):
- **Purpose**: How often JWT tokens are automatically refreshed during active sessions
- **Default**: 168 hours
- **Best Practice**: Match or slightly exceed the JWT duration
- **Example**: `N8N_USER_MANAGEMENT_JWT_REFRESH_TIMEOUT_HOURS=24`

**JWT Secret** (`N8N_USER_MANAGEMENT_JWT_SECRET`):
- **Purpose**: Secret key used to sign authentication tokens
- **Critical**: Must be different from `N8N_ENCRYPTION_KEY`
- **Generation**: `openssl rand -base64 32`
- **Warning**: Changing this invalidates all active sessions
- **Example**: `N8N_USER_MANAGEMENT_JWT_SECRET=Xk9pL2mN3qR5sT7vW9yZ1bC4dF6gH8jK`

#### Login Security & Brute Force Protection

**Maximum Login Attempts** (`N8N_LOGIN_MAX_ATTEMPTS`):
- **Purpose**: Limits failed login attempts before account lockout
- **Default**: 5 attempts
- **Options**:
  - `5`: Standard security (recommended)
  - `3`: High security (stricter)
  - `10`: Lower security (more user-friendly)
  - `0`: Disabled (NOT recommended for production)
- **Protection**: Prevents brute-force password attacks
- **Example**: `N8N_LOGIN_MAX_ATTEMPTS=5`

**Lockout Duration** (`N8N_LOGIN_LOCKOUT_DURATION`):
- **Purpose**: How long users are locked out after exceeding max attempts
- **Default**: 30 minutes
- **Considerations**:
  - Shorter (10-15 min): More user-friendly, less protection
  - Standard (30-60 min): Balanced approach
  - Longer (120+ min): Maximum security, potential user frustration
- **Example**: `N8N_LOGIN_LOCKOUT_DURATION=30`

#### Password Policy Enforcement

**Minimum Password Length** (`N8N_USER_MANAGEMENT_PASSWORD_MIN_LENGTH`):
- **Purpose**: Enforces minimum character count for passwords
- **Default**: 8 characters
- **Recommendations**:
  - Minimum acceptable: 8 characters
  - Standard security: 12 characters
  - High security: 16+ characters
- **Example**: `N8N_USER_MANAGEMENT_PASSWORD_MIN_LENGTH=12`

**Password Complexity Requirements**:

These settings enforce password composition rules:

| Variable | Purpose | Default | Recommended |
|----------|---------|---------|-------------|
| `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_UPPERCASE` | Require uppercase letters (A-Z) | `false` | `true` |
| `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_LOWERCASE` | Require lowercase letters (a-z) | `false` | `true` |
| `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_NUMBER` | Require digits (0-9) | `false` | `true` |
| `N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_SPECIAL` | Require special chars (!@#$%^&*) | `false` | `true` |

**Example strong password policy**:
```env
N8N_USER_MANAGEMENT_PASSWORD_MIN_LENGTH=12
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_UPPERCASE=true
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_LOWERCASE=true
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_NUMBER=true
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_SPECIAL=true
```

This enforces passwords like: `MyP@ssw0rd123!` (12+ chars with all character types)

#### Security Headers & CORS

**Security Headers** (`N8N_SECURITY_HEADERS_ENABLED`):
- **Purpose**: Enables HTTP security headers (X-Frame-Options, CSP, etc.)
- **Default**: `true`
- **Headers Included**:
  - `X-Frame-Options: SAMEORIGIN` - Prevents clickjacking
  - `X-Content-Type-Options: nosniff` - Prevents MIME sniffing
  - `Strict-Transport-Security` - Enforces HTTPS
  - `Content-Security-Policy` - Restricts resource loading
- **Recommendation**: Always keep enabled
- **Example**: `N8N_SECURITY_HEADERS_ENABLED=true`

**CORS Configuration** (`N8N_ALLOWED_ORIGINS`):
- **Purpose**: Controls which domains can make cross-origin requests
- **Default**: `*` (all origins - NOT recommended for production)
- **Production Setup**: Specify exact allowed domains
- **Format**: Comma-separated list of full URLs
- **Example**: 
  ```env
  N8N_ALLOWED_ORIGINS=https://n8n.yourdomain.com,https://app.yourdomain.com
  ```

#### Workflow Execution Security

**Execution Timeout** (`EXECUTIONS_TIMEOUT`):
- **Purpose**: Maximum time (seconds) a workflow can run
- **Default**: `-1` (no timeout)
- **Recommendations**:
  - Short workflows: 60-300 seconds
  - Standard workflows: 300-900 seconds (5-15 min)
  - Long-running workflows: 1800-3600 seconds (30-60 min)
- **Protection**: Prevents runaway workflows from consuming resources
- **Example**: `EXECUTIONS_TIMEOUT=600`

**Maximum Execution Timeout** (`EXECUTIONS_TIMEOUT_MAX`):
- **Purpose**: Absolute maximum timeout limit
- **Default**: 3600 seconds (1 hour)
- **Use Case**: Safety net for timeout overrides
- **Example**: `EXECUTIONS_TIMEOUT_MAX=3600`

#### Instance Access Control

**User Management Mode** (`N8N_USER_MANAGEMENT_DISABLED`):
- **Purpose**: Disables multi-user features (single-user mode)
- **Default**: `false` (multi-user enabled)
- **Use Cases**:
  - `false`: Team/organization deployment (recommended)
  - `true`: Personal/single-user deployment
- **Impact**: When `true`, only instance owner can access
- **Example**: `N8N_USER_MANAGEMENT_DISABLED=false`

**Instance Owner Email** (`N8N_OWNER_EMAIL`):
- **Purpose**: Pre-configures the owner account email
- **Optional**: Can be set during first-time web setup
- **Use Case**: Automated deployments
- **Example**: `N8N_OWNER_EMAIL=admin@yourdomain.com`

#### API Security

**Public API Access** (`N8N_PUBLIC_API_DISABLED`):
- **Purpose**: Controls access to n8n's REST API
- **Default**: `false` (API enabled with authentication)
- **Options**:
  - `false`: API available with proper authentication
  - `true`: API completely disabled
- **Recommendation**: Keep enabled with strong authentication
- **Example**: `N8N_PUBLIC_API_DISABLED=false`

#### Privacy & Telemetry

**Diagnostics/Telemetry** (`N8N_DIAGNOSTICS_ENABLED`):
- **Purpose**: Sends anonymous usage statistics to n8n
- **Default**: `false` (disabled)
- **Data Collected**: Non-sensitive usage patterns, node usage, errors
- **Privacy**: Enable if you want to support n8n development
- **Example**: `N8N_DIAGNOSTICS_ENABLED=false`

**Version Notifications** (`N8N_VERSION_NOTIFICATIONS_ENABLED`):
- **Purpose**: Shows update notifications in UI
- **Default**: `false`
- **Recommendation**: Enable for staying informed about updates
- **Example**: `N8N_VERSION_NOTIFICATIONS_ENABLED=true`

#### Logging & Monitoring

**Log Level** (`N8N_LOG_LEVEL`):
- **Purpose**: Controls logging verbosity
- **Options**: `error`, `warn`, `info`, `verbose`, `debug`
- **Default**: `info`
- **Recommendations**:
  - Production: `warn` or `error` (less noise, critical issues only)
  - Development: `info` or `verbose` (more detail)
  - Troubleshooting: `debug` (maximum detail)
- **Example**: `N8N_LOG_LEVEL=warn`

**Log Format** (`N8N_LOG_OUTPUT`):
- **Purpose**: Format of log output
- **Options**:
  - `pretty`: Human-readable, colored (good for development)
  - `json`: Structured JSON (ideal for log aggregation tools)
- **Production Recommendation**: Use `json` with log management systems
- **Example**: `N8N_LOG_OUTPUT=json`

### 🎯 Recommended Production Security Configuration

Here's a comprehensive security configuration for production environments:

```env
# Session Management (24-hour sessions)
N8N_USER_MANAGEMENT_JWT_DURATION_HOURS=24
N8N_USER_MANAGEMENT_JWT_REFRESH_TIMEOUT_HOURS=24
N8N_USER_MANAGEMENT_JWT_SECRET=<generated-unique-secret>

# Brute Force Protection
N8N_LOGIN_MAX_ATTEMPTS=5
N8N_LOGIN_LOCKOUT_DURATION=30

# Strong Password Policy
N8N_USER_MANAGEMENT_PASSWORD_MIN_LENGTH=12
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_UPPERCASE=true
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_LOWERCASE=true
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_NUMBER=true
N8N_USER_MANAGEMENT_PASSWORD_REQUIRE_SPECIAL=true

# Security Headers & CORS
N8N_SECURITY_HEADERS_ENABLED=true
N8N_ALLOWED_ORIGINS=https://n8n.yourdomain.com

# Workflow Safety
EXECUTIONS_TIMEOUT=600
EXECUTIONS_TIMEOUT_MAX=3600

# Access Control
N8N_USER_MANAGEMENT_DISABLED=false
N8N_PUBLIC_API_DISABLED=false

# Privacy
N8N_DIAGNOSTICS_ENABLED=false

# Production Logging
N8N_LOG_LEVEL=warn
N8N_LOG_OUTPUT=json
```

### 🔒 Security Best Practices Summary

| Security Layer | Configuration | Impact |
|----------------|---------------|--------|
| **Session Security** | Short JWT duration (1-24 hours) | Forces periodic re-authentication |
| **Login Protection** | 5 max attempts + 30 min lockout | Prevents brute-force attacks |
| **Password Strength** | 12+ chars + complexity rules | Reduces credential compromise risk |
| **Transport Security** | HTTPS only (via Caddy) | Encrypts all data in transit |
| **Data Security** | Strong encryption key | Protects stored credentials |
| **Network Security** | Internal database network | Isolates database from internet |
| **Workflow Safety** | Execution timeouts | Prevents resource exhaustion |
| **API Security** | Authentication required | Controls programmatic access |
| **Headers** | Security headers enabled | Protects against common web attacks |
| **Logging** | Warn/error level + JSON format | Monitors issues without noise |

---

## Migration Path: IP to Domain

This deployment is designed for easy migration from IP-based to domain-based access.

### Current State (IP-Based)

```env
N8N_HOST=:80
N8N_PROTOCOL=http
```

### Migration Steps

1. **Configure DNS**: Point your domain's A record to your server IP
   ```
   n8n.yourdomain.com  →  123.456.789.012
   ```

2. **Update `.env` file**:
   ```env
   N8N_HOST=n8n.yourdomain.com
   N8N_PROTOCOL=https
   ```

3. **Restart services**:
   ```bash
   docker compose down
   docker compose up -d
   ```

4. **Caddy auto-magic**: Caddy automatically:
   - Requests SSL certificate from Let's Encrypt
   - Configures HTTPS
   - Redirects HTTP to HTTPS
   - Renews certificates before expiration

5. **Verify**: Access `https://n8n.yourdomain.com`

**No data loss, no complicated reconfiguration required!**

---

## Backup and Recovery

### Backup Strategy

**What to Backup:**

1. **Environment Configuration**: `.env` file (store securely!)
2. **Docker Volumes**: `postgres_data`, `n8n_data`, `caddy_data`
3. **Configuration Files**: `docker-compose.yml`, `Caddyfile`

**Backup Commands:**

```bash
# Create backup directory with timestamp
BACKUP_DIR=~/n8n-backups/$(date +%Y%m%d_%H%M%S)
mkdir -p "$BACKUP_DIR"

# Backup PostgreSQL database (SQL dump)
docker compose exec -T postgres pg_dump -U ${POSTGRES_USER} ${POSTGRES_DB} > "$BACKUP_DIR/database.sql"

# Backup all data directories (simple copy)
cp -r ./data "$BACKUP_DIR/data"

# Backup configuration files
cp .env "$BACKUP_DIR/.env"
cp docker-compose.yml "$BACKUP_DIR/docker-compose.yml"
cp Caddyfile "$BACKUP_DIR/Caddyfile"

# Alternative: Create compressed archive of entire deployment
tar -czf "$BACKUP_DIR/n8n-complete-backup.tar.gz" \
  --exclude='./data/postgres/pgdata/postmaster.pid' \
  .env docker-compose.yml Caddyfile data/

echo "Backup completed: $BACKUP_DIR"
```

**Quick Backup (One-liner)**:

```bash
# Backup everything to timestamped archive
tar -czf ~/n8n-backup-$(date +%Y%m%d_%H%M%S).tar.gz \
  --exclude='./data/postgres/pgdata/postmaster.pid' \
  -C /home/user/n8n .env docker-compose.yml Caddyfile data/
```

### Recovery Process

```bash
# Stop all services
cd /home/user/n8n
docker compose down

# Restore from backup directory
BACKUP_DATE="20240101_120000"  # Change to your backup timestamp

# Option 1: Restore from archive
tar -xzf ~/n8n-backups/$BACKUP_DATE/n8n-complete-backup.tar.gz -C /home/user/n8n

# Option 2: Restore individual components
cp ~/n8n-backups/$BACKUP_DATE/.env ./
cp ~/n8n-backups/$BACKUP_DATE/docker-compose.yml ./
cp ~/n8n-backups/$BACKUP_DATE/Caddyfile ./
rm -rf ./data
cp -r ~/n8n-backups/$BACKUP_DATE/data ./

# Fix permissions if needed
sudo chown -R $USER:$USER ./data

# Start services
docker compose up -d

echo "Recovery completed from backup: $BACKUP_DATE"
```

**Database-Only Recovery**:

```bash
# Stop services
docker compose down

# Restore just the database
docker compose up -d postgres
sleep 10
docker compose exec -T postgres psql -U ${POSTGRES_USER} -d ${POSTGRES_DB} < ~/n8n-backups/20240101_120000/database.sql

# Start all services
docker compose up -d
```

---

## Monitoring and Maintenance

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f n8n
docker compose logs -f postgres
docker compose logs -f caddy

# Last 100 lines
docker compose logs --tail=100 n8n
```

### Check Service Status

```bash
# Container status
docker compose ps

# Detailed container info
docker compose ps -a

# Resource usage
docker stats
```

### Updates

```bash
# Pull latest images
docker compose pull

# Recreate containers with new images
docker compose up -d

# Remove old images
docker image prune -a
```

### Database Maintenance

```bash
# Access PostgreSQL CLI
docker compose exec postgres psql -U n8n_user -d n8n_db

# Check database size
docker compose exec postgres psql -U n8n_user -d n8n_db -c "SELECT pg_size_pretty(pg_database_size('n8n_db'));"

# Vacuum database (optimize)
docker compose exec postgres psql -U n8n_user -d n8n_db -c "VACUUM ANALYZE;"
```

---

## Troubleshooting

### Common Issues and Solutions

#### 1. Cannot Access n8n Web Interface

**Symptoms**: Browser shows "Connection refused" or timeout

**Solutions**:
- Check if containers are running: `docker compose ps`
- Check Caddy logs: `docker compose logs caddy`
- Verify firewall allows ports 80/443
- Confirm server IP is correct

#### 2. Database Connection Errors

**Symptoms**: n8n logs show PostgreSQL connection errors

**Solutions**:
- Check database container health: `docker compose ps postgres`
- View database logs: `docker compose logs postgres`
- Verify `.env` credentials match
- Ensure internal network is functioning

#### 3. SSL Certificate Issues

**Symptoms**: Certificate errors when accessing via domain

**Solutions**:
- Verify DNS is properly configured: `nslookup n8n.yourdomain.com`
- Check Caddy logs: `docker compose logs caddy`
- Ensure ports 80 and 443 are accessible from internet
- Wait a few minutes for Let's Encrypt validation

#### 4. Lost Encryption Key

**Symptoms**: Cannot decrypt saved credentials

**Solutions**:
- If you have backups, restore the `.env` file
- If lost permanently, you must:
  1. Reset all workflow credentials
  2. Generate new encryption key
  3. Re-enter all API keys and passwords

#### 5. Disk Space Issues

**Symptoms**: Containers failing, database errors

**Solutions**:
```bash
# Check disk usage
df -h

# Clean up Docker resources
docker system prune -a

# Adjust execution data retention in .env
# Lower EXECUTIONS_DATA_MAX_AGE value
```

---

## Complete docker-compose.yml Explanation

This section provides a detailed, line-by-line explanation of the `docker-compose.yml` file that orchestrates the entire n8n deployment.

### File Header

```yaml
version: '3.8'
```

**Explanation**: Specifies the Docker Compose file format version. Version 3.8 provides the features we need while maintaining broad compatibility.

---

### Services Section

The `services` section defines the three containers that make up our stack:

#### 1. PostgreSQL Database Service

```yaml
services:
  postgres:
    image: postgres:14
    container_name: n8n_postgres
    restart: always
```

**Breakdown**:
- `postgres`: Service name used for internal DNS resolution
- `image: postgres:14`: Uses official PostgreSQL version 14 image from Docker Hub
- `container_name: n8n_postgres`: Friendly name for the container (makes logs and management easier)
- `restart: always`: Container automatically restarts if it crashes or after system reboots

```yaml
    environment:
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
      PGDATA: /var/lib/postgresql/data/pgdata
```

**Breakdown**:
- `environment`: Sets environment variables inside the container
- `${POSTGRES_USER}`: References variable from `.env` file - creates the database superuser
- `${POSTGRES_PASSWORD}`: Database password loaded from `.env` - **must be strong!**
- `${POSTGRES_DB}`: Name of the database to create on first startup
- `PGDATA`: Specifies exact data directory path (required for bind mounts to avoid permission issues)

```yaml
    volumes:
      - ./data/postgres:/var/lib/postgresql/data
```

**Breakdown**:
- `volumes`: Mounts local directory into container
- `./data/postgres`: Local directory on host machine (relative to docker-compose.yml)
- `/var/lib/postgresql/data`: PostgreSQL's internal data directory inside container
- **Bind Mount**: Direct mapping of host directory to container (not a Docker volume)
- **Critical**: Without this, all data would be lost when container restarts!

```yaml
    networks:
      - internal
```

**Breakdown**:
- `networks`: Controls which networks this container connects to
- `internal`: Only connected to internal network (not accessible from internet)
- **Security**: Database is completely isolated from external access

```yaml
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER}"]
      interval: 10s
      timeout: 5s
      retries: 5
```

**Breakdown**:
- `healthcheck`: Monitors if the database is actually ready to accept connections
- `test`: Command to run - `pg_isready` checks if PostgreSQL is accepting connections
- `interval: 10s`: Check every 10 seconds
- `timeout: 5s`: Wait max 5 seconds for response
- `retries: 5`: Try 5 times before marking as unhealthy
- **Purpose**: Prevents n8n from starting before database is ready

---

#### 2. n8n Application Service

```yaml
  n8n:
    image: n8nio/n8n:stable
    container_name: n8n_app
    restart: always
```

**Breakdown**:
- `n8n`: Service name
- `image: n8nio/n8n:stable`: Official n8n Docker image, stable release channel
- `container_name: n8n_app`: Friendly container name
- `restart: always`: Auto-restart on failure or system reboot

```yaml
    environment:
      N8N_HOST: ${N8N_HOST}
      N8N_PROTOCOL: ${N8N_PROTOCOL}
      WEBHOOK_URL: ${N8N_PROTOCOL}://${N8N_HOST}/
```

**Breakdown**:
- `N8N_HOST`: Public URL or `:80` for IP access - tells n8n how it's being accessed
- `N8N_PROTOCOL`: `http` or `https` - determines URL scheme
- `WEBHOOK_URL`: Full URL for webhooks - critical for external services to call back to n8n
- **Example**: For IP access: `http://:80/`, For domain: `https://n8n.yourdomain.com/`

```yaml
      DB_TYPE: postgresdb
      DB_POSTGRESDB_HOST: postgres
      DB_POSTGRESDB_PORT: 5432
      DB_POSTGRESDB_DATABASE: ${POSTGRES_DB}
      DB_POSTGRESDB_USER: ${POSTGRES_USER}
      DB_POSTGRESDB_PASSWORD: ${POSTGRES_PASSWORD}
```

**Breakdown**:
- `DB_TYPE: postgresdb`: Tells n8n to use PostgreSQL instead of default SQLite
- `DB_POSTGRESDB_HOST: postgres`: Uses service name as hostname (Docker DNS resolves this)
- `DB_POSTGRESDB_PORT: 5432`: Default PostgreSQL port (internal network)
- `DB_POSTGRESDB_DATABASE`, `DB_POSTGRESDB_USER`, `DB_POSTGRESDB_PASSWORD`: Database credentials from `.env`
- **Note**: These must match the PostgreSQL service configuration exactly

```yaml
      N8N_ENCRYPTION_KEY: ${N8N_ENCRYPTION_KEY}
```

**Breakdown**:
- **Most Critical Security Setting**: Encrypts all credentials (API keys, passwords) stored in n8n
- Must be set before first run
- **WARNING**: Changing or losing this key makes all encrypted data unrecoverable!

```yaml
      EXECUTIONS_DATA_PRUNE: "true"
      EXECUTIONS_DATA_MAX_AGE: 168
```

**Breakdown**:
- `EXECUTIONS_DATA_PRUNE: "true"`: Enables automatic cleanup of old workflow execution logs
- `EXECUTIONS_DATA_MAX_AGE: 168`: Keep execution data for 168 hours (7 days)
- **Purpose**: Prevents database from growing infinitely - adjust based on your needs

```yaml
    volumes:
      - ./data/n8n:/home/node/.n8n
```

**Breakdown**:
- `./data/n8n`: Local directory on host machine for n8n data
- `/home/node/.n8n`: n8n's data directory inside container
- **Bind Mount**: Direct mapping to local filesystem
- **Stores**: Custom nodes, local files, configuration cache, workflow backups

```yaml
    networks:
      - internal
      - default
```

**Breakdown**:
- `internal`: Connects to PostgreSQL
- `default`: Connects to Caddy proxy
- **Dual network**: n8n can talk to both database and receive requests from proxy

```yaml
    depends_on:
      postgres:
        condition: service_healthy
```

**Breakdown**:
- `depends_on`: Controls startup order
- `postgres`: Wait for postgres service
- `condition: service_healthy`: Don't start until healthcheck passes
- **Purpose**: Ensures database is fully ready before n8n attempts connection

---

#### 3. Caddy Reverse Proxy Service

```yaml
  caddy:
    image: caddy:2-alpine
    container_name: n8n_caddy
    restart: always
```

**Breakdown**:
- `caddy`: Service name
- `image: caddy:2-alpine`: Official Caddy 2.x image with Alpine Linux base (lightweight)
- `container_name: n8n_caddy`: Friendly name
- `restart: always`: Auto-restart policy

```yaml
    ports:
      - "80:80"
      - "443:443"
```

**Breakdown**:
- `ports`: Maps host ports to container ports (format: `host:container`)
- `"80:80"`: HTTP traffic - required for Let's Encrypt validation
- `"443:443"`: HTTPS traffic - serves encrypted connections
- **Critical**: These are the only ports exposed to the internet

```yaml
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - ./data/caddy/data:/data
      - ./data/caddy/config:/config
```

**Breakdown**:
- `./Caddyfile:/etc/caddy/Caddyfile:ro`: Mounts local Caddyfile into container (`:ro` = read-only)
- `./data/caddy/data:/data`: Local directory for SSL certificates and persistent data
- `./data/caddy/config:/config`: Local directory for Caddy's runtime configuration
- **Bind Mounts**: Direct mapping to local filesystem for easy access and backup
- **Security**: SSL certificates are safely stored in local directory with proper permissions

```yaml
    networks:
      - default
```

**Breakdown**:
- `default`: Connected to default network (shared with n8n)
- **Not** on internal network - Caddy doesn't need direct database access

```yaml
    depends_on:
      - n8n
```

**Breakdown**:
- `depends_on`: Ensures n8n starts before Caddy
- **Reason**: Caddy needs n8n to be available to proxy requests to

---

### Data Directory Structure

**All data is stored in local directories** (no Docker named volumes):

```bash
/home/user/n8n/
├── docker-compose.yml
├── Caddyfile
├── .env
├── .env.example
├── README.md
├── INSTRUCTIONS.md
└── data/                      # All persistent data
    ├── postgres/              # PostgreSQL database files
    │   └── pgdata/           # Actual database data
    ├── n8n/                  # n8n application data
    │   ├── .n8n.json        # n8n configuration
    │   ├── credentials/      # Encrypted credentials
    │   ├── workflows/        # Custom workflow backups
    │   └── nodes/           # Custom node installations
    └── caddy/               # Caddy web server data
        ├── data/            # SSL certificates
        └── config/          # Runtime configuration
```

**Benefits of Local Directory Storage**:
- **Simple Backups**: Just copy the `data/` directory
- **Direct Access**: No need for `docker volume` commands
- **Portability**: Easy to move between servers (tar/rsync)
- **Transparency**: Clear understanding of data location
- **Permissions**: Standard filesystem permissions apply

**Storage Requirements**:
- **postgres/**: Grows with workflow executions (plan for 1-10GB+)
- **n8n/**: Relatively small (100MB-1GB typically)
- **caddy/**: Minimal (a few MB for certificates)

---

### Networks Section

```yaml
networks:
  internal:
    driver: bridge
  default:
    driver: bridge
```

**Breakdown**:
- `networks`: Defines virtual networks for container communication
- `driver: bridge`: Standard Docker network type for container-to-container communication

**Network Architecture**:

1. **`internal` network** (isolated):
   - PostgreSQL ↔ n8n
   - Not accessible from outside
   - Provides security isolation for database

2. **`default` network** (exposed):
   - Caddy ↔ n8n
   - Caddy exposes ports 80/443 to internet
   - n8n receives proxied requests from Caddy

**Security Model**:
```
Internet → Caddy (default network) → n8n (both networks) → PostgreSQL (internal network)
```

PostgreSQL is completely isolated from internet access!

---

### How It All Works Together

**Startup Sequence**:

1. **PostgreSQL starts first**
   - Creates database if not exists
   - Healthcheck begins monitoring
   - Waits until `pg_isready` succeeds

2. **n8n waits for PostgreSQL health**
   - Once PostgreSQL is healthy, n8n starts
   - Connects to database on internal network
   - Initializes tables and schema
   - Loads encrypted credentials using `N8N_ENCRYPTION_KEY`

3. **Caddy starts after n8n**
   - Loads Caddyfile configuration
   - If domain configured, requests SSL certificate
   - Begins accepting traffic on ports 80/443
   - Forwards all requests to `n8n:5678`

**Request Flow**:
```
User Browser
    ↓ (HTTPS/HTTP)
Caddy Proxy (ports 80/443)
    ↓ (HTTP, internal)
n8n Application (port 5678)
    ↓ (PostgreSQL protocol)
PostgreSQL Database (port 5432)
```

**Data Persistence**:
- All containers can be deleted and recreated
- Data in volumes survives container removal
- Same volumes reattach on restart
- Zero data loss on updates or restarts

---

## Manageability Checklist

| Action | Tool / Concept | Benefit |
|--------|---------------|---------|
| **Backups** | Volume backups (`postgres_data`, `n8n_data`) | Ensures quick recovery in case of failure |
| **Updates** | `docker compose pull` && `docker compose up -d` | Simple, downtime-minimizing update process |
| **Monitoring** | Docker logs (`docker compose logs -f n8n`) | Essential for debugging and performance tracking |
| **Security** | Caddy + Automated HTTPS | Simplifies certificate management and ensures encrypted traffic |
| **Configuration** | `.env` file + version control | Centralized, reproducible configuration |
| **Scaling** | Docker volumes + external database | Easy migration to larger infrastructure |

---

## Additional Resources

### Official Documentation

- **n8n Documentation**: https://docs.n8n.io/
- **n8n Docker Setup**: https://docs.n8n.io/hosting/installation/docker/
- **PostgreSQL Documentation**: https://www.postgresql.org/docs/14/
- **Caddy Documentation**: https://caddyserver.com/docs/

### Community Resources

- **n8n Forum**: https://community.n8n.io/
- **GitHub Repository**: https://github.com/n8n-io/n8n
- **Workflow Templates**: https://n8n.io/workflows/

### Support

- **Documentation**: See `INSTRUCTIONS.md` for detailed deployment steps
- **Issues**: Report issues at https://github.com/n8n-io/n8n/issues
- **Community**: Join the n8n community forum for help and discussions

---

## License

This deployment guide is provided as-is for educational and production use. n8n is licensed under the [Sustainable Use License](https://github.com/n8n-io/n8n/blob/master/LICENSE.md).

---

## Contributing

Improvements and suggestions for this deployment guide are welcome. Please submit pull requests or open issues for discussion.

---

**Happy Automating! 🚀**

*Empower your business with n8n - where workflows meet innovation.*
