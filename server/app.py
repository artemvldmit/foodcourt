import base64, hashlib, hmac, json, os, secrets, sqlite3, time
from datetime import datetime
from pathlib import Path
from typing import Optional
from fastapi import FastAPI, Depends, Header, HTTPException, Query, UploadFile, File
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, JSONResponse
from fastapi.encoders import jsonable_encoder
from pydantic import BaseModel, Field

ROOT=Path(__file__).resolve().parent
DB=Path(os.getenv("DB_PATH", ROOT/"app.db"))
UPLOADS=ROOT/"uploads"; UPLOADS.mkdir(exist_ok=True)
SECRET=os.getenv("JWT_SECRET","foodcourt-dev-secret-change-before-deploy").encode()
app=FastAPI(title="FoodCourt API",version="1.0.0",description="Кампусная столовая: меню и предзаказы")
app.add_middleware(CORSMiddleware,allow_origins=["*"],allow_methods=["*"],allow_headers=["*"])

@app.exception_handler(HTTPException)
async def http_error(_, exc):
    return JSONResponse(status_code=exc.status_code,content={"error":{"code":(exc.headers or {}).get("code","REQUEST_ERROR"),"message":str(exc.detail)}})
@app.exception_handler(RequestValidationError)
async def validation_error(_, exc):
    return JSONResponse(status_code=422,content=jsonable_encoder({"error":{"code":"VALIDATION_ERROR","message":"Проверьте переданные поля","details":exc.errors()}}))

def db():
    c=sqlite3.connect(DB); c.row_factory=sqlite3.Row
    c.executescript("""CREATE TABLE IF NOT EXISTS users(id INTEGER PRIMARY KEY,name TEXT NOT NULL,email TEXT UNIQUE NOT NULL,salt TEXT NOT NULL,password TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS menu(id INTEGER PRIMARY KEY,name TEXT NOT NULL,description TEXT NOT NULL,price REAL NOT NULL,category TEXT NOT NULL,imageUrl TEXT NOT NULL,isAvailable INTEGER NOT NULL DEFAULT 1);
    CREATE TABLE IF NOT EXISTS orders(id INTEGER PRIMARY KEY,userId INTEGER NOT NULL,items TEXT NOT NULL,total REAL NOT NULL,status TEXT NOT NULL,pickupTime TEXT NOT NULL,comment TEXT NOT NULL,createdAt TEXT NOT NULL);""")
    if c.execute("select count(*) from menu").fetchone()[0]==0:
        c.executemany("insert into menu(name,description,price,category,imageUrl,isAvailable) values(?,?,?,?,?,1)",[
          ("Плацинда с брынзой","Домашняя плацинда с местной брынзой и зеленью.",38,"Основное","🥧"),
          ("Курица с булгуром","Запечённая курица, булгур и сезонные овощи.",72,"Основное","🍗"),
          ("Овощной суп","Лёгкий суп из сезонных овощей.",32,"Основное","🍲"),
          ("Картофель по-домашнему","Запечённый картофель с розмарином.",24,"Гарнир","🥔"),
          ("Салат из свёклы","Свёкла, орехи и лёгкая заправка.",26,"Гарнир","🥗"),
          ("Сырники","Творожные сырники со сметаной.",35,"Десерт","🥞"),
          ("Компот из яблок","Домашний компот.",15,"Напитки","🧃"),
          ("Кофе латте","Эспрессо и нежное молоко.",28,"Напитки","☕")])
        c.commit()
    return c

def issue_token(uid):
    head=base64.urlsafe_b64encode(b'{"alg":"HS256","typ":"JWT"}').decode().rstrip("=")
    p=base64.urlsafe_b64encode(json.dumps({"sub":uid,"iat":int(time.time()),"exp":int(time.time())+604800}).encode()).decode().rstrip("=")
    signing=head+"."+p;s=base64.urlsafe_b64encode(hmac.new(SECRET,signing.encode(),hashlib.sha256).digest()).decode().rstrip("=")
    return signing+"."+s
def current_user(authorization:Optional[str]=Header(None)):
    try:
        kind,t=authorization.split(" ",1); head,p,s=t.split(".",2); signing=head+"."+p
        expected=base64.urlsafe_b64encode(hmac.new(SECRET,signing.encode(),hashlib.sha256).digest()).decode().rstrip("=")
        header=json.loads(base64.urlsafe_b64decode(head+"="*(-len(head)%4)))
        d=json.loads(base64.urlsafe_b64decode(p+"="*(-len(p)%4)))
        if kind.lower()!="bearer" or header.get("alg")!="HS256" or not hmac.compare_digest(s,expected) or d["exp"]<time.time(): raise ValueError()
        return int(d["sub"])
    except Exception: raise HTTPException(401,"Требуется действующий Bearer token",headers={"code":"UNAUTHORIZED"})
