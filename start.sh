#!/usr/bin/env bash
set -e

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKEND_DIR="$ROOT_DIR/foodordering-app-backend"
FRONTEND_DIR="$ROOT_DIR/food-ordering-app-frontend"
BACKEND_LOG="$ROOT_DIR/backend.log"
FRONTEND_LOG="$ROOT_DIR/frontend.log"

export JAVA_HOME=/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home

cleanup() {
  echo ""
  echo "Shutting down services..."
  [ -n "$BACKEND_PID" ] && kill "$BACKEND_PID" 2>/dev/null && echo "Backend stopped."
  [ -n "$FRONTEND_PID" ] && kill "$FRONTEND_PID" 2>/dev/null && echo "Frontend stopped."
  exit 0
}
trap cleanup SIGINT SIGTERM

# --- Stop any existing instances ---
for PORT in 8080 3000; do
  PID=$(lsof -i :"$PORT" -t 2>/dev/null || true)
  if [ -n "$PID" ]; then
    echo "Stopping existing process on port $PORT (PID $PID)..."
    kill "$PID" 2>/dev/null || true
  fi
done
sleep 2

# --- Backend ---
echo "=== Backend ==="
cd "$BACKEND_DIR"

if [ -f .env ]; then
  set -a
  source .env
  set +a
  echo "Loaded .env"
fi

echo "Building backend..."
mvn clean install -DskipTests -q

echo "Starting backend (log: backend.log)..."
java -jar FoodOrderingApp-api/target/FoodOrderingApp-api-1.0-SNAPSHOT.jar > "$BACKEND_LOG" 2>&1 &
BACKEND_PID=$!

echo "Waiting for backend on :8080..."
for i in $(seq 1 30); do
  if curl -s -o /dev/null http://localhost:8080/api/restaurant 2>/dev/null; then
    echo "Backend ready — http://localhost:8080/api/ (PID $BACKEND_PID)"
    break
  fi
  [ "$i" -eq 30 ] && echo "Backend failed to start. Check backend.log" && exit 1
  sleep 2
done

# --- Frontend ---
echo ""
echo "=== Frontend ==="
cd "$FRONTEND_DIR"

echo "Installing dependencies..."
npm install --silent 2>/dev/null

echo "Starting frontend (log: frontend.log)..."
npm start > "$FRONTEND_LOG" 2>&1 &
FRONTEND_PID=$!

echo "Waiting for frontend on :3000..."
for i in $(seq 1 30); do
  if curl -s -o /dev/null http://localhost:3000 2>/dev/null; then
    echo "Frontend ready — http://localhost:3000 (PID $FRONTEND_PID)"
    break
  fi
  [ "$i" -eq 30 ] && echo "Frontend failed to start. Check frontend.log" && exit 1
  sleep 2
done

echo ""
echo "======================================="
echo "  All services running"
echo "  Backend:  http://localhost:8080/api/"
echo "  Frontend: http://localhost:3000"
echo "  Swagger:  http://localhost:8080/api/swagger-ui.html"
echo "======================================="
echo "Press Ctrl+C to stop all services."
wait
