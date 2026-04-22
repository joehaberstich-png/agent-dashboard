#!/bin/bash
# Deploy proper dashboard to IONOS server

set -e

echo "🚀 DEPLOYING PROPER DASHBOARD TO IONOS"
echo "========================================"

# Configuration
SFTP_HOST="access-5018595584.webspace-host.com"
SFTP_USER="a2855942"
SFTP_PORT="22"
REMOTE_DIR="htdocs"
LOCAL_DIR="/var/openclaw_users/bb/.openclaw/workspace/proper-dashboard"

# Check if we have the password
if [ -z "$SFTP_PASSWORD" ]; then
    echo "❌ SFTP_PASSWORD environment variable not set"
    echo "Please set it with: export SFTP_PASSWORD='yourpassword'"
    exit 1
fi

echo "📦 Preparing deployment package..."
cd "$LOCAL_DIR"

# Create deployment package
DEPLOY_PACKAGE="dashboard-deploy-proper.tar.gz"
tar -czf "$DEPLOY_PACKAGE" .

echo "📤 Uploading to $SFTP_HOST..."
# Use lftp for better SFTP support
lftp -u "$SFTP_USER,$SFTP_PASSWORD" -p "$SFTP_PORT" sftp://"$SFTP_HOST" <<EOF
cd $REMOTE_DIR
put $DEPLOY_PACKAGE
bye
EOF

echo "✅ Deployment package uploaded"
echo "🌐 Dashboard will be available at: http://$SFTP_HOST/$REMOTE_DIR/"
echo ""
echo "Note: The dashboard runs as a Python Flask app. You may need to:"
echo "1. SSH into the server"
echo "2. Install Python requirements: pip install -r requirements.txt"
echo "3. Run: python api.py"
echo ""
echo "For production, consider using gunicorn:"
echo "gunicorn -w 4 -b 0.0.0.0:5000 api:app"