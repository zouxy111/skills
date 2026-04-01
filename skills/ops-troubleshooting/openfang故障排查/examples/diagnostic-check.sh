#!/bin/bash
# OpenFang Diagnostic Check Script

set -e

echo "=== OpenFang Diagnostic Check ==="
echo ""

# Check if openfang is installed
echo "1. Checking openfang installation..."
if command -v openfang &> /dev/null; then
    echo "   ✓ openfang found: $(which openfang)"
    openfang --version
else
    echo "   ✗ openfang not found in PATH"
    exit 1
fi

echo ""

# Check config file
echo "2. Checking configuration file..."
CONFIG_FILE="$HOME/.openfang/config.toml"
if [ -f "$CONFIG_FILE" ]; then
    echo "   ✓ Config file found"
else
    echo "   ✗ Config file not found. Run 'openfang init'"
    exit 1
fi

echo ""

# Check API keys
echo "3. Checking API keys..."
if [ -n "$GROQ_API_KEY" ]; then
    echo "   ✓ GROQ_API_KEY is set"
else
    echo "   ⚠ GROQ_API_KEY not set"
fi

if [ -n "$ANTHROPIC_API_KEY" ]; then
    echo "   ✓ ANTHROPIC_API_KEY is set"
else
    echo "   ⚠ ANTHROPIC_API_KEY not set"
fi

if [ -n "$OPENAI_API_KEY" ]; then
    echo "   ✓ OPENAI_API_KEY is set"
else
    echo "   ⚠ OPENAI_API_KEY not set"
fi

echo ""

# Check daemon status
echo "4. Checking daemon status..."
if openfang status &> /dev/null; then
    echo "   ✓ Daemon is running"
else
    echo "   ✗ Daemon is not running"
    echo "   Run 'openfang start' to start the daemon"
fi

echo ""

# Check port availability
echo "5. Checking port 4200..."
if lsof -i :4200 &> /dev/null || netstat -aon | grep -q ":4200"; then
    echo "   ✓ Port 4200 is in use"
else
    echo "   ⚠ Port 4200 is not in use"
fi

echo ""

# Check database
echo "6. Checking database..."
DB_FILE="$HOME/.openfang/data/openfang.db"
if [ -f "$DB_FILE" ]; then
    DB_SIZE=$(du -h "$DB_FILE" | cut -f1)
    echo "   ✓ Database found: $DB_SIZE"
else
    echo "   ⚠ Database not found"
fi

echo ""

# Check health endpoint
echo "7. Checking health endpoint..."
if curl -s http://127.0.0.1:4200/api/health &> /dev/null; then
    echo "   ✓ API is responding"
    curl -s http://127.0.0.1:4200/api/health | head -c 200
    echo ""
else
    echo "   ✗ API is not responding"
    echo "   Start daemon with 'openfang start'"
fi

echo ""

# Run openfang doctor
echo "8. Running openfang doctor..."
openfang doctor

echo ""
echo "=== Diagnostic Complete ==="
