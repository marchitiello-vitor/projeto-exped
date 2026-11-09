from io import BytesIO

import barcode
from barcode.writer import ImageWriter

from fastapi.responses import StreamingResponse

from fastapi.responses import PlainTextResponse

from decimal import Decimal
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from sqlalchemy import func

from app.database import SessionLocal
from app.models import (RemessaTerceirizacao, 
                        ItemRemessa, 
                        RetornoTerceirizacao,
                        ItemRetorno
)

from app.security.dependencies import exigir_funcionario


router = APIRouter(
    prefix="/terceirizacao",
    tags=["Terceirização"]
)


# Conexão com o banco
def obter_banco():
    banco = SessionLocal()
    try:
        yield banco
    finally:
        banco.close()


# Dados de cada material enviado
class ItemRemessaEntrada(BaseModel):
    material: str = Field(min_length=1, max_length=200)
    peso_enviado: Decimal = Field(
        gt=0,
        max_digits=12,
        decimal_places=3
    )


# Dados da remessa
class RemessaEntrada(BaseModel):
    servico: str = Field(min_length=1, max_length=100)

    responsavel_servico: str = Field(
        min_length=1,
        max_length=150
    )

    observacao: str | None = Field(
        default=None,
        max_length=500
    )

    itens: list[ItemRemessaEntrada] = Field(min_length=1)

class ItemRetornoEntrada(BaseModel):
    item_remessa_id: int = Field(gt=0)

    peso_recebido: Decimal = Field(
        gt=0,
        max_digits=12,
        decimal_places=3
    )


class RetornoEntrada(BaseModel):
    observacao: str | None = Field(
        default=None,
        max_length=500
    )

    itens: list[ItemRetornoEntrada] = Field(min_length=1)

# Registrar uma nova remessa
@router.post("/remessas")
def cadastrar_remessa(
    dados: RemessaEntrada,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):

    # Validar os textos
    if not dados.servico.strip():
        raise HTTPException(
            status_code=422,
            detail="Informe o serviço contratado."
        )

    if not dados.responsavel_servico.strip():
        raise HTTPException(
            status_code=422,
            detail="Informe o responsável pelo serviço."
        )

    for item in dados.itens:
        if not item.material.strip():
            raise HTTPException(
                status_code=422,
                detail="Todos os materiais precisam ter uma descrição."
            )

    # Gerar código único para a remessa
    codigo = f"TER-{uuid4().hex[:12].upper()}"

    # Criar a remessa
    remessa = RemessaTerceirizacao(
        codigo_barras=codigo,
        servico=dados.servico.strip(),
        responsavel_servico=dados.responsavel_servico.strip(),
        usuario_saida_id=usuario["id"],
        observacao=dados.observacao
    )

    try:
        banco.add(remessa)
        banco.flush()

        # Cadastrar todos os materiais da mesma remessa
        for item in dados.itens:
            novo_item = ItemRemessa(
                remessa_id=remessa.id,
                material=item.material.strip(),
                peso_enviado=item.peso_enviado
            )

            banco.add(novo_item)

        banco.commit()
        banco.refresh(remessa)

        return {
            "mensagem": "Remessa cadastrada com sucesso.",
            "remessa_id": remessa.id,
            "codigo_barras": remessa.codigo_barras,
            "servico": remessa.servico,
            "responsavel_servico": remessa.responsavel_servico,
            "responsavel_doca": usuario["nome"],
            "status": remessa.status,
            "itens": [
                {
                    "material": item.material,
                    "peso_enviado": str(item.peso_enviado)
                }
                for item in remessa.itens
            ]
        }

    except Exception:
        banco.rollback()

        raise HTTPException(
            status_code=400,
            detail="Não foi possível cadastrar a remessa."
        )


