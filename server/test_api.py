from fastapi.testclient import TestClient
import app as api

def make_client(tmp_path, monkeypatch):
    monkeypatch.setattr(api,"DB",tmp_path/"foodcourt-test.db")
    api.initialize()
    return TestClient(api.app)

def register(client):
    r=client.post("/auth/register",json={"name":"Test Student","email":"student@example.test","password":"safe-pass-123"})
    assert r.status_code==200
    return {"Authorization":"Bearer "+r.json()["token"]}

def test_order_total_and_user_history(tmp_path,monkeypatch):
    c=make_client(tmp_path,monkeypatch);h=register(c)
    menu=c.get("/menu-items",headers=h).json()["items"]
    result=c.post("/orders",headers=h,json={"items":[{"itemId":menu[0]["id"],"quantity":2}],"pickupTime":"12:30","comment":"Без лука"})
    assert result.status_code==200
    assert result.json()["total"]==menu[0]["price"]*2
    assert c.get("/orders",headers=h).json()["total"]==1

def test_rejects_pickup_outside_canteen_hours(tmp_path,monkeypatch):
    c=make_client(tmp_path,monkeypatch);h=register(c);m=c.get("/menu-items",headers=h).json()["items"][0]
    r=c.post("/orders",headers=h,json={"items":[{"itemId":m["id"],"quantity":1}],"pickupTime":"18:00"})
    assert r.status_code==422
    assert r.json()["error"]["code"]=="VALIDATION_ERROR"
