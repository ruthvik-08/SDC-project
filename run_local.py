# Fast local launcher for the KrishiJal web portal and backend API.
# Uvicorn is the ASGI web server that loads our FastAPI app ("main:app") and listens for HTTP requests.
import uvicorn

# Run the server only when this script is executed directly (python3 run_local.py).
if __name__ == "__main__":
    port = 8000  # Standard local development port where both API routes and frontend (/app/) are served.
    print("=" * 75)
    print("STARTING KRISHIJAL: ALL-INDIA CROP STRESS & IRRIGATION PRIORITY SYSTEM")
    print("=" * 75)
    # Print helpful links so the evaluator or developer can immediately open any part of the app.
    print("Project Overview:         http://127.0.0.1:" + str(port) + "/")
    print("Health Check:             http://127.0.0.1:" + str(port) + "/health")
    print("Swagger UI (API Docs):    http://127.0.0.1:" + str(port) + "/docs")
    print("Alternative Docs (Redoc): http://127.0.0.1:" + str(port) + "/redoc")
    print("ML Prediction Endpoint:   POST http://127.0.0.1:" + str(port) + "/predict")
    print("Interactive Web App:      http://127.0.0.1:" + str(port) + "/app/")
    print("=" * 75)
    # Start Uvicorn: "main:app" points to the symlinked backend/main.py FastAPI app;
    # host="0.0.0.0" accepts connections on localhost/127.0.0.1; reload=False avoids duplicate background reloads.
    uvicorn.run("main:app", host="0.0.0.0", port=port, reload=False)
