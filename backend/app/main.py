import json
from io import BytesIO
from fastapi.responses import PlainTextResponse

import asyncio
from contextlib import asynccontextmanager
from datetime import datetime
from zoneinfo import ZoneInfo

from sqlalchemy import update

from app.models import (
    Cliente,
    Pedido,
    Volume,
    LeituraVolume,
    Usuario,
    SessaoGeolocalizacao
)

from app.security.dependencies import (
    obter_usuario_logado,
    exigir_admin,
    exigir_funcionario
)

from app.routes.auth import router as auth_router
from app.routes.terceirizacao import router as terceirizacao_router
from app.routes.rastreamento import router as rastreamento_router

import qrcode
from fastapi.responses import StreamingResponse

from fastapi import FastAPI, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session
from sqlalchemy import func, or_

from app.database import SessionLocal
from app.models import Cliente, Pedido, Volume

import logging

logger = logging.getLogger(__name__)


async def encerrar_sessoes_apos_horario():
    fuso_sp = ZoneInfo("America/Sao_Paulo")
    ultimo_encerramento = None

    while True:
        agora = datetime.now(fuso_sp)

        if (
            (agora.hour, agora.minute) >= (19, 30)
            and ultimo_encerramento != agora.date()
        ):
            banco = SessionLocal()

            try:
                banco.execute(
                    update(SessaoGeolocalizacao)
                    .where(SessaoGeolocalizacao.ativa.is_(True))
                    .values(ativa=False)
                )

                banco.commit()

                ultimo_encerramento = agora.date()

                logger.info(
                    "Sessões geográficas encerradas automaticamente às 19h30."
                )

            except Exception:
                banco.rollback()
                logger.exception(
                    "Erro ao encerrar sessões geográficas automaticamente."
                )

            finally:
                banco.close()

        await asyncio.sleep(30)

@asynccontextmanager
async def lifespan(app: FastAPI):
    tarefa = asyncio.create_task(
        encerrar_sessoes_apos_horario()
    )

    try:
        yield
    finally:
        tarefa.cancel()

        try:
            await tarefa
        except asyncio.CancelledError:
            pass

app = FastAPI(
    title="Sistema de Controle de Expedição",
    description="Gestão de pedidos, volumes e entregas",
    version="0.5.1",
    lifespan=lifespan
)

