from datetime import datetime, timezone, time
from zoneinfo import ZoneInfo

import jwt

from fastapi import Depends
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from app.database import SessionLocal
from app.models import Usuario, SessaoGeolocalizacao
from app.security.dependencies import (
    obter_usuario_logado,
    obter_sessao_geografica_ativa
)
from app.security.auth import (
    verificar_senha,
    criar_token_acesso,
    verificar_token
)
from app.geolocalizacao import verificar_dentro_da_cerca

router = APIRouter(
    prefix="/auth",
    tags=["Autenticação"]
)


class LoginEntrada(BaseModel):
    usuario: str = Field(min_length=1, max_length=50)
    senha: str = Field(min_length=1, max_length=128)
    latitude: float
    longitude: float
    precisao_gps: float = Field(gt=0, le=1000)

class LocalizacaoEntrada(BaseModel):
    latitude: float
    longitude: float
    precisao_gps: float = Field(gt=0, le=1000)


@router.post("/login")
def realizar_login(dados: LoginEntrada):

    banco = SessionLocal()

    try:

        agora_sp = datetime.now(ZoneInfo("America/Sao_Paulo"))

        if (agora_sp.hour, agora_sp.minute) >= (19, 30):
            raise HTTPException(
                status_code=403,
                detail="O horário de acesso foi encerrado. Faça login no próximo dia de trabalho."
            )

        funcionario = banco.query(Usuario).filter(
            Usuario.usuario == dados.usuario.strip()
        ).first()

        if not funcionario:
            raise HTTPException(
                status_code=401,
                detail="Usuário ou senha inválidos."
            )

        if not funcionario.ativo:
            raise HTTPException(
                status_code=403,
                detail="Usuário desativado. Procure o administrador."
            )

        senha_correta = verificar_senha(
            dados.senha,
            funcionario.senha_hash
        )

        if not senha_correta:
            raise HTTPException(
                status_code=401,
                detail="Usuário ou senha inválidos."
            )

        if not verificar_dentro_da_cerca(
            dados.latitude,
            dados.longitude
        ):
            raise HTTPException(
                status_code=403,
                detail="Acesso permitido somente dentro da área autorizada da empresa."
            )

        if dados.precisao_gps > 50:
            raise HTTPException(
                status_code=403,
                detail="Localização imprecisa. Ative o GPS e tente novamente."
            )

        token = criar_token_acesso(funcionario.id)

        dados_token = verificar_token(token)

        sessao = SessaoGeolocalizacao(
            usuario_id=funcionario.id,
            token_jti=dados_token["jti"],
            latitude=str(dados.latitude),
            longitude=str(dados.longitude),
            precisao_gps=str(dados.precisao_gps),
            ultima_atualizacao=datetime.now(timezone.utc),
            ativa=True
        )

        banco.add(sessao)
        banco.commit()

        return {
            "access_token": token,
            "token_type": "bearer",
            "usuario": {
                "id": funcionario.id,
                "nome": funcionario.nome,
                "usuario": funcionario.usuario,
                "perfil": funcionario.perfil
            }
        }

    finally:
        banco.close()

@router.get("/me")
def consultar_usuario_logado(
    usuario: dict = Depends(obter_usuario_logado)
):
    return usuario

@router.post("/localizacao")
def atualizar_localizacao(
    dados: LocalizacaoEntrada,
    usuario: dict = Depends(obter_sessao_geografica_ativa)
):
    banco = SessionLocal()

    try:
        sessao = banco.query(SessaoGeolocalizacao).filter(
            SessaoGeolocalizacao.token_jti == usuario["token_jti"],
            SessaoGeolocalizacao.usuario_id == usuario["id"],
            SessaoGeolocalizacao.ativa == True
        ).first()

        if not sessao:
            raise HTTPException(
                status_code=401,
                detail="Sessão geográfica não encontrada ou encerrada."
            )

        if dados.precisao_gps > 50:
            sessao.ativa = False
            banco.commit()

            raise HTTPException(
                status_code=403,
                detail="Localização imprecisa. Sessão encerrada. Ative o GPS e faça login novamente."
            )

        if not verificar_dentro_da_cerca(
            dados.latitude,
            dados.longitude
        ):
            sessao.ativa = False
            banco.commit()

            raise HTTPException(
                status_code=403,
                detail="Você está fora da área autorizada. Sessão encerrada."
            )

        sessao.latitude = str(dados.latitude)
        sessao.longitude = str(dados.longitude)
        sessao.precisao_gps = str(dados.precisao_gps)
        sessao.ultima_atualizacao = datetime.now(timezone.utc)

        banco.commit()

        return {
            "mensagem": "Localização atualizada com sucesso.",
            "sessao_ativa": True,
            "latitude": dados.latitude,
            "longitude": dados.longitude,
            "precisao_gps": dados.precisao_gps
        }

    finally:
        banco.close()