def user_json(r): return {"id":r["id"],"name":r["name"],"email":r["email"]}
def order_json(r):
    d=dict(r); d["items"]=json.loads(d["items"]); return d
def page_json(rows,total,p,l): return {"items":[dict(r) for r in rows],"page":p,"limit":l,"total":total,"pages":(total+l-1)//l}

class Register(BaseModel):
    name:str=Field(min_length=1,max_length=80); email:str; password:str=Field(min_length=6,max_length=128)
class Login(BaseModel): email:str; password:str
class MenuIn(BaseModel):
    name:str=Field(min_length=1,max_length=120); description:str=""; price:float=Field(gt=0); category:str; imageUrl:str=""; isAvailable:bool=True
class OrderIn(BaseModel): items:list[dict]; pickupTime:str; comment:str=""
class OrderPatch(BaseModel): status:str

@app.get("/health")
def health(): return {"status":"ok"}
@app.post("/auth/register")
def register(body:Register):
    c=db(); salt=secrets.token_hex(16); ph=hashlib.pbkdf2_hmac("sha256",body.password.encode(),salt.encode(),180000).hex()
    try:
        cur=c.execute("insert into users(name,email,salt,password) values(?,?,?,?)",(body.name.strip(),body.email.lower().strip(),salt,ph)); c.commit()
    except sqlite3.IntegrityError: raise HTTPException(409,"Email уже зарегистрирован",headers={"code":"CONFLICT"})
    u=c.execute("select * from users where id=?",(cur.lastrowid,)).fetchone()
    return {"token":issue_token(u["id"]),"user":user_json(u)}
@app.post("/auth/login")
def login(body:Login):
    c=db(); u=c.execute("select * from users where email=?",(body.email.lower().strip(),)).fetchone()
    if not u or not hmac.compare_digest(u["password"],hashlib.pbkdf2_hmac("sha256",body.password.encode(),u["salt"].encode(),180000).hex()):
        raise HTTPException(401,"Неверный email или пароль",headers={"code":"UNAUTHORIZED"})
    return {"token":issue_token(u["id"]),"user":user_json(u)}
@app.get("/auth/me")
def me(uid:int=Depends(current_user)): return user_json(db().execute("select * from users where id=?",(uid,)).fetchone())

@app.get("/menu-items")
def list_menu(search:str="",category:str="",page:int=Query(1,ge=1),limit:int=Query(20,ge=1,le=100),uid:int=Depends(current_user)):
    c=db(); where="where (name like ? or description like ?)"; args=[f"%{search}%",f"%{search}%"]
    if category: where+=" and category=?"; args.append(category)
    total=c.execute(f"select count(*) from menu {where}",args).fetchone()[0]
    rows=c.execute(f"select id,name,description,price,category,imageUrl,isAvailable from menu {where} order by id limit ? offset ?",args+[limit,(page-1)*limit]).fetchall()
    return page_json(rows,total,page,limit)
@app.get("/menu-items/{mid}")
def get_menu(mid:int,uid:int=Depends(current_user)):
    r=db().execute("select * from menu where id=?",(mid,)).fetchone()
    if not r: raise HTTPException(404,"Блюдо не найдено",headers={"code":"NOT_FOUND"})
    return dict(r)
@app.post("/menu-items")
def create_menu(body:MenuIn,uid:int=Depends(current_user)):
    c=db();cur=c.execute("insert into menu(name,description,price,category,imageUrl,isAvailable) values(?,?,?,?,?,?)",(body.name,body.description,body.price,body.category,body.imageUrl,int(body.isAvailable)));c.commit()
    return dict(c.execute("select * from menu where id=?",(cur.lastrowid,)).fetchone())
@app.put("/menu-items/{mid}")
def update_menu(mid:int,body:MenuIn,uid:int=Depends(current_user)):
    c=db()
    if not c.execute("select id from menu where id=?",(mid,)).fetchone(): raise HTTPException(404,"Блюдо не найдено",headers={"code":"NOT_FOUND"})
    c.execute("update menu set name=?,description=?,price=?,category=?,imageUrl=?,isAvailable=? where id=?",(body.name,body.description,body.price,body.category,body.imageUrl,int(body.isAvailable),mid));c.commit()
    return dict(c.execute("select * from menu where id=?",(mid,)).fetchone())
@app.delete("/menu-items/{mid}")
def delete_menu(mid:int,uid:int=Depends(current_user)):
    c=db(); c.execute("delete from menu where id=?",(mid,)); c.commit(); return {"deleted":True}

@app.post("/orders")
def create_order(body:OrderIn,uid:int=Depends(current_user)):
    try:
        h,m=map(int,body.pickupTime.split(":"))
        if not (9<=h<=17 and 0<=m<60 and (h<17 or m==0)): raise ValueError()
    except Exception: raise HTTPException(422,"Время выдачи должно быть с 09:00 до 17:00",headers={"code":"VALIDATION_ERROR"})
    if not body.items: raise HTTPException(422,"Корзина пуста",headers={"code":"VALIDATION_ERROR"})
    c=db(); lines=[]; total=0.0
    for line in body.items:
        try: mid=int(line["itemId"]); qty=int(line["quantity"])
        except Exception: raise HTTPException(422,"Некорректный состав заказа",headers={"code":"VALIDATION_ERROR"})
        if qty<1: raise HTTPException(422,"Количество должно быть положительным",headers={"code":"VALIDATION_ERROR"})
        r=c.execute("select id,name,price,isAvailable from menu where id=?",(mid,)).fetchone()
        if not r or not r["isAvailable"]: raise HTTPException(409,"Одно из блюд недоступно",headers={"code":"CONFLICT"})
        lines.append({"itemId":mid,"name":r["name"],"price":r["price"],"quantity":qty}); total+=r["price"]*qty
    created=datetime.now().astimezone().isoformat(timespec="seconds")
    cur=c.execute("insert into orders(userId,items,total,status,pickupTime,comment,createdAt) values(?,?,?,?,?,?,?)",(uid,json.dumps(lines,ensure_ascii=False),total,"Принят",body.pickupTime,body.comment,created));c.commit()
    return order_json(c.execute("select * from orders where id=?",(cur.lastrowid,)).fetchone())
@app.get("/orders")
def list_orders(page:int=Query(1,ge=1),limit:int=Query(20,ge=1,le=100),uid:int=Depends(current_user)):
    c=db(); total=c.execute("select count(*) from orders where userId=?",(uid,)).fetchone()[0]
    rows=c.execute("select * from orders where userId=? order by id desc limit ? offset ?",(uid,limit,(page-1)*limit)).fetchall()
    return {"items":[order_json(r) for r in rows],"page":page,"limit":limit,"total":total,"pages":(total+limit-1)//limit}
@app.get("/orders/{oid}")
def get_order(oid:int,uid:int=Depends(current_user)):
    r=db().execute("select * from orders where id=? and userId=?",(oid,uid)).fetchone()
    if not r: raise HTTPException(404,"Заказ не найден",headers={"code":"NOT_FOUND"})
    return order_json(r)
@app.put("/orders/{oid}")
def update_order(oid:int,body:OrderPatch,uid:int=Depends(current_user)):
    if body.status not in ("Принят","Готовится","Готов","Отменён"): raise HTTPException(422,"Недопустимый статус",headers={"code":"VALIDATION_ERROR"})
    c=db()
    if not c.execute("select id from orders where id=? and userId=?",(oid,uid)).fetchone(): raise HTTPException(404,"Заказ не найден",headers={"code":"NOT_FOUND"})
    c.execute("update orders set status=? where id=? and userId=?",(body.status,oid,uid));c.commit();return get_order(oid,uid)
@app.delete("/orders/{oid}")
def cancel_order(oid:int,uid:int=Depends(current_user)):
    c=db();c.execute("update orders set status='Отменён' where id=? and userId=?",(oid,uid));c.commit();return {"cancelled":True}

@app.post("/files")
async def upload(file:UploadFile=File(...),uid:int=Depends(current_user)):
    data=await file.read(5*1024*1024+1)
    if len(data)>5*1024*1024: raise HTTPException(413,"Размер файла превышает 5 МБ",headers={"code":"VALIDATION_ERROR"})
    name=secrets.token_hex(16)+Path(file.filename or "").suffix[:12]; (UPLOADS/name).write_bytes(data)
    return {"id":name,"url":f"/files/{name}"}
@app.get("/files/{name}")
def download(name:str):
    path=(UPLOADS/name).resolve()
    if path.parent!=UPLOADS.resolve() or not path.is_file(): raise HTTPException(404,"Файл не найден",headers={"code":"NOT_FOUND"})
    return FileResponse(path,filename=name,content_disposition_type="attachment",headers={"Content-Security-Policy":"default-src 'none'; sandbox"})

@app.on_event("startup")
def initialize(): db().close()

