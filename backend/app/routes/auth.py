from fastapi import Depends
from app.security.dependencies import obter_usuario_logado

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from app.database import SessionLocal
from app.models import Usuario
from app.security.auth import (
    verificar_senha,
    criar_token_acesso
)

router = APIRouter(
    prefix="/auth",
    tags=["Autenticação"]
)


class LoginEntrada(BaseModel):
    usuario: str = Field(min_length=1, max_length=50)
    senha: str = Field(min_length=1, max_length=128)


@router.post("/login")
def realizar_login(dados: LoginEntrada):

    banco = SessionLocal()

    try:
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

        token = criar_token_acesso(funcionario.id)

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