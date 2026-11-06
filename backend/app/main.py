import json
from io import BytesIO
from fastapi.responses import PlainTextResponse

from app.security.dependencies import (
    obter_usuario_logado,
    exigir_admin,
    exigir_funcionario
)

from app.routes.auth import router as auth_router

import qrcode
from fastapi.responses import StreamingResponse

from fastapi import FastAPI, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from app.database import SessionLocal
from app.models import Cliente, Pedido, Volume

app = FastAPI(
    title="Sistema de Controle de Expedição",
    description="Gestão de pedidos, volumes e entregas",
    version="1.0.0"
)

app.include_router(auth_router)

# Conexão com o banco
def obter_banco():
    banco = SessionLocal()
    try:
        yield banco
    finally:
        banco.close()


# Dados para cadastrar cliente
class ClienteEntrada(BaseModel):
    nome: str
    codigo: str


# Dados para cadastrar pedido
class PedidoEntrada(BaseModel):
    codigo_op: str
    nota_fiscal: str
    cliente_id: int
    quantidade_volumes: int = Field(gt=0)


@app.get("/")
def inicio():
    return {
        "sistema": "Controle de Expedição",
        "status": "Funcionando",
        "versao": "1.0.0"
    }


@app.get("/health")
def verificar_sistema():
    return {"status": "online"}


# Cadastrar cliente
@app.post("/clientes")
def cadastrar_cliente(
    dados: ClienteEntrada,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_admin)
):
    cliente = Cliente(
        nome=dados.nome,
        codigo=dados.codigo
    )

    banco.add(cliente)

    try:
        banco.commit()
        banco.refresh(cliente)
    except Exception:
        banco.rollback()
        raise HTTPException(
            status_code=400,
            detail="Não foi possível cadastrar o cliente. Verifique se o código já existe."
        )

    return {
        "mensagem": "Cliente cadastrado com sucesso",
        "id": cliente.id,
        "nome": cliente.nome,
        "codigo": cliente.codigo
    }



# Consultar clientes
@app.get("/clientes")
def listar_clientes(banco: Session = Depends(obter_banco)):
    return banco.query(Cliente).all(),
    usuario: dict = Depends(exigir_funcionario)


# Cadastrar pedido e seus volumes
@app.post("/pedidos")
def cadastrar_pedido(
    dados: PedidoEntrada,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_admin)
):
    cliente = banco.query(Cliente).filter(
        Cliente.id == dados.cliente_id
    ).first()

    if not cliente:
        raise HTTPException(
            status_code=404,
            detail="Cliente não encontrado."
        )

    pedido = Pedido(
        codigo_op=dados.codigo_op,
        nota_fiscal=dados.nota_fiscal,
        cliente_id=dados.cliente_id,
        quantidade_volumes=dados.quantidade_volumes
    )

    banco.add(pedido)

    try:
        banco.flush()

        for numero in range(1, dados.quantidade_volumes + 1):
            volume = Volume(
                pedido_id=pedido.id,
                numero_volume=numero,
                codigo_unico=f"EXP-{pedido.id:06d}-{numero:04d}"
            )
            banco.add(volume)

        banco.commit()
        banco.refresh(pedido)

    except Exception:
        banco.rollback()
        raise HTTPException(
            status_code=400,
            detail="Não foi possível cadastrar o pedido. Verifique os dados enviados."
        )

    return {
        "mensagem": "Pedido cadastrado com sucesso",
        "pedido_id": pedido.id,
        "codigo_op": pedido.codigo_op,
        "nota_fiscal": pedido.nota_fiscal,
        "cliente": cliente.nome,
        "quantidade_volumes": pedido.quantidade_volumes,
        "codigos_volumes": [
            f"EXP-{pedido.id:06d}-{numero:04d}"
            for numero in range(1, dados.quantidade_volumes + 1)
        ]
    }


