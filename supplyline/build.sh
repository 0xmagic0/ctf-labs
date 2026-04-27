#!/bin/bash
# SupplyLine Lab - Build Script
# This script builds and initializes the full lab environment.

set -eo pipefail

echo "[*] SupplyLine Lab Builder"
echo "[*] ========================"
echo ""

# Step 1: Build and start all containers
echo "[1/5] Building and starting containers..."
docker compose up -d --build

# Step 2: Wait for MySQL to be fully ready (not just ping, but accepting queries)
echo "[2/5] Waiting for MySQL to be fully ready..."
MAX_RETRIES=30
RETRY=0
until docker exec supplyline-db mysql -uroot -proot -e "SELECT 1" craftcms 2>/dev/null | grep -q 1; do
    RETRY=$((RETRY + 1))
    if [ $RETRY -ge $MAX_RETRIES ]; then
        echo "[-] MySQL did not start in time. Check logs: docker compose logs db"
        exit 1
    fi
    echo "      Waiting... ($RETRY/$MAX_RETRIES)"
    sleep 3
done
echo "      MySQL is ready and accepting connections."

# Step 3: Install CraftCMS (DB config is baked into the Docker image)
echo "[3/5] Running CraftCMS installer..."
echo "      Giving MySQL a moment to fully initialize..."
sleep 5
docker exec -w /var/www/html -e CRAFT_ALLOW_SUPERUSER=1 supplyline-web \
    php craft install/craft \
    --interactive=0 \
    --email=admin@supplyline.local \
    --username=admin \
    --password=Adm1nP@ssw0rd \
    --site-name=SupplyLine \
    --site-url=http://localhost \
    --language=en-US
echo "      CraftCMS installed."

# Step 4: Verify CraftCMS responds
echo "[4/5] Verifying CraftCMS is responding..."
MAX_RETRIES=10
RETRY=0
until curl -s -o /dev/null -w "%{http_code}" http://localhost:80 | grep -qE "200|302"; do
    RETRY=$((RETRY + 1))
    if [ $RETRY -ge $MAX_RETRIES ]; then
        echo "[-] CraftCMS is not responding. Check logs: docker compose logs craftcms"
        exit 1
    fi
    sleep 2
done
echo "      CraftCMS is responding (HTTP 200)."

# Step 5: Verify the full chain
echo "[5/5] Running chain verification..."

# Verify local.txt
LOCAL_FLAG=$(docker exec supplyline-web cat /var/www/local.txt 2>/dev/null)
if [ "$LOCAL_FLAG" = "a3f5b8c2d1e4f6a7b9c0d2e3f4a5b6c7" ]; then
    echo "      [OK] local.txt flag is in place on Box 1"
else
    echo "      [FAIL] local.txt flag missing or incorrect on Box 1"
fi

# Verify proof.txt
PROOF_FLAG=$(docker exec supplyline-ci cat /root/proof.txt 2>/dev/null)
if [ "$PROOF_FLAG" = "d41d8cd98f00b204e9800998ecf8427e" ]; then
    echo "      [OK] proof.txt flag is in place on Box 2"
else
    echo "      [FAIL] proof.txt flag missing or incorrect on Box 2"
fi

# Verify env vars are visible
JENKINS_ENV=$(docker exec supplyline-web env | grep JENKINS_URL)
if [ -n "$JENKINS_ENV" ]; then
    echo "      [OK] Jenkins env vars are set on Box 1"
else
    echo "      [FAIL] Jenkins env vars not found on Box 1"
fi

# Verify Jenkins is reachable from Box 1
JENKINS_STATUS=$(docker exec supplyline-web curl -s -o /dev/null -w "%{http_code}" -u "deployer:BuildAndShip2025!" http://172.21.0.4:8080/script 2>/dev/null)
if [ "$JENKINS_STATUS" = "200" ]; then
    echo "      [OK] Jenkins Script Console is reachable from Box 1"
else
    echo "      [FAIL] Jenkins not reachable from Box 1 (HTTP $JENKINS_STATUS)"
fi

# Verify Groovy execution works
GROOVY_RESULT=$(docker exec supplyline-web bash -c '
    COOKIEJAR=/tmp/jverify
    CRUMB=$(curl -s -c $COOKIEJAR -u "deployer:BuildAndShip2025!" \
        "http://172.21.0.4:8080/crumbIssuer/api/json" | \
        grep -o "\"crumb\":\"[^\"]*\"" | cut -d\" -f4)
    curl -s -b $COOKIEJAR -u "deployer:BuildAndShip2025!" \
        -H "Jenkins-Crumb: $CRUMB" \
        -d "script=println+new+File(%22/root/proof.txt%22).text" \
        "http://172.21.0.4:8080/scriptText"
' 2>/dev/null)
if [ "$GROOVY_RESULT" = "d41d8cd98f00b204e9800998ecf8427e" ]; then
    echo "      [OK] Full chain verified: Groovy Script Console reads proof.txt"
else
    echo "      [FAIL] Groovy execution did not return expected flag"
fi

echo ""
echo "[+] SupplyLine Lab is ready!"
echo ""
echo "    Box 1 (CraftCMS):  http://localhost:80"
echo "    Box 2 (Jenkins):   Internal only (172.21.0.4:8080)"
echo ""
echo "    Attack starts at Box 1. Good luck!"
