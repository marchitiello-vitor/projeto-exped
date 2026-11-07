
from sqlalchemy import (
    Column,
    Integer,
    String,
    Boolean,
    DateTime,
    ForeignKey,
    UniqueConstraint,
    func
)
from sqlalchemy.orm import relationship

from app.database import Base


class Usuario(Base):
    __tablename__ = "usuarios"

    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String(150), nullable=False)
    usuario = Column(String(50), unique=True, nullable=False, index=True)
    senha_hash = Column(String(255), nullable=False)
    perfil = Column(String(30), nullable=False)
    ativo = Column(Boolean, default=True, nullable=False)

    criado_em = Column(DateTime(timezone=True), server_default=func.now())


class Cliente(Base):
    __tablename__ = "clientes"

    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String(200), nullable=False)
    codigo = Column(String(50), unique=True, nullable=False)
    ativo = Column(Boolean, default=True, nullable=False)

    pedidos = relationship("Pedido", back_populates="cliente")


class Pedido(Base):
    __tablename__ = "pedidos"

    id = Column(Integer, primary_key=True, index=True)

    codigo_op = Column(String(50), nullable=False)
    nota_fiscal = Column(String(50), nullable=False)

    cliente_id = Column(
        Integer,
        ForeignKey("clientes.id"),
        nullable=False
    )

    quantidade_volumes = Column(Integer, nullable=False)

    status = Column(
        String(30),
        default="AGUARDANDO",
        nullable=False
    )

    data_prevista = Column(DateTime(timezone=True))

    criado_em = Column(DateTime(timezone=True), server_default=func.now())

    cliente = relationship("Cliente", back_populates="pedidos")
    volumes = relationship("Volume", back_populates="pedido")

    __table_args__ = (
        UniqueConstraint(
            "codigo_op",
            "nota_fiscal",
            "cliente_id",
            name="uq_identidade_pedido"
        ),
    )


class Volume(Base):
    __tablename__ = "volumes"

    id = Column(Integer, primary_key=True, index=True)

    pedido_id = Column(
        Integer,
        ForeignKey("pedidos.id"),
        nullable=False
    )

    numero_volume = Column(Integer, nullable=False)

    codigo_unico = Column(
        String(100),
        unique=True,
        nullable=False,
        index=True
    )

    status = Column(
        String(30),
        default="AGUARDANDO",
        nullable=False
    )

    criado_em = Column(DateTime(timezone=True), server_default=func.now())

    pedido = relationship("Pedido", back_populates="volumes")

    __table_args__ = (
        UniqueConstraint(
            "pedido_id",
            "numero_volume",
            name="uq_volume_pedido"
        ),
    )


class LeituraVolume(Base):
    __tablename__ = "leituras_volumes"

    id = Column(Integer, primary_key=True, index=True)

    volume_id = Column(
        Integer,
        ForeignKey("volumes.id"),
        nullable=False,
        unique=True
    )

    usuario_id = Column(
        Integer,
        ForeignKey("usuarios.id"),
        nullable=False
    )

    lido_em = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )

    volume = relationship("Volume")
    usuario = relationship("Usuario")
