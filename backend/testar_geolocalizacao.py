
from app.geolocalizacao import (
    EMPRESA_LATITUDE,
    EMPRESA_LONGITUDE,
    verificar_dentro_da_cerca,
    calcular_distancia_metros
)

# Teste 1: exatamente na empresa
latitude = EMPRESA_LATITUDE
longitude = EMPRESA_LONGITUDE

print("TESTE 1 - NA EMPRESA")
print("Distância:", calcular_distancia_metros(latitude, longitude))
print("Permitido:", verificar_dentro_da_cerca(latitude, longitude))


# Teste 2: aproximadamente 50 metros ao norte
latitude = EMPRESA_LATITUDE + 0.00045
longitude = EMPRESA_LONGITUDE

print("\nTESTE 2 - DENTRO DA CERCA")
print("Distância:", calcular_distancia_metros(latitude, longitude))
print("Permitido:", verificar_dentro_da_cerca(latitude, longitude))


# Teste 3: aproximadamente 200 metros ao norte
latitude = EMPRESA_LATITUDE + 0.0018
longitude = EMPRESA_LONGITUDE

print("\nTESTE 3 - FORA DA CERCA")
print("Distância:", calcular_distancia_metros(latitude, longitude))
print("Permitido:", verificar_dentro_da_cerca(latitude, longitude))
