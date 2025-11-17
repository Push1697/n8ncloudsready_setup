# n8n Production Deployment - Quick Start Instructions

> **Just Click and Run Commands** 🚀

This guide provides copy-paste commands to deploy n8n with PostgreSQL and Caddy in minutes.

---

## Table of Contents

- [Prerequisites Check](#prerequisites-check)
- [Quick Deployment (IP-Based Access)](#quick-deployment-ip-based-access)
- [Post-Deployment Steps](#post-deployment-steps)
- [Managing Your Deployment](#managing-your-deployment)
- [Migrating to Domain (HTTPS)](#migrating-to-domain-https)
- [Backup and Restore](#backup-and-restore)
- [Troubleshooting](#troubleshooting)

---

## Prerequisites Check

### 1. Verify Docker Installation

```bash
# Check Docker version (should be 20.10+)
docker --version

# Check Docker Compose version (should be 2.0+)
docker compose version
```

**If not installed:**

```bash
# Install Docker (Ubuntu/Debian)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add your user to docker group (to run without sudo)
sudo usermod -aG docker $USER

# Log out and back in, then verify
docker run hello-world
```

### 2. Check Server Requirements

```bash
# Check available memory (should be 2GB+)
free -h

# Check available disk space (should be 10GB+)
df -h

# Check if ports 80 and 443 are available
sudo ss -tlnp | grep -E ':80|:443'
```

**If ports are in use**, you'll need to stop the conflicting service or use different ports.

---

## Quick Deployment (IP-Based Access)

### Step 1: Navigate to Deployment Directory

```bash
# Go to the n8n directory
cd /home/user/n8n

# Verify files exist
ls -la
```

**Expected files:**
- `docker-compose.yml`
- `Caddyfile`
- `.env.example`

### Step 2: Create Environment Configuration

```bash
# Copy the example environment file
cp .env.example .env
```

### Step 3: Generate Secure Encryption Key

**Choose ONE of these methods to generate a secure encryption key:**

```bash
# Method 1: Base64 encoded (recommended)
openssl rand -base64 32

# Method 2: Hexadecimal
openssl rand -hex 32

# Method 3: Alphanumeric only
cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 32 | head -n 1
```

**Copy the generated key** - you'll need it in the next step.

### Step 4: Configure Environment Variables

```bash
# Edit the .env file
nano .env
```

**Update these critical values:**

1. **Keep for IP-based access:**
   ```env
   N8N_HOST=:80
   N8N_PROTOCOL=http
   ```

2. **Set strong database password:**
   ```env
   POSTGRES_PASSWORD=YourStrongDatabasePassword123!
   ```

3. **Paste your encryption key:**
   ```env
   N8N_ENCRYPTION_KEY=paste_your_generated_key_here
   ```

**Save and exit:**
- Press `Ctrl + O` to save
- Press `Enter` to confirm
- Press `Ctrl + X` to exit

### Step 5: Deploy n8n

```bash
# Start all services in detached mode
docker compose up -d
```

**Expected output:**
```
[+] Running 4/4
 ✔ Network n8n_default            Created
 ✔ Network n8n_internal          Created
 ✔ Container n8n_postgres        Started
 ✔ Container n8n_app             Started
 ✔ Container n8n_caddy           Started
```

### Step 6: Verify Deployment

```bash
# Check all containers are running
docker compose ps
```

**Expected output:**
```
NAME              IMAGE            STATUS
n8n_caddy         caddy:2          Up (healthy)
n8n_app           n8nio/n8n        Up (healthy)
n8n_postgres      postgres:14      Up (healthy)
```

```bash
# View startup logs
docker compose logs -f
```

Press `Ctrl + C` to stop viewing logs.

### Step 7: Get Your Server IP Address

```bash
# Get public IP address
curl -4 ifconfig.me
```

**Copy this IP address.**

### Step 8: Access n8n

Open your web browser and navigate to:

```
http://YOUR_SERVER_IP
```

**Example:** `http://123.456.789.012`

---

## Post-Deployment Steps

### 1. Initial n8n Setup

When you first access n8n, you'll be prompted to:

1. **Create an owner account**
   - Set email and strong password
   - This is your main admin account

2. **Configure your workspace**
   - Set your preferences
   - Optionally enable telemetry

### 2. Security Recommendations

```bash
# Secure the .env file (contains sensitive data)
chmod 600 .env

# Verify file permissions
ls -la .env
```

**Output should show:** `-rw-------` (only owner can read/write)

### 3. Optional: Configure Firewall

```bash
# If using UFW (Ubuntu Firewall)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp  # Keep SSH access
sudo ufw enable

# Verify rules
sudo ufw status
```

---

## Managing Your Deployment

### View Logs

```bash
# View all logs (live)
docker compose logs -f

# View specific service logs
docker compose logs -f n8n
docker compose logs -f postgres
docker compose logs -f caddy

# View last 50 lines
docker compose logs --tail=50 n8n
```

### Check Container Status

```bash
# Quick status
docker compose ps

# Detailed status with resource usage
docker stats
```

### Stop Services

```bash
# Stop all services (containers remain)
docker compose stop

# Stop specific service
docker compose stop n8n
```

### Start Services

```bash
# Start all stopped services
docker compose start

# Start specific service
docker compose start n8n
```

### Restart Services

```bash
# Restart all services
docker compose restart

# Restart specific service
docker compose restart n8n
```

### Completely Remove Deployment

```bash
# Stop and remove containers (keeps volumes/data)
docker compose down

# Stop and remove EVERYTHING including data (DESTRUCTIVE!)
docker compose down -v
```

⚠️ **Warning:** `docker compose down -v` will delete all your workflows and data!

---

## Migrating to Domain (HTTPS)

When you're ready to use a domain name with automatic HTTPS:

### Step 1: Configure DNS

Point your domain's A record to your server IP:

```
Type: A
Name: n8n (or @)
Value: YOUR_SERVER_IP
TTL: 3600
```

**Wait for DNS propagation** (usually 5-15 minutes):

```bash
# Check DNS resolution
nslookup n8n.yourdomain.com

# Or use dig
dig n8n.yourdomain.com
```

### Step 2: Update Environment Configuration

```bash
# Edit .env file
nano .env
```

**Change these lines:**

```env
# FROM (IP-based):
N8N_HOST=:80
N8N_PROTOCOL=http

# TO (Domain-based):
N8N_HOST=n8n.yourdomain.com
N8N_PROTOCOL=https
```

**Save and exit** (Ctrl + O, Enter, Ctrl + X)

### Step 3: Restart Services

```bash
# Restart to apply changes
docker compose down
docker compose up -d
```

### Step 4: Verify HTTPS

```bash
# Watch Caddy obtain SSL certificate
docker compose logs -f caddy
```

**Look for:** `certificate obtained successfully`

**Access your n8n instance:**

```
https://n8n.yourdomain.com
```

Caddy will automatically:
- Obtain SSL certificate from Let's Encrypt
- Redirect HTTP to HTTPS
- Renew certificates before expiration

---

## Backup and Restore

### Manual Backup

```bash
# Create backup directory with timestamp
BACKUP_DIR=~/n8n-backups/$(date +%Y%m%d_%H%M%S)
mkdir -p "$BACKUP_DIR"

# Navigate to n8n directory
cd /home/user/n8n

# Backup database (SQL dump)
docker compose exec -T postgres pg_dump -U ${POSTGRES_USER} ${POSTGRES_DB} > "$BACKUP_DIR/database.sql"

# Backup configuration files
cp .env "$BACKUP_DIR/.env"
cp docker-compose.yml "$BACKUP_DIR/docker-compose.yml"
cp Caddyfile "$BACKUP_DIR/Caddyfile"

# Backup all data directories (compressed)
tar -czf "$BACKUP_DIR/data-backup.tar.gz" \
  --exclude='./data/postgres/pgdata/postmaster.pid' \
  ./data

echo "Backup completed in: $BACKUP_DIR"
ls -lh "$BACKUP_DIR"
```

**Quick One-Line Backup**:

```bash
# Complete backup as single archive
tar -czf ~/n8n-backup-$(date +%Y%m%d_%H%M%S).tar.gz \
  --exclude='./data/postgres/pgdata/postmaster.pid' \
  -C /home/user/n8n .env docker-compose.yml Caddyfile data/
```

### Automated Daily Backup Script

```bash
# Create backup script
cat > ~/n8n-backup.sh << 'EOF'
#!/bin/bash

# Configuration
BACKUP_DIR=~/n8n-backups
RETENTION_DAYS=7
N8N_DIR=/home/user/n8n

# Create backup directory with timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_PATH="$BACKUP_DIR/$TIMESTAMP"
mkdir -p "$BACKUP_PATH"

# Navigate to n8n directory
cd "$N8N_DIR" || exit 1

# Load environment variables
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

# Backup database (SQL dump)
echo "Backing up database..."
docker compose exec -T postgres pg_dump -U "${POSTGRES_USER}" "${POSTGRES_DB}" > "$BACKUP_PATH/database.sql"

# Backup configuration files
echo "Backing up configuration files..."
cp .env "$BACKUP_PATH/.env"
cp docker-compose.yml "$BACKUP_PATH/docker-compose.yml"
cp Caddyfile "$BACKUP_PATH/Caddyfile"

# Backup data directories (compressed)
echo "Backing up data directories..."
tar -czf "$BACKUP_PATH/data-backup.tar.gz" \
  --exclude='./data/postgres/pgdata/postmaster.pid' \
  --exclude='./data/postgres/pgdata/*.pid' \
  ./data

# Calculate backup size
BACKUP_SIZE=$(du -sh "$BACKUP_PATH" | cut -f1)

# Remove old backups
echo "Removing backups older than $RETENTION_DAYS days..."
find "$BACKUP_DIR" -maxdepth 1 -type d -mtime +$RETENTION_DAYS -exec rm -rf {} \;

# Log completion
echo "[$(date)] Backup completed: $BACKUP_PATH (Size: $BACKUP_SIZE)"
ls -lh "$BACKUP_PATH"

EOF

# Make script executable
chmod +x ~/n8n-backup.sh

# Test the backup script
~/n8n-backup.sh
```

### Setup Automated Daily Backups

```bash
# Add to crontab (runs daily at 2 AM)
(crontab -l 2>/dev/null; echo "0 2 * * * ~/n8n-backup.sh >> ~/n8n-backup.log 2>&1") | crontab -

# Verify crontab
crontab -l
```

### Restore from Backup

```bash
# Set your backup timestamp
BACKUP_DATE="20240101_120000"  # Change this to your backup timestamp
BACKUP_PATH=~/n8n-backups/$BACKUP_DATE

# Stop services
cd /home/user/n8n
docker compose down

# Backup current data (safety measure)
mv data data.old.$(date +%Y%m%d_%H%M%S)

# Restore configuration files
echo "Restoring configuration files..."
cp "$BACKUP_PATH/.env" ./
cp "$BACKUP_PATH/docker-compose.yml" ./
cp "$BACKUP_PATH/Caddyfile" ./

# Restore data directories
echo "Restoring data directories..."
tar -xzf "$BACKUP_PATH/data-backup.tar.gz" -C /home/user/n8n

# Fix permissions
echo "Fixing permissions..."
sudo chown -R $USER:$USER ./data
chmod -R 755 ./data

# Start services
echo "Starting services..."
docker compose up -d

# Wait for services to be healthy
echo "Waiting for services to start..."
sleep 10

# Check status
docker compose ps

echo "Restore completed from backup: $BACKUP_DATE"
echo "Previous data backed up to: data.old.*"
echo "You can remove the old data once you verify everything works."
```

**Alternative: Database-Only Restore**

```bash
# Stop n8n (keep database running)
docker compose stop n8n

# Restore database
BACKUP_DATE="20240101_120000"
docker compose exec -T postgres psql -U ${POSTGRES_USER} -d ${POSTGRES_DB} < ~/n8n-backups/$BACKUP_DATE/database.sql

# Restart all services
docker compose restart

echo "Database restored from: $BACKUP_DATE"
```

---

## Troubleshooting

### Container Won't Start

```bash
# Check container logs
docker compose logs n8n
docker compose logs postgres
docker compose logs caddy

# Check container status
docker compose ps -a

# Force recreate containers
docker compose up -d --force-recreate
```

### Cannot Access Web Interface

```bash
# Check if Caddy is running
docker compose ps caddy

# Check Caddy logs
docker compose logs caddy

# Check if ports are listening
sudo ss -tlnp | grep -E ':80|:443'

# Test local connection
curl -I http://localhost

# Check firewall
sudo ufw status
```

### Database Connection Errors

```bash
# Check PostgreSQL logs
docker compose logs postgres

# Verify database is ready
docker compose exec postgres pg_isready -U n8n_user

# Check internal network
docker network ls
docker network inspect n8n_internal

# Restart database
docker compose restart postgres
```

### Reset n8n (Keep Database)

```bash
# Stop n8n container
docker compose stop n8n

# Remove n8n data volume (will delete workflows!)
docker volume rm n8n_n8n_data

# Restart n8n
docker compose up -d n8n
```

⚠️ **This will delete all workflows but keep execution history in database**

### Complete Fresh Start

```bash
# Stop and remove everything
docker compose down -v

# Remove all related images
docker rmi n8nio/n8n postgres:14 caddy:2

# Start fresh
docker compose up -d
```

⚠️ **This deletes EVERYTHING - use only as last resort**

### Check System Resources

```bash
# Check Docker disk usage
docker system df

# Clean up unused resources
docker system prune -a

# Check container resource usage
docker stats

# Check host system resources
htop  # or 'top' if htop not available
```

### View Execution Logs in n8n

After accessing the web interface:

1. Click on **"Executions"** in the left sidebar
2. View workflow execution history
3. Click on any execution to see detailed logs

---

## Updating n8n

### Check for Updates

```bash
# Pull latest images
docker compose pull
```

### Apply Updates

```bash
# Stop services
docker compose down

# Start with new images
docker compose up -d

# Verify new version
docker compose exec n8n n8n --version
```

### Rollback to Previous Version

If something goes wrong:

```bash
# Edit docker-compose.yml and pin specific version
nano docker-compose.yml
```

Change:
```yaml
image: n8nio/n8n
```

To:
```yaml
image: n8nio/n8n:1.0.0  # specific version
```

Then:
```bash
docker compose down
docker compose up -d
```

---

## Performance Optimization

### Increase Container Resources

Edit `docker-compose.yml` to add resource limits:

```yaml
n8n:
  # ... existing configuration ...
  deploy:
    resources:
      limits:
        cpus: '2'
        memory: 2G
      reservations:
        memory: 1G
```

### Database Optimization

```bash
# Access PostgreSQL
docker compose exec postgres psql -U n8n_user -d n8n_db

# Run vacuum to optimize
VACUUM ANALYZE;

# Check database size
SELECT pg_size_pretty(pg_database_size('n8n_db'));

# Exit
\q
```

### Adjust Execution Data Retention

Edit `.env`:

```env
# Keep executions for 3 days instead of 7
EXECUTIONS_DATA_MAX_AGE=72
```

Restart:
```bash
docker compose restart n8n
```

---

## Quick Reference Commands

### Essential Commands

```bash
# Start all services
docker compose up -d

# Stop all services
docker compose stop

# Restart all services
docker compose restart

# View logs
docker compose logs -f

# Check status
docker compose ps

# Update
docker compose pull && docker compose up -d

# Backup
~/n8n-backup.sh

# Access database CLI
docker compose exec postgres psql -U n8n_user -d n8n_db
```

### Service-Specific Commands

```bash
# n8n only
docker compose restart n8n
docker compose logs -f n8n

# PostgreSQL only
docker compose restart postgres
docker compose logs -f postgres

# Caddy only
docker compose restart caddy
docker compose logs -f caddy
```

---

## Getting Help

### Documentation

- **This Guide**: README.md for detailed information
- **n8n Docs**: https://docs.n8n.io/
- **Docker Docs**: https://docs.docker.com/

### Community Support

- **n8n Forum**: https://community.n8n.io/
- **Discord**: https://discord.gg/n8n

### Emergency Contacts

Save your encryption key and `.env` file in a secure location before you need them!

---

## Success Checklist

After deployment, verify:

- [ ] All containers running: `docker compose ps`
- [ ] n8n accessible in browser
- [ ] Created owner account
- [ ] `.env` file secured: `chmod 600 .env`
- [ ] Encryption key backed up securely
- [ ] Backup script tested: `~/n8n-backup.sh`
- [ ] Automated backups configured in crontab
- [ ] Firewall configured (if applicable)
- [ ] Bookmarked n8n URL

---

**🎉 Congratulations! Your n8n instance is ready for production use!**

Start building powerful automation workflows at `http://YOUR_SERVER_IP` (or `https://your-domain.com` after migration).

**Need help?** Check the troubleshooting section above or visit the n8n community forum.
