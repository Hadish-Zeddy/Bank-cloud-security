"""Educational simulated commerce/banking API. Never use for real funds."""
import os
from decimal import Decimal
from typing import Generator

from fastapi import Depends, FastAPI, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import ForeignKey, Numeric, String, create_engine, select
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column, sessionmaker

DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./demo.db")
engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {},
    pool_pre_ping=True,
)
SessionLocal = sessionmaker(bind=engine, autoflush=False, expire_on_commit=False)


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(120), unique=True)
    price: Mapped[Decimal] = mapped_column(Numeric(12, 2))


class Customer(Base):
    __tablename__ = "customers"
    id: Mapped[int] = mapped_column(primary_key=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)


class Account(Base):
    __tablename__ = "accounts"
    id: Mapped[int] = mapped_column(primary_key=True)
    customer_id: Mapped[int] = mapped_column(ForeignKey("customers.id"))
    balance: Mapped[Decimal] = mapped_column(Numeric(14, 2), default=Decimal("0.00"))


class LedgerEntry(Base):
    __tablename__ = "ledger_entries"
    id: Mapped[int] = mapped_column(primary_key=True)
    account_id: Mapped[int] = mapped_column(ForeignKey("accounts.id"), index=True)
    entry_type: Mapped[str] = mapped_column(String(20))
    amount: Mapped[Decimal] = mapped_column(Numeric(14, 2))


class Order(Base):
    __tablename__ = "orders"
    id: Mapped[int] = mapped_column(primary_key=True)
    customer_id: Mapped[int] = mapped_column(ForeignKey("customers.id"))
    product_id: Mapped[int] = mapped_column(ForeignKey("products.id"))
    quantity: Mapped[int]
    total: Mapped[Decimal] = mapped_column(Numeric(14, 2))


Base.metadata.create_all(engine)
app = FastAPI(title="Secure Commerce Bank - Learning API", version="0.1.0")


def db_session() -> Generator[Session, None, None]:
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


class CustomerIn(BaseModel):
    email: str = Field(min_length=5, max_length=255)


class AccountIn(BaseModel):
    customer_id: int


class AmountIn(BaseModel):
    amount: Decimal = Field(gt=0, max_digits=12, decimal_places=2)


class TransferIn(AmountIn):
    destination_account_id: int


class ProductIn(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=2)


class OrderIn(BaseModel):
    customer_id: int
    product_id: int
    quantity: int = Field(gt=0, le=100)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/products")
def products(db: Session = Depends(db_session)):
    return db.scalars(select(Product)).all()


@app.post("/products", status_code=201)
def create_product(payload: ProductIn, db: Session = Depends(db_session)):
    item = Product(name=payload.name, price=payload.price)
    db.add(item)
    try:
        db.commit()
    except Exception:
        db.rollback()
        raise HTTPException(status_code=409, detail="Product could not be created")
    db.refresh(item)
    return item


@app.post("/customers", status_code=201)
def create_customer(payload: CustomerIn, db: Session = Depends(db_session)):
    customer = Customer(email=payload.email.lower())
    db.add(customer)
    try:
        db.commit()
    except Exception:
        db.rollback()
        raise HTTPException(status_code=409, detail="Customer already exists or is invalid")
    db.refresh(customer)
    return customer


@app.post("/accounts", status_code=201)
def create_account(payload: AccountIn, db: Session = Depends(db_session)):
    if db.get(Customer, payload.customer_id) is None:
        raise HTTPException(status_code=404, detail="Customer not found")
    account = Account(customer_id=payload.customer_id, balance=Decimal("0.00"))
    db.add(account)
    db.commit()
    db.refresh(account)
    return account


@app.get("/accounts/{account_id}")
def get_account(account_id: int, db: Session = Depends(db_session)):
    account = db.get(Account, account_id)
    if account is None:
        raise HTTPException(status_code=404, detail="Account not found")
    return account


@app.post("/accounts/{account_id}/deposit")
def deposit(account_id: int, payload: AmountIn, db: Session = Depends(db_session)):
    account = db.get(Account, account_id)
    if account is None:
        raise HTTPException(status_code=404, detail="Account not found")
    account.balance = Decimal(account.balance) + payload.amount
    db.add(LedgerEntry(account_id=account_id, entry_type="DEPOSIT", amount=payload.amount))
    db.commit()
    db.refresh(account)
    return {"account_id": account.id, "balance": account.balance}


@app.post("/accounts/{account_id}/transfer")
def transfer(account_id: int, payload: TransferIn, db: Session = Depends(db_session)):
    # Demo only: real systems require authz, idempotency, row locking and reconciliation.
    if account_id == payload.destination_account_id:
        raise HTTPException(status_code=400, detail="Source and destination must differ")
    source = db.get(Account, account_id)
    destination = db.get(Account, payload.destination_account_id)
    if source is None or destination is None:
        raise HTTPException(status_code=404, detail="Account not found")
    if Decimal(source.balance) < payload.amount:
        raise HTTPException(status_code=400, detail="Insufficient funds")
    source.balance = Decimal(source.balance) - payload.amount
    destination.balance = Decimal(destination.balance) + payload.amount
    db.add_all([
        LedgerEntry(account_id=source.id, entry_type="TRANSFER_OUT", amount=payload.amount),
        LedgerEntry(account_id=destination.id, entry_type="TRANSFER_IN", amount=payload.amount),
    ])
    db.commit()
    return {"status": "simulated_transfer_complete"}


@app.post("/orders", status_code=201)
def create_order(payload: OrderIn, db: Session = Depends(db_session)):
    if db.get(Customer, payload.customer_id) is None:
        raise HTTPException(status_code=404, detail="Customer not found")
    product = db.get(Product, payload.product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="Product not found")
    order = Order(
        customer_id=payload.customer_id,
        product_id=product.id,
        quantity=payload.quantity,
        total=Decimal(product.price) * payload.quantity,
    )
    db.add(order)
    db.commit()
    db.refresh(order)
    return order
