# Purpose

This is a continuation of [this](https://github.com/rjvareed/Okta_oauth_service_app_script) project, but it implements DPoP

Based on this guide: https://developer.okta.com/docs/guides/dpop/oktaresourceserver/main/

I've been instructed to implement an Okta app that makes API calls, instead of just using an entire org API token. This is better because it is not tied to a single user. Also allows more security since the token is bound to OAuth scopes (here it will only be able to read apps through `okta.apps.read`). Essentially the script will do the equivalent of the following curl request
`curl -X GET "https://{YourOktaDomain}/api/v1/apps/" --header "Accept: application/json" --header "Content-Type: application/json" --header "Authorization: SSWS {YourApiToken}"` but through an OAuth client credentials grant

This script is meant to be as minimalist as possible and is based on the following guide: https://developer.okta.com/docs/guides/implement-oauth-for-okta-serviceapp/main/

It sets up an app to handle the client credentials flow but with Okta as the resource server
This script only works on Linux (for now). Requires `python3-jwt` package (`sudo apt install python3-jwt`). Also make sure you have curl and python `sudo apt install curl` `sudo apt install python3`

# Setting up the app in Okta

In admin panel go to `Applications` -> `Create App Integration`

Select `API Services` and hit next

Name the app

Click edit to the right of `Client Credentials`

Next to `Client authentication` check `Public key / Private key`

Make sure `Save keys in Okta` is checked then click `Add key`

Click `Generate new key`

Make sure the private key is in JSON format by clicking the JSON option, then click Copy to clipboard

The private key should look something like:

```
{
    "d": "Tmi2hsBHl0BEIe4Mm3RVQhTt0aEdyDklXIfxtYddNPAvvsP62y2Oj-asday-asdMQHc3vHNLhIDZasdD3PW-qK7XEzdasdXMerhwZy4neaG4M5m3hdP2Toh9iiytqo2-HgCNSsY1nmk_SJoHtYQz8F_r362YEpT19W_eVjxrS2Ax0BGMRRYv06Hcht_2cM6hh1bbQMoNObwh14An12KeWtEUcc_H4kZJ0LSxQccEGoK7JHmH9fWsihB-N7A3r4a39gkDBTrF39lxzYwm1YYKWwhFaV0Vq68PMM8Mo06HfzWkPyW81OgHJzwTBjX_0NnRMqBdU1z5w9aiUG539khz8Q",
    "p": "1ZsCegkKkSZvVF60PvF71wGmWB8QLasdlhCeCFmfsnHYcc-CurGxJ3LSCsZwG_RiN28I4_FhZcgE3lwpO9ybGnL74AsnxvNKajg6R6RJzP1qcHYfgD6Wcoc0XzRE5nZ4K1C3P_q5p6cPOIMm-EygnuR1dbnGrnUIB50-UD_V238",
    "q": "wR3DuuPB7kh6MUiEqDAYAc_onHuRGasdwJZyWKpievoFqBV5DseEzvbtLsPo8sBrL2JhXRFfhbMbR-M7fZTs81bSTMkQ6g8wybSF0BL89jHLeHNh5-IXAwBligqz0-y7jDUM5aNIb8REUe9nhUiFvwEBUHszj21f15XTt9VM8tE",
    "dp": "sPUyzxCwbWFO97FhV4fM1WkrenN5f1VyCKQJl9dPwpAoBNkpasdIHSs1MPIGLFKAD3ZwAg6VZrGWvvPQwSPYZsf9PDVhpaMl8etU9Mb40NbcGADzxdWT45t42qo9rkNU-GVs-pbmuSpgJKwaW7d3lUqkuHvISfzwQwaUefz4WVc",
    "dq": "vmcCXHnC85UyJPVDFjCU-vRqfB646Kf9D6VGCHW1s1pfyWGighfasdl0AO_X9cAR7h4psQE4FTKKa053kVIMbb_kiSCVNLDVgYojhQuzrWlbG99nYKFh3uu9MWVr-D8oiwyjMqbS_J-eXMqWXqsqczAig591LqzAGmb24AHGZIE",
    "qi": "VcgJoTvhEgpg_PxYYwFdgKOeroP85efZCwOjItULJRtFSYoo7lL-Pd60jDtdAlkT2njX44_PvFRMblqj9ch4EasdW8FZFeIfbeVGGeJVYAfA5MlamP-4S4USa99YRKqGsh2d1AS41AMj5_cUl3W5JpwST83I7K6YYh9JELDhJtQ",
    "kty": "RSA",
    "e": "AQAB",
    "kid": "7J3M_fJl7lrVDLeOI0Z-yWJWQPERySLasdtJo4q6944",
    "n": "oSKyvkwxAw-zZ0lxkIvP5xms0Nmi0eK4cc7RT-C_N3wpasdtjFHIIe55VeUBqMRwFGKw-pwcJIcm2tL97kOg3KOU8jU8Zh6vv-JKlIVLGWasdbZ0DKnINH1wFLJSJ6zPBsChJ3BgLI81JQd65qLx-gS20Hok2wOCIasdywI7XIv5zpNjNmPqTCeerkUzD6cbh9dcJ9DH-I4RDCasd8GaNYd0alRjQ6D6OucZ1e_M4Zgj_rk2LHD6cSry2F5PNsP-r8i7oa7P_iEA3rriyMFWP4wpFrx6Jsa6gz-MqwTGllBkAc54WG_eGu_jz8J9G5hRLSZWr-mfNDRw7DPDG8pArw"
}
```

Paste it into a file and save it in the project's root directory as `private_key.jwk`

Click `done`

Click `Save`

Click `Save` again / confirm

Next to `Client ID` at the top, copy and paste the client ID into the `client_id` field in the okta.json file in the project's root directory e.g. `  "client_id": "0oau3zlvasdGrN9Pa697cd",`

Copy the okta domain and make sure `okta_domain` field in the okta.json file is set to your Okta domain's full url e.g. `  "okta_domain": "https://{YourOktaDomain}.com",`

Select the `Okta API Scopes` tab and click `Grant` on `okta.apps.read`

Click the `Admin roles` tab and click the `Edit assignments` button

Select the Role `Application Administrator` then click `Save Changes`. You can also make a custom role if you want

Run the script in the script's root directory `./script.sh`

# High level overview of flow
1. Generate a signed JWT:
```
{
  "alg": "RS256",
  "kid": "J92plIXysXRBOCe8MgGsNAsduirfLGqbeF4pNdr_Bgk",
  "typ": "JWT"
}
{
  "iss": "0oau6ycr7bp6khCyA697",
  "sub": "0oau6ycr7bp6khCyA697",
  "aud": "https://{YourOktaDomain}.com/oauth2/v1/token",
  "iat": 1755703611,
  "exp": 1755703911,
  "jti": "9fc08a73-f397-40f5-a482-7b6a35c67343"
}
```
Generate a signed DPoP token:
```
{
  "alg": "RS256",
  "jwk": {
    "alg": "RS256",
    "e": "AQAB",
    "kid": "J92plIXysXRBOCe8MgGsNAsduirfLGqbeF4pNdr_Bgk",
    "kty": "RSA",
    "n": "phug2vkolAwKiBhC5ekXj8lVNcNFPY3_Tf4kKD__jLYpiwVXM61K-X65dZjvjZxBqKDScmWzuO3l4eorGzO19ktVTlfTP1E2cKxNB7OBmhy1OzbnnBpsUNnpyghAAfzILGPw_tm4fI2bvn8eThvfu_aqKc_jmRz_-2HRz6t9vub8dR4JWrBLVLUxjbkuTyEA94wFKifQbWM4aJAiyR07KO0kxBfY50CglU3ybrpXLbtpdY5TiFN2R6hMSlTTGl6BMUNAKxih3eQTKfZ_E5eGP440g3n9wDktrjZUmBE7BYUZbHIhJ95anioRsE4jw51QbpTIAhEJzfnVffyrnaHqoQ",
    "use": "sig"
  },
  "typ": "dpop+jwt"
}
{
  "iat": 1755703611,
  "htm": "POST",
  "htu": "https://{YourOktaDomain}.com/oauth2/v1/token"
}
```

2. Make a post request to https://{YourOktaDomain}/oauth2/v1/token with the signed base64 encoded JWT as the client_assertion url parameter and the signed base64 encoded DPoP token as the DPoP header

```curl -i --location --request POST "$okta_domain/oauth2/v1/token" --header "Accept: application/json" --header "Content-Type: application/x-www-form-urlencoded" --header "DPoP: $dpop" --data-urlencode "grant_type=client_credentials" --data-urlencode "scope=okta.apps.read" --data-urlencode "client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer" --data-urlencode "client_assertion=$jwt"```

3. The server will respond with HTTP/2 400 and give a dpop-nonce as a header
Server response:
```
HTTP/2 400 
...
...
dpop-nonce: tT6kpT3FdXZNeW3FlJKrvlipNpYvQrK9
x-content-type-options: nosniff
strict-transport-security: max-age=315360000; includeSubDomains

{"error":"use_dpop_nonce","error_description":"Authorization server requires nonce in DPoP proof."}
```

4. You are now to generate a new DPoP token with this nonce as a field
```
{
  "alg": "RS256",
  "jwk": {
    "alg": "RS256",
    "e": "AQAB",
    "kid": "J92plIXysXRBOCe8MgGsNAsduirfLGqbeF4pNdr_Bgk",
    "kty": "RSA",
    "n": "phug2vkolAwKiBhC5ekXj8lVNcNFPY3_Tf4kKD__jLYpiwVXM61K-X65dZjvjZxBqKDScmWzuO3l4eorGzO19ktVTlfTP1E2cKxNB7OBmhy1OzbnnBpsUNnpyghAAfzILGPw_tm4fI2bvn8eThvfu_aqKc_jmRz_-2HRz6t9vub8dR4JWrBLVLUxjbkuTyEA94wFKifQbWM4aJAiyR07KO0kxBfY50CglU3ybrpXLbtpdY5TiFN2R6hMSlTTGl6BMUNAKxih3eQTKfZ_E5eGP440g3n9wDktrjZUmBE7BYUZbHIhJ95anioRsE4jw51QbpTIAhEJzfnVffyrnaHqoQ",
    "use": "sig"
  },
  "typ": "dpop+jwt"
}
{
  "iat": 1755703612,
  "htm": "POST",
  "htu": "https://{YourOktaDomain}.com/oauth2/v1/token",
  "nonce": "tT6kpT3FdXZNeW3FlJKrvlipNpYvQrK9",
  "jti": "ecad3890-c4f0-43ae-b32c-5f2a0107771d"
}
```
As well as generate a completely new JWT
```
{
  "alg": "RS256",
  "kid": "J92plIXysXRBOCe8MgGsNAsduirfLGqbeF4pNdr_Bgk",
  "typ": "JWT"
}
{
  "iss": "0oau6ycr7bp6khCyA697",
  "sub": "0oau6ycr7bp6khCyA697",
  "aud": "https://{YourOktaDomain}.com/oauth2/v1/token",
  "iat": 1755703612,
  "exp": 1755703912,
  "jti": "24a45b41-d7f3-4ca5-9220-238bbb00b4ea"
}
```
and send another post request to https://{YourOktaDomain}/oauth2/v1/token with the new signed base64 encoded JWT as the client_assertion url parameter and the new signed base64 encoded DPoP token as the DPoP header
```curl --location --request POST "$okta_domain/oauth2/v1/token" --header "Accept: application/json" --header "Content-Type: application/x-www-form-urlencoded" --header "DPoP: $dpop2" --data-urlencode "grant_type=client_credentials" --data-urlencode "scope=okta.apps.read" --data-urlencode "client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer" --data-urlencode "client_assertion=$jwt2"```

5. The server will now respond with a new DPoP bound access token:
```
Response:
{"token_type":"DPoP","expires_in":3600,"access_token":"eyJraWQiOiJlR0VGdEFmMmlBU0pFNTVuRnZScU8xbnRRN3ZPS1R4RkxEa3BmenJQMnlZIiwidHlwIjoiYXBwbGljYXRpb24vb2t0YS1pbnRlcm5hbC1hdCtqd3QiLCJhbGciOiJSUzI1NiJ9.eyJ2ZXIiOjEsImp0aSI6IkFULk1FV3NZWmlaX202MG9Vb2NzVlA5YWJTMkYwekplRTBmakxnNmgxTEVpQTgiLCJpc3MiOiJodHRwczovL2ludGVncmF0b3ItNjI3MzE2Ni5va3RhLmNvbSIsImF1ZCI6Imh0dHBzOi8vaW50ZWdyYXRvci02MjczMTY2Lm9rdGEuY29tIiwic3ViIjoiMG9hdTZ5Y3I3YnA2a2hDeUE2OTciLCJpYXQiOjE3NTU3MDM2MTIsImV4cCI6MTc1NTcwNzIxMiwiY2lkIjoiMG9hdTZ5Y3I3YnA2a2hDeUE2OTciLCJzY3AiOlsib2t0YS5hcHBzLnJlYWQiXSwiY25mIjp7ImprdCI6Il9JS29VcHV5bGdLX0NJNWE2ajgzalRmY1BodWJOTkVodFN1bm14VEEycHMifX0.YUr0Vj5abwvxJDS4Eh8nxTYl-6V1SO8_YXoDJVxcLaajfnHZoDx689fw-nNLZftMruRI17YC06LB4i-UDomZd1nbfNZ3rgAJ2JeQmigiUvYO4ITQWw-FEYNXQ7yk_LoC1wN5--V7-c1SqawurguJ6manEgDjOOuCoace-yQPtCW7wpcOVMhsihBGxexQrN6I72-XvslwIlxdldGjkloRnkN5VviiHTXlasIBjX2_S_Wn1W79lsN0qraDIl78XVWmMGyFnNcARVDEhq53VITG_buOWGHwDesQj1JDp-IqW-iyrRckV4epy1G2kV3oGabZP2zY7cZrKZRxBpp7_WQPqw","scope":"okta.apps.read"}
```

(encoded as)
```
{
  "kid": "eGEFtAf2iASJE55nFvRqO1ntQ7vOKTxFLDkpfzrP2yY",
  "typ": "application/okta-internal-at+jwt",
  "alg": "RS256"
}
{
  "ver": 1,
  "jti": "AT.MEWsYZiZ_m60oUocsVP9abS2F0zJeE0fjLg6h1LEiA8",
  "iss": "https://{YourOktaDomain}.com",
  "aud": "https://{YourOktaDomain}.com",
  "sub": "0oau6ycr7bp6khCyA697",
  "iat": 1755703612,
  "exp": 1755707212,
  "cid": "0oau6ycr7bp6khCyA697",
  "scp": [
    "okta.apps.read"
  ],
  "cnf": {
    "jkt": "_IKoUpuylgK_CI5a6j83jTfcPhubNNEhtSunmxTA2ps"
  }
}
```

Generate an ath which is the url base64 encoded sha256 hash of the DPoP bound access token

```ath:gjbmMW5pVqb_J0hLFPxns3MlMy8mAKDzujV4SdZBYQA```

Generate a new DPoP proof JWT, with the ath as one of the fields:
```
{
  "alg": "RS256",
  "jwk": {
    "alg": "RS256",
    "e": "AQAB",
    "kid": "J92plIXysXRBOCe8MgGsNAsduirfLGqbeF4pNdr_Bgk",
    "kty": "RSA",
    "n": "phug2vkolAwKiBhC5ekXj8lVNcNFPY3_Tf4kKD__jLYpiwVXM61K-X65dZjvjZxBqKDScmWzuO3l4eorGzO19ktVTlfTP1E2cKxNB7OBmhy1OzbnnBpsUNnpyghAAfzILGPw_tm4fI2bvn8eThvfu_aqKc_jmRz_-2HRz6t9vub8dR4JWrBLVLUxjbkuTyEA94wFKifQbWM4aJAiyR07KO0kxBfY50CglU3ybrpXLbtpdY5TiFN2R6hMSlTTGl6BMUNAKxih3eQTKfZ_E5eGP440g3n9wDktrjZUmBE7BYUZbHIhJ95anioRsE4jw51QbpTIAhEJzfnVffyrnaHqoQ",
    "use": "sig"
  },
  "typ": "dpop+jwt"
}
{
  "iat": 1755703613,
  "htm": "GET",
  "htu": "https://{YourOktaDomain}.com/api/v1/apps/",
  "ath": "gjbmMW5pVqb_J0hLFPxns3MlMy8mAKDzujV4SdZBYQA",
  "jti": "4b939467-ede9-40d8-eecb-1973bdf90c38"
}
```

Then send the final curl API get request with the DPoP bound access token as the Authorization header and the DPoP proof JWT as the DPoP header

```
curl --request GET --url "$okta_domain/api/v1/apps/" --header "Accept: application/json" --header "Authorization: DPoP $dpop_bound_at" --header "DPoP: $dpop_proof_jwt" --header "Content-Type: application/x-www-form-urlencoded" --data "redirect_uri=$okta_domain/app/"
```
4. 
Let me know if you run into any issues.
