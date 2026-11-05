
import getpass
import sys

from app.database import SessionLocal
from app.models import Usuario
from app.security.auth import gerar_hash_senha


def criar_administrador():

    print("\n=== CRIAR ADMINISTRADOR ===\n")

    nome = input("Nome do administrador: ").strip()
    usuario = input("Nome de usuário para login: ").strip()

    if not nome or not usuario:
        print("Nome e usuário são obrigatórios.")
        return

    banco = SessionLocal()

    try:
        existente = banco.query(Usuario).filter(
            Usuario.usuario == usuario
        ).first()

        if existente:
            print("Este nome de usuário já está cadastrado.")
            return

        while True:
            senha = getpass.getpass("Digite a senha: ")
            confirmacao = getpass.getpass("Confirme a senha: ")

            if len(senha) < 12:
                print("A senha precisa ter pelo menos 12 caracteres.")
                continue

            if senha != confirmacao:
                print("As senhas não coincidem. Tente novamente.")
                continue

            break

        administrador = Usuario(
            nome=nome,
            usuario=usuario,
            senha_hash=gerar_hash_senha(senha),
            perfil="ADMIN",
            ativo=True
        )

        banco.add(administrador)
        banco.commit()

        print("\nAdministrador cadastrado com sucesso!")
        print(f"Nome: {nome}")
        print(f"Usuário: {usuario}")
        print("Perfil: ADMIN")
        print("Senha protegida com Argon2.")

    except Exception as erro:
        banco.rollback()
        print(f"Erro ao cadastrar administrador: {erro}")

    finally:
        banco.close()


if __name__ == "__main__":
    criar_administrador()
