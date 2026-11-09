
from sqlalchemy import (
    Column,
    Integer,
    String,
    Boolean,
    DateTime,
    ForeignKey,
    UniqueConstraint,
    Numeric,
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

# ==========================================
# CONTROLE DE TERCEIRIZAÇÃO
# ==========================================


class RemessaTerceirizacao(Base):
    __tablename__ = "remessas_terceirizacao"

    id = Column(Integer, primary_key=True, index=True)

    codigo_barras = Column(
        String(100),
        unique=True,
        nullable=False,
        index=True
    )

    servico = Column(String(100), nullable=False)

    responsavel_servico = Column(
        String(150),
        nullable=False
    )

    usuario_saida_id = Column(
        Integer,
        ForeignKey("usuarios.id"),
        nullable=False
    )

    saida_em = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )

    status = Column(
        String(30),
        default="AGUARDANDO_RETORNO",
        nullable=False
    )

    observacao = Column(String(500))

    usuario_saida = relationship("Usuario")

    itens = relationship(
        "ItemRemessa",
        back_populates="remessa"
    )

    retornos = relationship(
        "RetornoTerceirizacao",
        back_populates="remessa"
    )


class ItemRemessa(Base):
    __tablename__ = "itens_remessa"

    id = Column(Integer, primary_key=True, index=True)

    remessa_id = Column(
        Integer,
        ForeignKey("remessas_terceirizacao.id"),
        nullable=False
    )

    material = Column(
        String(200),
        nullable=False
    )

    peso_enviado = Column(
        Numeric(12, 3),
        nullable=False
    )

    remessa = relationship(
        "RemessaTerceirizacao",
        back_populates="itens"
    )

    retornos = relationship(
        "ItemRetorno",
        back_populates="item_remessa"
    )


class RetornoTerceirizacao(Base):
    __tablename__ = "retornos_terceirizacao"

    id = Column(Integer, primary_key=True, index=True)

    remessa_id = Column(
        Integer,
        ForeignKey("remessas_terceirizacao.id"),
        nullable=False
    )

    usuario_recebimento_id = Column(
        Integer,
        ForeignKey("usuarios.id"),
        nullable=False
    )

    recebido_em = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )

    observacao = Column(String(500))

    remessa = relationship(
        "RemessaTerceirizacao",
        back_populates="retornos"
    )

    usuario_recebimento = relationship("Usuario")

    itens = relationship(
        "ItemRetorno",
        back_populates="retorno"
    )


class ItemRetorno(Base):
    __tablename__ = "itens_retorno"

    id = Column(Integer, primary_key=True, index=True)

    retorno_id = Column(
        Integer,
        ForeignKey("retornos_terceirizacao.id"),
        nullable=False
    )

    item_remessa_id = Column(
        Integer,
        ForeignKey("itens_remessa.id"),
        nullable=False
    )

    peso_recebido = Column(
        Numeric(12, 3),
        nullable=False
    )

    retorno = relationship(
        "RetornoTerceirizacao",
        back_populates="itens"
    )

    item_remessa = relationship(
        "ItemRemessa",
        back_populates="retornos"
    )

    __table_args__ = (
        UniqueConstraint(
            "retorno_id",
            "item_remessa_id",
            name="uq_item_retorno"
        ),
    )


class SessaoGeolocalizacao(Base):
    __tablename__ = "sessoes_geolocalizacao"

    id = Column(Integer, primary_key=True, index=True)

    usuario_id = Column(
        Integer,
        ForeignKey("usuarios.id"),
        nullable=False,
        index=True
    )

    token_jti = Column(String(100), unique=True, nullable=False, index=True)

    latitude = Column(String(30), nullable=False)
    longitude = Column(String(30), nullable=False)
    precisao_gps = Column(String(30), nullable=False)

    ultima_atualizacao = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )

    ativa = Column(Boolean, default=True, nullable=False)

    usuario = relationship("Usuario")
