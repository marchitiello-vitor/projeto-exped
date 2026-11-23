from datetime import datetime, timezone
from hashlib import sha256
import secrets
import re

from fastapi import APIRouter, Depends, Header, HTTPException, Response, status
from pydantic import BaseModel, Field, ConfigDict
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError
from sqlalchemy.dialects.postgresql import insert

from app.database import SessionLocal
from app.models import Veiculo, DispositivoRastreamento, HistoricoLocalizacao
from app.security.dependencies import exigir_admin

router = APIRouter(prefix="/rastreamento", tags=["Rastreamento de Frota"])

def obter_banco():
    banco = SessionLocal()
    try:
        yield banco
    finally:
        banco.close()

class VeiculoEntrada(BaseModel):
    placa: str = Field(min_length=7, max_length=10)
    codigo_interno: str = Field(min_length=1, max_length=30)
    descricao: str | None = Field(default=None, max_length=150)

class DispositivoEntrada(BaseModel):
    identificador: str = Field(min_length=1, max_length=100)

class LocalizacaoEntrada(BaseModel):
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    precisao_metros: float = Field(gt=0, le=10000)
    capturada_em: datetime
    velocidade_m_s: float | None = Field(default=None, ge=0, le=150)
    direcao_graus: float | None = Field(default=None, ge=0, lt=360)

class LoteLocalizacoesEntrada(BaseModel):
    localizacoes: list[LocalizacaoEntrada] = Field(min_length=1, max_length=500)

