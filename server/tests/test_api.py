import os
os.environ.setdefault('AHURA_SESSION_SECRET', 'test-secret-signing-key-with-at-least-32-bytes')
os.environ.setdefault('MODEL_API_KEY', 'test-model-key')
os.environ.setdefault('MODEL_NAME', 'test-model')

from fastapi.testclient import TestClient
from app.main import app
import app.main as main

client = TestClient(app)

def session_headers():
    response = client.post('/v1/session')
    assert response.status_code == 200
    return {'Authorization': 'Bearer ' + response.json()['token']}

def test_health_reports_service():
    response = client.get('/health')
    assert response.status_code == 200
    assert response.json()['service'] == 'ahura-chat'

def test_session_issues_short_lived_token():
    response = client.post('/v1/session')
    assert response.status_code == 200
    assert response.json()['expires_in'] == 86400
    assert isinstance(response.json()['token'], str)

def test_rejects_missing_session():
    response = client.post('/v1/chat', json={'message': 'سلام'})
    assert response.status_code == 401

def test_validates_blank_message():
    response = client.post('/v1/chat', headers=session_headers(), json={'message': '   '})
    assert response.status_code == 422

def test_crisis_message_returns_immediate_safe_response(monkeypatch):
    async def should_not_call(*args, **kwargs):
        raise AssertionError('provider must not be called for crisis')
    monkeypatch.setattr(main, 'generate_reply', should_not_call)
    response = client.post('/v1/chat', headers=session_headers(), json={'message': 'قصد خودکشی دارم'})
    assert response.status_code == 200
    assert 'تنها نمان' in response.json()['reply']

def test_normal_message_calls_provider(monkeypatch):
    async def fake_reply(message, history):
        assert message == 'سلام'
        return 'سلام، خوش آمدی.'
    monkeypatch.setattr(main, 'generate_reply', fake_reply)
    response = client.post('/v1/chat', headers=session_headers(), json={'message': 'سلام'})
    assert response.status_code == 200
    assert response.json() == {'reply': 'سلام، خوش آمدی.'}
