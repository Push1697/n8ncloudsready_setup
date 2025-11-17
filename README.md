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

All critical data is stored in Docker volumes:

- `postgres_data`: PostgreSQL database files
- `n8n_data`: n8n workflows, credentials, and settings
- `caddy_data`: SSL certificates and Caddy configuration
- `caddy_config`: Caddy runtime configuration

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

- **Image**: `postgres:14` - Stable, long-term support version
- **Health Checks**: Ensures database is ready before n8n starts
- **Persistent Storage**: Data stored in `postgres_data` volume
- **Environment Variables**: User, password, and database name from `.env`
- **Network**: Connected only to internal network (not exposed to internet)

**Why PostgreSQL 14?**

PostgreSQL 14 offers excellent stability, performance improvements, and will receive support until November 2026, making it ideal for production deployments.

### 2. n8n Application Service

**Configuration Highlights:**

- **Image**: `n8nio/n8n` - Official n8n Docker image
- **Database Integration**: Configured to use PostgreSQL instead of SQLite
- **Encryption**: Uses `N8N_ENCRYPTION_KEY` for credential encryption
- **Webhook Support**: Properly configured webhook URL for external integrations
- **Data Pruning**: Automatically removes execution data older than 7 days (168 hours)
- **Networks**: Connected to both internal (database) and default (Caddy) networks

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

- **Image**: `caddy:2` - Modern web server with automatic HTTPS
- **Port Exposure**: 80 (HTTP) and 443 (HTTPS)
- **Configuration**: Loaded from `Caddyfile`
- **SSL Storage**: Certificates stored in `caddy_data` volume
- **Dependency**: Waits for n8n to be available before starting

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
# Create backup directory
mkdir -p ~/n8n-backups/$(date +%Y%m%d)

# Backup PostgreSQL data
docker compose exec postgres pg_dump -U $POSTGRES_USER $POSTGRES_DB > ~/n8n-backups/$(date +%Y%m%d)/n8n_db.sql

# Backup Docker volumes
docker run --rm -v n8n_postgres_data:/data -v ~/n8n-backups/$(date +%Y%m%d):/backup ubuntu tar czf /backup/postgres_data.tar.gz /data
docker run --rm -v n8n_n8n_data:/data -v ~/n8n-backups/$(date +%Y%m%d):/backup ubuntu tar czf /backup/n8n_data.tar.gz /data
docker run --rm -v n8n_caddy_data:/data -v ~/n8n-backups/$(date +%Y%m%d):/backup ubuntu tar czf /backup/caddy_data.tar.gz /data

# Backup configuration files
cp .env ~/n8n-backups/$(date +%Y%m%d)/.env
cp docker-compose.yml ~/n8n-backups/$(date +%Y%m%d)/docker-compose.yml
cp Caddyfile ~/n8n-backups/$(date +%Y%m%d)/Caddyfile
```

### Recovery Process

```bash
# Stop all services
docker compose down

# Restore volumes (example for postgres_data)
docker run --rm -v n8n_postgres_data:/data -v ~/n8n-backups/20240101:/backup ubuntu tar xzf /backup/postgres_data.tar.gz -C /

# Restore configuration
cp ~/n8n-backups/20240101/.env ./.env

# Start services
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
