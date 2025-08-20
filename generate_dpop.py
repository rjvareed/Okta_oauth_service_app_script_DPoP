import json, time, uuid, jwt, sys
from pathlib import Path
from jwt.algorithms import RSAAlgorithm

cfg = json.loads(Path("okta.json").read_text())
OKTA_DOMAIN = cfg["okta_domain"].rstrip("/")
CLIENT_ID = cfg["client_id"]
JWK_PATH = cfg.get("jwk_path", "private.jwk")

token_url = f"{OKTA_DOMAIN}/oauth2/v1/token"

jwk_text = Path(JWK_PATH).read_text()
jwk = json.loads(jwk_text)

key_obj = RSAAlgorithm.from_jwk(jwk_text)

now = int(time.time())

claims = {
    "iat": now
}
for i in range (1,len(sys.argv),2):
    claims[sys.argv[i]]=sys.argv[i+1]

headers = {
    "typ":"dpop+jwt",
    "alg":"RS256",
    "jwk": {
        "kty":jwk.get("kty"),
        "e":jwk.get("e"),
        "use":"sig",
        "kid":jwk.get("kid"),
        "alg":"RS256",
        "n":jwk.get("n")
    }
}

print(jwt.encode(claims, key_obj, algorithm="RS256", headers=headers))
