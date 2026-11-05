
import os
from datetime import datetime, timedelta, timezone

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
    """Cria um token JWT para autenticação."""

    agora = datetime.now(timezone.utc)

    expiracao = agora + timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    dados_token = {
        "sub": str(usuario_id),
        "iat": agora,
        "exp": expiracao
    }

    token = jwt.encode(
        dados_token,
        SECRET_KEY,
        algorithm=ALGORITHM
    )

    return token


def verificar_token(token: str) -> dict:
    """Valida o token e retorna seus dados."""

    return jwt.decode(
        token,
        SECRET_KEY,
        algorithms=[ALGORITHM]
    )
