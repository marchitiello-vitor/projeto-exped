
import getpass

from app.database import SessionLocal
from app.models import Usuario
from app.security.auth import gerar_hash_senha


def redefinir_senha():

    print("\n=== REDEFINIR SENHA DO ADMINISTRADOR ===\n")

    usuario = input("Usuário do administrador: ").strip()

    banco = SessionLocal()

    try:
        administrador = banco.query(Usuario).filter(
            Usuario.usuario == usuario,
            Usuario.perfil == "ADMIN"
        ).first()

        if not administrador:
            print("Administrador não encontrado.")
            return

        while True:
            senha = getpass.getpass("Nova senha: ")
            confirmacao = getpass.getpass("Confirme a nova senha: ")

            if len(senha) < 12:
                print("A senha precisa ter pelo menos 12 caracteres.")
                continue

            if senha != confirmacao:
                print("As senhas não coincidem.")
                continue

            break

        administrador.senha_hash = gerar_hash_senha(senha)

        banco.commit()

        print("\nSenha redefinida com sucesso!")
        print(f"Administrador: {administrador.nome}")
        print(f"Usuário: {administrador.usuario}")

    except Exception as erro:
        banco.rollback()
        print(f"Erro: {erro}")

    finally:
        banco.close()


if __name__ == "__main__":
    redefinir_senha()
