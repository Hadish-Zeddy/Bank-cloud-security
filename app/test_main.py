from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_product_validation():
    response = client.post("/products", json={"name": "Invalid", "price": -1})
    assert response.status_code == 422
