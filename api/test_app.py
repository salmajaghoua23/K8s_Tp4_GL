from app import app

def test_health():
    client = app.test_client()
    response = client.get("/api/health")

    assert response.status_code == 200

    data = response.get_json()

    assert data["status"] == "OK"
    assert data["message"] == "API Kubernetes TP8 - Version 1"