@router.get("/remessas/{codigo_barras}")
def consultar_remessa(
    codigo_barras: str,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    # Buscar a remessa
    remessa = banco.query(RemessaTerceirizacao).filter(
        RemessaTerceirizacao.codigo_barras == codigo_barras
    ).first()

    if not remessa:
        raise HTTPException(
            status_code=404,
            detail="Remessa não encontrada."
        )

    itens_resposta = []
    peso_total_enviado = Decimal("0")
    peso_total_recebido = Decimal("0")

    # Consultar cada material
    for item in remessa.itens:

        recebido = banco.query(
            func.coalesce(
                func.sum(ItemRetorno.peso_recebido),
                0
            )
        ).filter(
            ItemRetorno.item_remessa_id == item.id
        ).scalar()

        recebido = Decimal(str(recebido))
        enviado = Decimal(str(item.peso_enviado))
        pendente = enviado - recebido

        peso_total_enviado += enviado
        peso_total_recebido += recebido

        itens_resposta.append({
            "item_remessa_id": item.id,
            "material": item.material,
            "peso_enviado": str(enviado),
            "peso_recebido": str(recebido),
            "peso_pendente": str(pendente)
        })

    # Consultar o histórico de recebimentos
    historico = []

    for retorno in sorted(
        remessa.retornos,
        key=lambda r: r.recebido_em
    ):
        historico.append({
            "retorno_id": retorno.id,
            "recebido_em": retorno.recebido_em,
            "responsavel_recebimento": (
                retorno.usuario_recebimento.nome
            ),
            "observacao": retorno.observacao,
            "itens": [
                {
                    "material": item_retorno.item_remessa.material,
                    "peso_recebido": str(
                        item_retorno.peso_recebido
                    )
                }
                for item_retorno in retorno.itens
            ]
        })

    return {
        "remessa_id": remessa.id,
        "codigo_barras": remessa.codigo_barras,
        "servico": remessa.servico,
        "responsavel_servico": remessa.responsavel_servico,
        "responsavel_saida": remessa.usuario_saida.nome,
        "saida_em": remessa.saida_em,
        "status": remessa.status,
        "peso_total_enviado": str(peso_total_enviado),
        "peso_total_recebido": str(peso_total_recebido),
        "peso_total_pendente": str(
            peso_total_enviado - peso_total_recebido
        ),
        "itens": itens_resposta,
        "historico_retornos": historico
    }

@router.post("/remessas/{codigo_barras}/retornos")
def registrar_retorno(
    codigo_barras: str,
    dados: RetornoEntrada,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    try:
        # Localizar a remessa e bloquear sua alteração concorrente.
        remessa = banco.query(RemessaTerceirizacao).filter(
            RemessaTerceirizacao.codigo_barras == codigo_barras
        ).with_for_update().first()

        if not remessa:
            raise HTTPException(
                status_code=404,
                detail="Remessa não encontrada."
            )

        if remessa.status == "CONCLUIDA":
            raise HTTPException(
                status_code=409,
                detail="Esta remessa já foi concluída."
            )

        # Impedir que o mesmo material seja repetido na requisição.
        ids_itens = [
            item.item_remessa_id for item in dados.itens
        ]

        if len(ids_itens) != len(set(ids_itens)):
            raise HTTPException(
                status_code=422,
                detail="Não repita o mesmo material no retorno."
            )

        # Criar o registro individual deste recebimento.
        retorno = RetornoTerceirizacao(
            remessa_id=remessa.id,
            usuario_recebimento_id=usuario["id"],
            observacao=dados.observacao
        )

        banco.add(retorno)
        banco.flush()

        # Registrar cada material recebido.
        for item_dados in dados.itens:

            item_remessa = banco.query(ItemRemessa).filter(
                ItemRemessa.id == item_dados.item_remessa_id,
                ItemRemessa.remessa_id == remessa.id
            ).with_for_update().first()

            if not item_remessa:
                raise HTTPException(
                    status_code=404,
                    detail=(
                        f"Material {item_dados.item_remessa_id} "
                        "não pertence a esta remessa."
                    )
                )

            # Somar os retornos anteriores.
            peso_anterior = banco.query(
                func.coalesce(
                    func.sum(ItemRetorno.peso_recebido),
                    0
                )
            ).filter(
                ItemRetorno.item_remessa_id == item_remessa.id
            ).scalar()

            peso_anterior = Decimal(str(peso_anterior))
            peso_enviado = Decimal(str(item_remessa.peso_enviado))
            peso_novo = Decimal(str(item_dados.peso_recebido))

            if peso_anterior + peso_novo > peso_enviado:
                raise HTTPException(
                    status_code=409,
                    detail=(
                        f"Peso recebido ultrapassa o enviado "
                        f"para o material: {item_remessa.material}. "
                        f"Saldo disponível: "
                        f"{peso_enviado - peso_anterior} kg."
                    )
                )

            novo_item = ItemRetorno(
                retorno_id=retorno.id,
                item_remessa_id=item_remessa.id,
                peso_recebido=peso_novo
            )

            banco.add(novo_item)

        banco.flush()

        # Calcular o peso recebido de todos os materiais.
        total_enviado = banco.query(
            func.coalesce(func.sum(ItemRemessa.peso_enviado), 0)
        ).filter(
            ItemRemessa.remessa_id == remessa.id
        ).scalar()

        total_recebido = banco.query(
            func.coalesce(func.sum(ItemRetorno.peso_recebido), 0)
        ).join(
            ItemRemessa,
            ItemRetorno.item_remessa_id == ItemRemessa.id
        ).filter(
            ItemRemessa.remessa_id == remessa.id
        ).scalar()

        total_enviado = Decimal(str(total_enviado))
        total_recebido = Decimal(str(total_recebido))

        if total_recebido == 0:
            remessa.status = "AGUARDANDO_RETORNO"

        elif total_recebido < total_enviado:
            remessa.status = "RETORNO_PARCIAL"

        else:
            remessa.status = "CONCLUIDA"

        banco.commit()
        banco.refresh(retorno)
        banco.refresh(remessa)

        return {
            "mensagem": "Retorno registrado com sucesso.",
            "codigo_barras": remessa.codigo_barras,
            "retorno_id": retorno.id,
            "responsavel_recebimento": usuario["nome"],
            "status": remessa.status,
            "peso_total_enviado": str(total_enviado),
            "peso_total_recebido": str(total_recebido),
            "peso_total_pendente": str(
                total_enviado - total_recebido
            )
        }

    except HTTPException:
        banco.rollback()
        raise

    except Exception:
        banco.rollback()
        raise HTTPException(
            status_code=400,
            detail="Não foi possível registrar o retorno."
        )

@router.get("/remessas/{codigo_barras}/codigo-barras")
def gerar_codigo_barras(
    codigo_barras: str,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    # Verificar se a remessa existe
    remessa = banco.query(RemessaTerceirizacao).filter(
        RemessaTerceirizacao.codigo_barras == codigo_barras
    ).first()

    if not remessa:
        raise HTTPException(
            status_code=404,
            detail="Remessa não encontrada."
        )

    # Gerar Code 128
    classe_codigo = barcode.get_barcode_class("code128")

    codigo = classe_codigo(
        remessa.codigo_barras,
        writer=ImageWriter()
    )

    # Criar imagem PNG em memória
    arquivo = BytesIO()

    codigo.write(
        arquivo,
        options={
            "module_width": 0.4,
            "module_height": 20,
            "quiet_zone": 3,
            "font_size": 10,
            "text_distance": 5
        }
    )

    arquivo.seek(0)

    return StreamingResponse(
        arquivo,
        media_type="image/png",
        headers={
            "Content-Disposition": (
                f'inline; filename="{remessa.codigo_barras}.png"'
            )
        }
    )

@router.get(
    "/remessas/{codigo_barras}/etiqueta",
    response_class=PlainTextResponse
)
def gerar_etiqueta_remessa(
    codigo_barras: str,
    banco: Session = Depends(obter_banco),
    usuario: dict = Depends(exigir_funcionario)
):
    remessa = banco.query(RemessaTerceirizacao).filter(
        RemessaTerceirizacao.codigo_barras == codigo_barras
    ).first()

    if not remessa:
        raise HTTPException(
            status_code=404,
            detail="Remessa não encontrada."
        )

    # Dados da etiqueta
    identificador = remessa.codigo_barras
    responsavel = remessa.responsavel_servico
    data_emissao = remessa.saida_em.strftime("%d/%m/%Y %H:%M")

    # ZPL da etiqueta
    zpl = [
        "^XA",
        "^CI28",
        "^MTT",
        "^PW800",
        "^LL400",
        "^LH0,0",

        # Título
        "^FO30,20^A0N,35,35^FDTerceirização^FS",

        # Código de barras Code 128
        "^FO30,75^BY3,2,100",
        f"^BCN,100,Y,N,N^FD{identificador}^FS",

        # Responsável
        "^FO30,220^A0N,28,28",
        f"^FDResponsavel: {responsavel}^FS",

        # Data de emissão
        "^FO30,270^A0N,25,25",
        f"^FDEmissao: {data_emissao}^FS",

        "^XZ"
    ]

    return PlainTextResponse(
        "\n".join(zpl),
        media_type="text/plain"
    )