app.include_router(auth_router)
app.include_router(terceirizacao_router)
app.include_router(rastreamento_router)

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
def listar_clientes(
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    return banco.query(Cliente).all()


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

# Consultar pedidos com progresso da conferência
@app.get("/pedidos/conferencia")
def consultar_pedidos_conferencia(
    busca: str | None = None,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    consulta = (
        banco.query(
            Pedido,
            Cliente.nome,
            func.count(LeituraVolume.id).label("total_conferidos")
        )
        .join(Cliente, Pedido.cliente_id == Cliente.id)
        .outerjoin(Volume, Volume.pedido_id == Pedido.id)
        .outerjoin(
            LeituraVolume,
            LeituraVolume.volume_id == Volume.id
        )
        .group_by(Pedido.id, Cliente.id)
    )

    # Pesquisa por OP, nota fiscal ou cliente
    if busca and busca.strip():
        termo = f"%{busca.strip()}%"

        consulta = consulta.filter(
            or_(
                Pedido.codigo_op.ilike(termo),
                Pedido.nota_fiscal.ilike(termo),
                Cliente.nome.ilike(termo)
            )
        )

    resultados = consulta.order_by(
        Pedido.criado_em.desc()
    ).all()

    pedidos = []

    for pedido, nome_cliente, total_conferidos in resultados:

        total_volumes = pedido.quantidade_volumes

        pendentes = max(
            total_volumes - total_conferidos,
            0
        )

        if total_conferidos == total_volumes:
            situacao = "CONFERENCIA_COMPLETA"
        elif total_conferidos > 0:
            situacao = "EM_CONFERENCIA"
        else:
            situacao = "AGUARDANDO"

        pedidos.append({
            "pedido_id": pedido.id,
            "op": pedido.codigo_op,
            "nota_fiscal": pedido.nota_fiscal,
            "cliente": nome_cliente,
            "total_volumes": total_volumes,
            "volumes_conferidos": total_conferidos,
            "volumes_pendentes": pendentes,
            "situacao_conferencia": situacao
        })

    return pedidos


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

    
# Dados recebidos na leitura do QR Code
class LeituraEntrada(BaseModel):
    codigo_unico: str = Field(min_length=1, max_length=100)
    pedido_id: int | None = None


# Registrar leitura de um volume
@app.post("/volumes/ler")
def registrar_leitura(
    dados: LeituraEntrada,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    
    # Localizar o volume
    volume = banco.query(Volume).filter(
        Volume.codigo_unico == dados.codigo_unico
    ).first()

    if not volume:
        raise HTTPException(
            status_code=404,
            detail="Volume não encontrado."
        )

    # Validar pedido selecionado, quando informado
    if dados.pedido_id is not None:

        pedido_selecionado = banco.query(Pedido).filter(
            Pedido.id == dados.pedido_id
        ).first()

        if not pedido_selecionado:
            raise HTTPException(
                status_code=404,
                detail="Pedido selecionado não encontrado."
            )

        if volume.pedido_id != pedido_selecionado.id:
            raise HTTPException(
                status_code=409,
                detail="Este volume não pertence ao pedido selecionado."
            )


    # Verificar se já existe uma leitura
    leitura_existente = banco.query(LeituraVolume).filter(
        LeituraVolume.volume_id == volume.id
    ).first()

    if leitura_existente:
        raise HTTPException(
            status_code=409,
            detail="Este volume já foi conferido."
        )

    # Registrar a leitura
    leitura = LeituraVolume(
        volume_id=volume.id,
        usuario_id=usuario["id"]
    )

    try:
        banco.add(leitura)

        # Atualizar situação do volume
        volume.status = "CONFERIDO"

        banco.commit()
        banco.refresh(leitura)

    except Exception:
        banco.rollback()

        raise HTTPException(
            status_code=409,
            detail="Não foi possível registrar a leitura. Verifique se o volume já foi conferido."
        )

    pedido = volume.pedido

    # Contabilizar volumes conferidos
    total_conferidos = banco.query(LeituraVolume).filter(
        LeituraVolume.volume.has(
            Volume.pedido_id == pedido.id
        )
    ).count()

    return {
        "mensagem": "Volume conferido com sucesso!",
        "funcionario": usuario["nome"],
        "codigo_unico": volume.codigo_unico,
        "cliente": pedido.cliente.nome,
        "op": pedido.codigo_op,
        "nota_fiscal": pedido.nota_fiscal,
        "volume": f"{volume.numero_volume}/{pedido.quantidade_volumes}",
        "total_conferidos": total_conferidos,
        "total_volumes": pedido.quantidade_volumes,
        "status": volume.status
    }


# Consultar detalhamento da conferência de um pedido
@app.get("/pedidos/{pedido_id}/conferencia")
def detalhar_conferencia(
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

    registros = (
        banco.query(Volume, LeituraVolume, Usuario)
        .outerjoin(
            LeituraVolume,
            LeituraVolume.volume_id == Volume.id
        )
        .outerjoin(
            Usuario,
            Usuario.id == LeituraVolume.usuario_id
        )
        .filter(Volume.pedido_id == pedido_id)
        .order_by(Volume.numero_volume)
        .all()
    )

    volumes = []

    for volume, leitura, funcionario in registros:

        volumes.append({
            "codigo_unico": volume.codigo_unico,
            "numero_volume": volume.numero_volume,
            "total_volumes": pedido.quantidade_volumes,
            "status": (
                "CONFERIDO"
                if leitura
                else "AGUARDANDO"
            ),
            "funcionario": (
                funcionario.nome
                if funcionario
                else None
            ),
            "lido_em": (
                leitura.lido_em.isoformat()
                if leitura and leitura.lido_em
                else None
            )
        })

    total_conferidos = sum(
        1 for item in volumes
        if item["status"] == "CONFERIDO"
    )

    return {
        "pedido_id": pedido.id,
        "op": pedido.codigo_op,
        "nota_fiscal": pedido.nota_fiscal,
        "cliente": pedido.cliente.nome,
        "total_volumes": pedido.quantidade_volumes,
        "volumes_conferidos": total_conferidos,
        "volumes_pendentes": (
            pedido.quantidade_volumes - total_conferidos
        ),
        "volumes": volumes
    }
