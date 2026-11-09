from datetime import datetime, timezone, timedelta

from app.geolocalizacao import verificar_dentro_da_cerca
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from sqlalchemy.orm import Session

from app.database import SessionLocal
from app.models import Usuario, SessaoGeolocalizacao
from app.security.auth import verificar_token


bearer_scheme = HTTPBearer()


def obter_usuario_logado(
    credenciais: HTTPAuthorizationCredentials = Depends(bearer_scheme)
):
    token = credenciais.credentials

    try:
        dados = verificar_token(token)

        usuario_id = int(dados.get("sub"))
        token_jti = dados.get("jti")

        if not token_jti:
            raise ValueError("Token sem identificador de sessão.")

    except Exception:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token inválido ou expirado.",
            headers={"WWW-Authenticate": "Bearer"}
        )

    banco = SessionLocal()

    try:
        usuario = banco.query(Usuario).filter(
            Usuario.id == usuario_id
        ).first()

        if not usuario or not usuario.ativo:
            raise HTTPException(
                status_code=401,
                detail="Usuário inexistente ou desativado."
            )

        sessao = banco.query(SessaoGeolocalizacao).filter(
            SessaoGeolocalizacao.token_jti == token_jti,
            SessaoGeolocalizacao.usuario_id == usuario_id,
            SessaoGeolocalizacao.ativa == True
        ).first()

        if not sessao:
            raise HTTPException(
                status_code=401,
                detail="Sessão encerrada. Faça login novamente."
            )

        agora = datetime.now(timezone.utc)
        ultima_atualizacao = sessao.ultima_atualizacao

        if ultima_atualizacao.tzinfo is None:
            ultima_atualizacao = ultima_atualizacao.replace(
                tzinfo=timezone.utc
            )

        if agora - ultima_atualizacao > timedelta(seconds=90):
            sessao.ativa = False
            banco.commit()

            raise HTTPException(
                status_code=401,
                detail="Localização não atualizada. Sessão encerrada. Faça login novamente."
            )

        try:
            precisao = float(sessao.precisao_gps)

            dentro_da_cerca = verificar_dentro_da_cerca(
                float(sessao.latitude),
                float(sessao.longitude)
            )

        except (TypeError, ValueError):
            precisao = 1001
            dentro_da_cerca = False

        if precisao > 50 or not dentro_da_cerca:
            sessao.ativa = False
            banco.commit()

            raise HTTPException(
                status_code=403,
                detail="Localização inválida. Sessão encerrada."
            )

        return {
            "id": usuario.id,
            "nome": usuario.nome,
            "usuario": usuario.usuario,
            "perfil": usuario.perfil
        }

    finally:
        banco.close()

def obter_sessao_geografica_ativa(
    credenciais: HTTPAuthorizationCredentials = Depends(bearer_scheme)
):
    token = credenciais.credentials

    try:
        dados = verificar_token(token)

        usuario_id = int(dados.get("sub"))
        token_jti = dados.get("jti")

        if not token_jti:
            raise ValueError("Token sem identificador de sessão.")

    except Exception:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token inválido ou expirado.",
            headers={"WWW-Authenticate": "Bearer"}
        )

    banco = SessionLocal()

    try:
        usuario = banco.query(Usuario).filter(
            Usuario.id == usuario_id
        ).first()

        if not usuario or not usuario.ativo:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Usuário inexistente ou desativado."
            )

        sessao = banco.query(SessaoGeolocalizacao).filter(
            SessaoGeolocalizacao.token_jti == token_jti,
            SessaoGeolocalizacao.usuario_id == usuario_id,
            SessaoGeolocalizacao.ativa == True
        ).first()

        if not sessao:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Sessão geográfica encerrada ou inexistente."
            )

        return {
            "id": usuario.id,
            "nome": usuario.nome,
            "usuario": usuario.usuario,
            "perfil": usuario.perfil,
            "token_jti": token_jti
        }

    finally:
        banco.close()

def exigir_admin(
    usuario: dict = Depends(obter_usuario_logado)
):
    if usuario["perfil"] != "ADMIN":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Acesso permitido somente para administradores."
        )

    return usuario

def exigir_funcionario(
    usuario: dict = Depends(obter_usuario_logado)
):
    perfis_permitidos = ["ADMIN", "FUNCIONARIO"]

    if usuario["perfil"] not in perfis_permitidos:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não possui permissão para acessar esta funcionalidade."
        )

    return usuario