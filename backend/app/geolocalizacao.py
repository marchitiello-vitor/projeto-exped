
import os
from math import radians, sin, cos, sqrt, atan2

from dotenv import load_dotenv

load_dotenv()

EMPRESA_LATITUDE = float(os.getenv("EMPRESA_LATITUDE"))
EMPRESA_LONGITUDE = float(os.getenv("EMPRESA_LONGITUDE"))
CERCA_RAIO_METROS = float(os.getenv("CERCA_RAIO_METROS", "100"))


def calcular_distancia_metros(latitude: float, longitude: float) -> float:
    raio_terra = 6371000

    lat_empresa = radians(EMPRESA_LATITUDE)
    lon_empresa = radians(EMPRESA_LONGITUDE)

    lat_celular = radians(latitude)
    lon_celular = radians(longitude)

    diferenca_lat = lat_celular - lat_empresa
    diferenca_lon = lon_celular - lon_empresa

    a = (
        sin(diferenca_lat / 2) ** 2
        + cos(lat_empresa)
        * cos(lat_celular)
        * sin(diferenca_lon / 2) ** 2
    )

    c = 2 * atan2(sqrt(a), sqrt(1 - a))

    return raio_terra * c


def verificar_dentro_da_cerca(latitude: float, longitude: float) -> bool:
    distancia = calcular_distancia_metros(latitude, longitude)

    return distancia <= CERCA_RAIO_METROS
