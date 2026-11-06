
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from sqlalchemy.orm import Session

from app.database import SessionLocal
from app.models import Usuario
from app.security.auth import verificar_token


bearer_scheme = HTTPBearer()


def obter_usuario_logado(
    credenciais: HTTPAuthorizationCredentials = Depends(bearer_scheme)
):
    token = credenciais.credentials

    try:
        dados = verificar_token(token)

        usuario_id = int(dados.get("sub"))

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
                detail="Usuário inexistente ou desativado.",
                headers={"WWW-Authenticate": "Bearer"}
            )

        # Retornamos os dados necessários, sem manter a sessão aberta
        resultado = {
            "id": usuario.id,
            "nome": usuario.nome,
            "usuario": usuario.usuario,
            "perfil": usuario.perfil
        }

        return resultado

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