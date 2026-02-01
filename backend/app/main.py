from fastapi import FastAPI
from app.api.endpoints import targets

app = FastAPI(title="Xinsi API", description="Backend for Xinsi App", version="0.1.0")

app.include_router(targets.router, prefix="/api/v1", tags=["targets"])

@app.get("/")
async def root():
    return {"message": "Welcome to Xinsi API"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
