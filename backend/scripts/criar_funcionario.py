
from getpass import getpass

from app.database import SessionLocal
from app.models import Usuario
from app.security.auth import gerar_hash_senha


def criar_funcionario():
    banco = SessionLocal()

    try:
        print("\n=== CADASTRO DE FUNCIONÁRIO DA DOCA ===\n")

        nome = input("Nome do funcionário: ").strip()
        usuario = input("Nome de login: ").strip()

        if not nome or not usuario:
            print("\nNome e login são obrigatórios.")
            return

        existente = banco.query(Usuario).filter(
            Usuario.usuario == usuario
        ).first()

        if existente:
            print("\nEste nome de login já está cadastrado.")
            return

        senha = getpass("Digite a senha: ")
        confirmacao = getpass("Confirme a senha: ")

        if len(senha) < 12:
            print("\nA senha deve ter pelo menos 12 caracteres.")
            return

        if senha != confirmacao:
            print("\nAs senhas não coincidem.")
            return

        funcionario = Usuario(
            nome=nome,
            usuario=usuario,
            senha_hash=gerar_hash_senha(senha),
            perfil="FUNCIONARIO",
            ativo=True
        )

        banco.add(funcionario)
        banco.commit()
        banco.refresh(funcionario)

        print("\nFuncionário cadastrado com sucesso!")
        print(f"ID: {funcionario.id}")
        print(f"Nome: {funcionario.nome}")
        print(f"Login: {funcionario.usuario}")
        print(f"Perfil: {funcionario.perfil}")

    except Exception as erro:
        banco.rollback()
        print(f"\nErro ao cadastrar funcionário: {erro}")

    finally:
        banco.close()


if __name__ == "__main__":
    criar_funcionario()
