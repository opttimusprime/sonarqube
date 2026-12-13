#!/usr/bin/env bash

set -Eeuo pipefail

# ---------------------------------------------
# Installation Logging
# ---------------------------------------------

LOG_FILE="/var/log/sonarqube-userdata.log"

exec > >(tee -a "${LOG_FILE}") 2>&1

echo "============================================="
echo "Starting SonarQube installation"
echo "Started at: $(date)"
echo "============================================="

# ---------------------------------------------
# Install Required Packages
# ---------------------------------------------

dnf update -y
dnf install -y docker

# ---------------------------------------------
# Configure Docker
# ---------------------------------------------

systemctl enable --now docker

usermod -aG docker ec2-user

docker --version

# ---------------------------------------------
# Configure Linux Kernel Parameters
# ---------------------------------------------

cat > /etc/sysctl.d/99-sonarqube.conf <<'EOF'
vm.max_map_count=524288
fs.file-max=131072
EOF

sysctl --system

# ---------------------------------------------
# Create Docker Network
# ---------------------------------------------

if ! docker network inspect sonarqube-net >/dev/null 2>&1; then
    docker network create sonarqube-net
fi

# ---------------------------------------------
# Create Persistent Docker Volumes
# ---------------------------------------------

docker volume create sonarqube_postgres_data
docker volume create sonarqube_data
docker volume create sonarqube_logs
docker volume create sonarqube_extensions

# ---------------------------------------------
# Deploy PostgreSQL Container
# ---------------------------------------------

if docker container inspect sonarqube-postgres >/dev/null 2>&1; then

    docker start sonarqube-postgres

else

    docker run -d \
        --name sonarqube-postgres \
        --restart always \
        --network sonarqube-net \
        -e POSTGRES_USER=sonar \
        -e POSTGRES_PASSWORD=sonarpassword \
        -e POSTGRES_DB=sonarqube \
        -v sonarqube_postgres_data:/var/lib/postgresql/data \
        postgres:15

fi

# ---------------------------------------------
# Wait for PostgreSQL Readiness
# ---------------------------------------------

echo "Waiting for PostgreSQL to become ready"

POSTGRES_READY=false

for attempt in $(seq 1 60); do

    if docker exec sonarqube-postgres \
        pg_isready -U sonar -d sonarqube -h 127.0.0.1; then

        POSTGRES_READY=true
        break

    fi

    echo "PostgreSQL readiness attempt: ${attempt}"
    sleep 5

done

if [[ "${POSTGRES_READY}" != "true" ]]; then
    echo "ERROR: PostgreSQL failed to become ready"
    docker logs --tail 100 sonarqube-postgres
    exit 1
fi

echo "PostgreSQL is ready"

# ---------------------------------------------
# Deploy SonarQube Container
# ---------------------------------------------

if docker container inspect sonarqube >/dev/null 2>&1; then

    docker start sonarqube

else

    docker run -d \
        --name sonarqube \
        --restart always \
        --network sonarqube-net \
        --ulimit nofile=131072:131072 \
        --ulimit nproc=8192:8192 \
        -p 9000:9000 \
        -e SONAR_JDBC_URL=jdbc:postgresql://sonarqube-postgres:5432/sonarqube \
        -e SONAR_JDBC_USERNAME=sonar \
        -e SONAR_JDBC_PASSWORD=sonarpassword \
        -v sonarqube_data:/opt/sonarqube/data \
        -v sonarqube_logs:/opt/sonarqube/logs \
        -v sonarqube_extensions:/opt/sonarqube/extensions \
        sonarqube:community

fi

# ---------------------------------------------
# Wait for SonarQube Readiness
# ---------------------------------------------

echo "Waiting for SonarQube to become ready"

SONARQUBE_READY=false

for attempt in $(seq 1 90); do

    if curl -fsS --max-time 5 \
        http://localhost:9000/api/system/status \
        | grep -Eq '"status"[[:space:]]*:[[:space:]]*"UP"'; then

        SONARQUBE_READY=true
        break

    fi

    echo "SonarQube readiness attempt: ${attempt}"
    sleep 10

done

if [[ "${SONARQUBE_READY}" != "true" ]]; then
    echo "ERROR: SonarQube failed to become ready"
    docker logs --tail 100 sonarqube
    exit 1
fi

# ---------------------------------------------
# Installation Summary
# ---------------------------------------------

docker ps

echo "============================================="
echo "SonarQube installation completed successfully"
echo "Application port: 9000"
echo "Database port: 5432 (Docker network only)"
echo "Completed at: $(date)"
echo "============================================="