class VeiculoSaida(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    placa: str
    codigo_interno: str
    descricao: str | None
    ativo: bool

def _normalizar_placa(placa: str) -> str:
    return re.sub(r"[^A-Za-z0-9]", "", placa).upper()

def _hash_token(token: str) -> str:
    return sha256(token.encode("utf-8")).hexdigest()

def _validar_dispositivo(token: str | None, banco: Session):
    if not token:
        raise HTTPException(status_code=401, detail="Credencial do dispositivo ausente.")
    dispositivo = banco.query(DispositivoRastreamento).filter(
        DispositivoRastreamento.token_hash == _hash_token(token),
        DispositivoRastreamento.ativo.is_(True)
    ).first()
    if not dispositivo or not dispositivo.veiculo.ativo:
        raise HTTPException(status_code=401, detail="Dispositivo não autorizado ou desativado.")
    return dispositivo

@router.post("/veiculos", response_model=VeiculoSaida, status_code=201)
def cadastrar_veiculo(dados: VeiculoEntrada, banco: Session = Depends(obter_banco), admin: dict = Depends(exigir_admin)):
    placa = _normalizar_placa(dados.placa)
    codigo = dados.codigo_interno.strip().upper()
    if banco.query(Veiculo).filter(Veiculo.placa == placa).first():
        raise HTTPException(status_code=409, detail="Já existe um veículo cadastrado com esta placa.")
    if banco.query(Veiculo).filter(Veiculo.codigo_interno == codigo).first():
        raise HTTPException(status_code=409, detail="Já existe um veículo com este código interno.")
    veiculo = Veiculo(placa=placa, codigo_interno=codigo, descricao=dados.descricao)
    banco.add(veiculo)
    banco.commit()
    banco.refresh(veiculo)
    return veiculo

@router.get("/veiculos", response_model=list[VeiculoSaida])
def listar_veiculos(banco: Session = Depends(obter_banco), admin: dict = Depends(exigir_admin)):
    return banco.query(Veiculo).order_by(Veiculo.codigo_interno).all()

@router.patch("/veiculos/{veiculo_id}/status")
def alterar_status_veiculo(veiculo_id: int, ativo: bool, banco: Session = Depends(obter_banco), admin: dict = Depends(exigir_admin)):
    veiculo = banco.query(Veiculo).filter(Veiculo.id == veiculo_id).first()
    if not veiculo:
        raise HTTPException(status_code=404, detail="Veículo não encontrado.")
    veiculo.ativo = ativo
    if not ativo:
        banco.query(DispositivoRastreamento).filter(
            DispositivoRastreamento.veiculo_id == veiculo_id,
            DispositivoRastreamento.ativo.is_(True)
        ).update({DispositivoRastreamento.ativo: False})
    banco.commit()
    return {"mensagem": "Status do veículo atualizado.", "ativo": veiculo.ativo}

@router.post("/veiculos/{veiculo_id}/dispositivo", status_code=201)
def vincular_dispositivo(veiculo_id: int, dados: DispositivoEntrada, banco: Session = Depends(obter_banco), admin: dict = Depends(exigir_admin)):
    veiculo = banco.query(Veiculo).filter(Veiculo.id == veiculo_id).first()
    if not veiculo or not veiculo.ativo:
        raise HTTPException(status_code=404, detail="Veículo não encontrado ou inativo.")
    identificador = dados.identificador.strip()
    if banco.query(DispositivoRastreamento).filter(DispositivoRastreamento.identificador == identificador, DispositivoRastreamento.ativo.is_(True)).first():
        raise HTTPException(status_code=409, detail="Este dispositivo já está vinculado a um veículo.")
    anterior = banco.query(DispositivoRastreamento).filter(DispositivoRastreamento.veiculo_id == veiculo_id, DispositivoRastreamento.ativo.is_(True)).first()
    if anterior:
        anterior.ativo = False
    token = secrets.token_urlsafe(48)
    dispositivo = DispositivoRastreamento(veiculo_id=veiculo_id, identificador=identificador, token_hash=_hash_token(token), ativo=True)
    banco.add(dispositivo)
    banco.commit()
    banco.refresh(dispositivo)
    return {"mensagem": "Dispositivo vinculado. Guarde a credencial: ela será exibida somente agora.", "dispositivo_id": dispositivo.id, "veiculo_id": veiculo.id, "placa": veiculo.placa, "codigo_interno": veiculo.codigo_interno, "identificador": dispositivo.identificador, "device_token": token}

@router.post("/dispositivo/localizacoes", status_code=201)
def receber_localizacao(
    dados: LocalizacaoEntrada,
    response: Response,
    x_device_token: str | None = Header(default=None),
    banco: Session = Depends(obter_banco)
):
    dispositivo = _validar_dispositivo(x_device_token, banco)

    instante = dados.capturada_em

    if instante.tzinfo is None:
        raise HTTPException(
            status_code=422,
            detail="capturada_em deve incluir fuso horário."
        )

    instante_utc = instante.astimezone(timezone.utc)

    registro = HistoricoLocalizacao(
        veiculo_id=dispositivo.veiculo_id,
        dispositivo_id=dispositivo.id,
        latitude=dados.latitude,
        longitude=dados.longitude,
        precisao_metros=dados.precisao_metros,
        velocidade_m_s=dados.velocidade_m_s,
        direcao_graus=dados.direcao_graus,
        capturada_em=instante_utc
    )

    banco.add(registro)
    dispositivo.ultimo_contato_em = datetime.now(timezone.utc)

    try:
        banco.commit()

    except IntegrityError as erro:
        banco.rollback()

        nome_restricao = getattr(
            getattr(erro.orig, "diag", None),
            "constraint_name",
            None
        )

        if nome_restricao != "uq_historico_dispositivo_capturada_em":
            raise

        existente = banco.query(HistoricoLocalizacao).filter(
            HistoricoLocalizacao.dispositivo_id == dispositivo.id,
            HistoricoLocalizacao.capturada_em == instante_utc
        ).first()

        if existente is None:
            raise

        dispositivo_atual = banco.query(DispositivoRastreamento).filter(
            DispositivoRastreamento.id == dispositivo.id
        ).first()

        dispositivo_atual.ultimo_contato_em = datetime.now(timezone.utc)
        banco.commit()

        response.status_code = 200

        return {
            "mensagem": "Esta localização já foi recebida anteriormente.",
            "localizacao_id": existente.id,
            "recebida_em": existente.recebida_em
        }

    return {
        "mensagem": "Localização recebida.",
        "localizacao_id": registro.id,
        "recebida_em": registro.recebida_em
    }

@router.post("/dispositivo/localizacoes/lote", status_code=201)
def sincronizar_localizacoes(
    dados: LoteLocalizacoesEntrada,
    x_device_token: str | None = Header(default=None),
    banco: Session = Depends(obter_banco)
):
    dispositivo = _validar_dispositivo(x_device_token, banco)

    registros = []

    for item in dados.localizacoes:
        if item.capturada_em.tzinfo is None:
            raise HTTPException(
                status_code=422,
                detail="Todas as datas devem incluir fuso horário."
            )

        registros.append({
            "veiculo_id": dispositivo.veiculo_id,
            "dispositivo_id": dispositivo.id,
            "latitude": item.latitude,
            "longitude": item.longitude,
            "precisao_metros": item.precisao_metros,
            "velocidade_m_s": item.velocidade_m_s,
            "direcao_graus": item.direcao_graus,
            "capturada_em": item.capturada_em.astimezone(timezone.utc)
        })

    if not registros:
        return {
            "mensagem": "Nenhuma localização enviada.",
            "quantidade_recebida": 0,
            "quantidade_duplicada": 0
        }

    comando = (
        insert(HistoricoLocalizacao)
        .values(registros)
        .on_conflict_do_nothing(
            constraint="uq_historico_dispositivo_capturada_em"
        )
        .returning(HistoricoLocalizacao.id) 
    )

    resultado = banco.execute(comando)

    quantidade_recebida = len(resultado.fetchall())
    quantidade_duplicada = len(registros) - quantidade_recebida

    dispositivo.ultimo_contato_em = datetime.now(timezone.utc)

    banco.commit()

    return {
        "mensagem": "Lote sincronizado.",
        "quantidade_recebida": quantidade_recebida,
        "quantidade_duplicada": quantidade_duplicada
    }

@router.get("/veiculos/{veiculo_id}/historico")
def consultar_historico(veiculo_id: int, inicio: datetime, fim: datetime, banco: Session = Depends(obter_banco), admin: dict = Depends(exigir_admin)):
    if inicio.tzinfo is None or fim.tzinfo is None or inicio >= fim:
        raise HTTPException(status_code=422, detail="Informe início e fim válidos, com fuso horário.")
    veiculo = banco.query(Veiculo).filter(Veiculo.id == veiculo_id).first()
    if not veiculo:
        raise HTTPException(status_code=404, detail="Veículo não encontrado.")
    pontos = banco.query(HistoricoLocalizacao).filter(HistoricoLocalizacao.veiculo_id == veiculo_id, HistoricoLocalizacao.capturada_em >= inicio, HistoricoLocalizacao.capturada_em <= fim).order_by(HistoricoLocalizacao.capturada_em.asc()).all()
    return {"veiculo_id": veiculo.id, "placa": veiculo.placa, "codigo_interno": veiculo.codigo_interno, "quantidade": len(pontos), "localizacoes": [{"latitude": float(p.latitude), "longitude": float(p.longitude), "precisao_metros": float(p.precisao_metros), "velocidade_m_s": float(p.velocidade_m_s) if p.velocidade_m_s is not None else None, "direcao_graus": float(p.direcao_graus) if p.direcao_graus is not None else None, "capturada_em": p.capturada_em, "recebida_em": p.recebida_em} for p in pontos]}

@router.get("/veiculos/{veiculo_id}/ultima-localizacao")
def consultar_ultima_localizacao(veiculo_id: int, banco: Session = Depends(obter_banco), admin: dict = Depends(exigir_admin)):
    veiculo = banco.query(Veiculo).filter(Veiculo.id == veiculo_id).first()
    if not veiculo:
        raise HTTPException(status_code=404, detail="Veículo não encontrado.")
    ponto = banco.query(HistoricoLocalizacao).filter(HistoricoLocalizacao.veiculo_id == veiculo_id).order_by(HistoricoLocalizacao.capturada_em.desc()).first()
    if not ponto:
        return {"veiculo_id": veiculo.id, "placa": veiculo.placa, "codigo_interno": veiculo.codigo_interno, "localizacao": None}
    return {"veiculo_id": veiculo.id, "placa": veiculo.placa, "codigo_interno": veiculo.codigo_interno, "localizacao": {"latitude": float(ponto.latitude), "longitude": float(ponto.longitude), "precisao_metros": float(ponto.precisao_metros), "capturada_em": ponto.capturada_em, "recebida_em": ponto.recebida_em}}