# Consultar pedidos
@app.get("/pedidos")
def listar_pedidos(
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    return banco.query(Pedido).all()


# Consultar todos os volumes de um pedido
@app.get("/pedidos/{pedido_id}/volumes")
def listar_volumes(
    pedido_id: int,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    pedido = banco.query(Pedido).filter(
        Pedido.id == pedido_id
    ).first()

    if not pedido:
        raise HTTPException(
            status_code=404,
            detail="Pedido não encontrado."
        )

    resultado = []

    for volume in pedido.volumes:
        resultado.append({
            "codigo_unico": volume.codigo_unico,
            "cliente": pedido.cliente.nome,
            "op": pedido.codigo_op,
            "nota_fiscal": pedido.nota_fiscal,
            "volume": f"{volume.numero_volume}/{pedido.quantidade_volumes}",
            "status": volume.status
        })

    return resultado


# Consultar um volume pelo código individual
@app.get("/volumes/{codigo_unico}")
def consultar_volume(
    codigo_unico: str,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    volume = banco.query(Volume).filter(
        Volume.codigo_unico == codigo_unico
    ).first()

    if not volume:
        raise HTTPException(
            status_code=404,
            detail="Volume não encontrado."
        )

    pedido = volume.pedido

    return {
        "codigo_unico": volume.codigo_unico,
        "cliente": pedido.cliente.nome,
        "op": pedido.codigo_op,
        "nota_fiscal": pedido.nota_fiscal,
        "volume": f"{volume.numero_volume}/{pedido.quantidade_volumes}",
        "status": volume.status
    }


# Gerar QR Code de um volume
@app.get("/volumes/{codigo_unico}/qrcode")
def gerar_qrcode(
    codigo_unico: str,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    volume = banco.query(Volume).filter(
        Volume.codigo_unico == codigo_unico
    ).first()

    if not volume:
        raise HTTPException(
            status_code=404,
            detail="Volume não encontrado."
        )

    pedido = volume.pedido

    # Informações que serão gravadas dentro do QR Code
    dados_qr = {
        "cliente": pedido.cliente.nome,
        "op": pedido.codigo_op,
        "nota_fiscal": pedido.nota_fiscal,
        "volume": f"{volume.numero_volume}/{pedido.quantidade_volumes}",
        "identificador": volume.codigo_unico
    }

    conteudo = json.dumps(
        dados_qr,
        ensure_ascii=False,
        separators=(",", ":")
    )

    # Criar imagem do QR Code
    qr = qrcode.QRCode(
        version=None,
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=10,
        border=4
    )

    qr.add_data(conteudo)
    qr.make(fit=True)

    imagem = qr.make_image(
        fill_color="black",
        back_color="white"
    )

    arquivo = BytesIO()
    imagem.save(arquivo, format="PNG")
    arquivo.seek(0)

    return StreamingResponse(
        arquivo,
        media_type="image/png",
        headers={
            "Content-Disposition": "inline; filename=qrcode.png"
        }
    )


# Converter texto para formato seguro no ZPL
def texto_zpl(texto):
    return "".join(
        f"_{byte:02X}"
        for byte in str(texto).encode("utf-8")
    )

# Gerar etiquetas somente com QR Codes grandes e centralizados
@app.get(
    "/pedidos/{pedido_id}/etiquetas",
    response_class=PlainTextResponse
)
def gerar_etiquetas(
    pedido_id: int,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_admin)
):
    pedido = banco.query(Pedido).filter(
        Pedido.id == pedido_id
    ).first()

    if not pedido:
        raise HTTPException(
            status_code=404,
            detail="Pedido não encontrado."
        )

    volumes = sorted(
        pedido.volumes,
        key=lambda item: item.numero_volume
    )

    etiquetas = []

    for inicio in range(0, len(volumes), 2):

        grupo = volumes[inicio:inicio + 2]

        zpl = [
            "^XA",
            "^CI28",
            "^MTT",
            "^PW800",
            "^LL400",
            "^LH0,0"
        ]

        for coluna, volume in enumerate(grupo):

            x_etiqueta = coluna * 400

            dados_qr = {
                "cliente": pedido.cliente.nome,
                "op": pedido.codigo_op,
                "nota_fiscal": pedido.nota_fiscal,
                "volume": (
                    f"{volume.numero_volume}/"
                    f"{pedido.quantidade_volumes}"
                ),
                "identificador": volume.codigo_unico
            }

            conteudo_qr = json.dumps(
                dados_qr,
                ensure_ascii=False,
                separators=(",", ":")
            )

            # Gerar matriz do QR Code
            qr = qrcode.QRCode(
                version=None,
                error_correction=qrcode.constants.ERROR_CORRECT_M,
                box_size=1,
                border=4
            )

            qr.add_data(conteudo_qr)
            qr.make(fit=True)

            matriz = qr.get_matrix()

            # Cada etiqueta possui 400 x 400 pontos
            # Reservamos 360 pontos para o QR Code
            tamanho_maximo = 360
            modulos = len(matriz)

            escala = tamanho_maximo // modulos

            if escala < 1:
                raise HTTPException(
                    status_code=400,
                    detail="QR Code muito grande para a etiqueta."
                )

            tamanho_qr = modulos * escala

            # Margem automática para centralização
            margem = (400 - tamanho_qr) // 2

            bytes_por_linha = (tamanho_qr + 7) // 8

            dados_hex = []

            # Converter matriz em imagem monocromática ZPL
            for y in range(tamanho_qr):

                linha = ""

                for x in range(tamanho_qr):

                    modulo = matriz[y // escala][x // escala]

                    linha += "1" if modulo else "0"

                linha = linha.ljust(bytes_por_linha * 8, "0")

                for inicio_byte in range(
                    0,
                    len(linha),
                    8
                ):
                    byte = linha[inicio_byte:inicio_byte + 8]

                    dados_hex.append(
                        f"{int(byte, 2):02X}"
                    )

            imagem_hex = "".join(dados_hex)

            total_bytes = bytes_por_linha * tamanho_qr

            # Posicionar imagem centralizada na etiqueta
            zpl.append(
                f"^FO{x_etiqueta + margem},{margem}"
                f"^GFA,{total_bytes},{total_bytes},"
                f"{bytes_por_linha},{imagem_hex}^FS"
            )

        zpl.append("^XZ")

        etiquetas.append("\n".join(zpl))

    return PlainTextResponse(
        "\n".join(etiquetas),
        media_type="text/plain"
    )