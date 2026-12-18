#!/usr/bin/env bash
set -o errexit

echo "--- Installing Backend Dependencies ---"
python -m pip install --upgrade pip
pip install --no-cache-dir -r backend/requirements.txt

echo "--- Checking Frontend Build Toolchain ---"
if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
  NODE_MAJOR=$(node -p "process.versions.node.split('.')[0]" 2>/dev/null || echo "0")
  if [ "$NODE_MAJOR" -ge 20 ]; then
    echo "Node v$(node -v) detected — building React frontend assets..."
    cd frontend
    npm ci --no-audit --no-fund || npm install --no-audit --no-fund
    NODE_OPTIONS="${NODE_OPTIONS:---max-old-space-size=384}" npm run build
    cd ..
    rm -rf backend/static
    mkdir -p backend/static
    cp -R frontend/dist/* backend/static/
  else
    echo "Warning: Node $(node -v) is older than Vite requirement (>=20.19); using pre-built backend/static bundle."
  fi
else
  echo "Warning: Node/npm not found; using pre-built backend/static bundle."
fi

echo "--- Verifying Backend App Import ---"
cd backend
python -c "from app.main import app; assert app is not None"
cd ..

echo "--- Build Complete ---"
