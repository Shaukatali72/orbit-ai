from fastapi.testclient import TestClient

from backend.app import create_app


def test_health_reports_ready():
    assert TestClient(create_app()).get("/health").json() == {"status": "ok"}


def test_demo_reply_is_explicitly_labeled(monkeypatch):
    monkeypatch.delenv("ORBIT_API_KEY", raising=False)
    response = TestClient(create_app()).post("/v1/chat", json={"message": "Plan my week"})
    assert response.status_code == 200
    assert response.json()["mode"] == "demo"
    assert response.json()["reply"]


def test_rejects_blank_message():
    response = TestClient(create_app()).post("/v1/chat", json={"message": "   "})
    assert response.status_code == 422


def test_rejects_oversize_message():
    response = TestClient(create_app()).post("/v1/chat", json={"message": "a" * 4001})
    assert response.status_code == 422


def test_provider_failure_does_not_expose_private_details():
    def fail(_message):
        raise RuntimeError("private operational detail")

    response = TestClient(create_app(fail)).post("/v1/chat", json={"message": "hello"})
    assert response.status_code == 502
    assert "private operational detail" not in response.text
