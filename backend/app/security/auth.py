import os
from datetime import datetime, timedelta, timezone, time
from uuid import uuid4
from zoneinfo import ZoneInfo

import jwt
from dotenv import load_dotenv
from pwdlib import PasswordHash


# Carregar configurações do arquivo .env
load_dotenv()

# Configurações de segurança
SECRET_KEY = os.getenv("JWT_SECRET_KEY")
ALGORITHM = os.getenv("JWT_ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES = int(
    os.getenv("JWT_EXPIRE_MINUTES", "480")
)

if not SECRET_KEY:
    raise RuntimeError(
        "JWT_SECRET_KEY não configurada no arquivo .env"
    )


# Gerenciador de senhas com Argon2
password_hash = PasswordHash.recommended()


def gerar_hash_senha(senha: str) -> str:
    """Gera um hash seguro para armazenar a senha."""
    return password_hash.hash(senha)


def verificar_senha(
    senha_digitada: str,
    senha_hash: str
) -> bool:
    """Confere se a senha digitada corresponde ao hash."""
    return password_hash.verify(
        senha_digitada,
        senha_hash
    )



def criar_token_acesso(usuario_id: int) -> str:
    """Cria JWT com expiração diária às 19h30 de São Paulo."""

    fuso_sp = ZoneInfo("America/Sao_Paulo")

    agora = datetime.now(fuso_sp)

    encerramento = datetime.combine(
        agora.date(),
        time(19, 30),
        tzinfo=fuso_sp
    )

    if agora >= encerramento:
        encerramento += timedelta(days=1)

    identificador_sessao = str(uuid4())

    dados_token = {
        "sub": str(usuario_id),
        "jti": identificador_sessao,
        "iat": agora.astimezone(timezone.utc),
        "exp": encerramento.astimezone(timezone.utc)
    }

    return jwt.encode(
        dados_token,
        SECRET_KEY,
        algorithm=ALGORITHM
    )

def verificar_token(token: str) -> dict:
    """Valida o token e retorna seus dados."""

    return jwt.decode(
        token,
        SECRET_KEY,
        algorithms=[ALGORITHM]
    )
