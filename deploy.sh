#!/bin/bash
# Deployment script for Flask application on Linux/Mac
# This script simulates the deployment process

echo "========================================"
echo "Flask Application Deployment Script"
echo "========================================"
echo ""

# Set deployment directory
DEPLOY_DIR="${DEPLOY_DIR:-/var/www/flask-app}"
BACKUP_DIR="/var/backups/flask-app"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo "Deployment Directory: $DEPLOY_DIR"
echo "Timestamp: $TIMESTAMP"
echo ""

# Create deployment directory if it doesn't exist
if [ ! -d "$DEPLOY_DIR" ]; then
    echo "Creating deployment directory..."
    sudo mkdir -p "$DEPLOY_DIR"
    sudo chown $USER:$USER "$DEPLOY_DIR"
    echo "Deployment directory created."
else
    echo "Deployment directory exists."
    
    # Backup existing deployment
    if [ -f "$DEPLOY_DIR/app.py" ]; then
        echo "Creating backup of existing deployment..."
        sudo mkdir -p "$BACKUP_DIR"
        sudo cp -r "$DEPLOY_DIR" "$BACKUP_DIR/backup_$TIMESTAMP"
        echo "Backup created at: $BACKUP_DIR/backup_$TIMESTAMP"
    fi
fi
echo ""

# Copy application files
echo "Copying application files..."
if [ -d "build" ]; then
    cp -r build/* "$DEPLOY_DIR/"
    echo "Application files copied from build directory."
else
    # If build directory doesn't exist, copy from current directory
    cp app.py "$DEPLOY_DIR/"
    [ -d "templates" ] && cp -r templates "$DEPLOY_DIR/"
    [ -d "static" ] && cp -r static "$DEPLOY_DIR/"
    cp requirements.txt "$DEPLOY_DIR/"
    echo "Application files copied from source directory."
fi
echo ""

# Create/Update deployment info file
echo "Creating deployment information file..."
cat > "$DEPLOY_DIR/deployment_info.txt" << EOF
Deployment Information
======================
Deployment Date: $(date +%Y-%m-%d)
Deployment Time: $(date +%H:%M:%S)
Deployed By: $USER
Hostname: $(hostname)
Build Number: ${BUILD_NUMBER:-N/A}

EOF
echo "Deployment information saved."
echo ""

# Set up virtual environment in deployment directory
echo "Setting up virtual environment in deployment directory..."
cd "$DEPLOY_DIR"
if [ ! -d "venv" ]; then
    python3 -m venv venv
    source venv/bin/activate
    pip install --upgrade pip
    pip install -r requirements.txt
    echo "Virtual environment created and dependencies installed."
else
    echo "Virtual environment already exists."
fi
echo ""

# Stop existing Flask application (if running as a systemd service)
echo "Checking for running Flask service..."
if systemctl is-active --quiet flask-app 2>/dev/null; then
    echo "Stopping Flask application service..."
    sudo systemctl stop flask-app
    echo "Service stopped."
else
    echo "No Flask service found or not running as systemd service."
fi
echo ""

# Create a simple start script
echo "Creating start script..."
cat > "$DEPLOY_DIR/start_app.sh" << 'EOF'
#!/bin/bash
echo "Starting Flask Application..."
cd "$(dirname "$0")"
source venv/bin/activate
export FLASK_APP=app.py
export FLASK_ENV=production
python app.py
EOF
chmod +x "$DEPLOY_DIR/start_app.sh"
echo "Start script created: $DEPLOY_DIR/start_app.sh"
echo ""

# Create systemd service file (optional)
echo "Creating systemd service file template..."
cat > "$DEPLOY_DIR/flask-app.service" << EOF
[Unit]
Description=Flask Application
After=network.target

[Service]
User=$USER
WorkingDirectory=$DEPLOY_DIR
Environment="PATH=$DEPLOY_DIR/venv/bin"
ExecStart=$DEPLOY_DIR/venv/bin/python $DEPLOY_DIR/app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF
echo "Service file template created: $DEPLOY_DIR/flask-app.service"
echo "To install as a service, run:"
echo "sudo cp $DEPLOY_DIR/flask-app.service /etc/systemd/system/"
echo "sudo systemctl daemon-reload"
echo "sudo systemctl enable flask-app"
echo "sudo systemctl start flask-app"
echo ""

# Verify deployment
echo "Verifying deployment..."
[ -f "$DEPLOY_DIR/app.py" ] && echo "[OK] app.py deployed successfully" || echo "[ERROR] app.py not found"
[ -f "$DEPLOY_DIR/requirements.txt" ] && echo "[OK] requirements.txt deployed successfully" || echo "[ERROR] requirements.txt not found"
[ -d "$DEPLOY_DIR/venv" ] && echo "[OK] Virtual environment exists" || echo "[WARNING] Virtual environment not found"
echo ""

echo "========================================"
echo "Deployment completed successfully!"
echo "========================================"
echo ""
echo "To start the application manually, run:"
echo "$DEPLOY_DIR/start_app.sh"
echo ""
echo "Or start it as a service (if configured):"
echo "sudo systemctl start flask-app"
echo ""

exit 0
