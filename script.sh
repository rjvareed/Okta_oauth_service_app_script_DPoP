#!/bin/bash
uuid() {
	echo $(head -c 4 /dev/urandom | basenc --base16)-$(head -c 2 /dev/urandom | basenc --base16)-4$(head -c 2 /dev/urandom | basenc --base16 | head -c 3)-$(head -c 2 /dev/urandom | basenc --base16)-$(head -c 6 /dev/urandom | basenc --base16) | tr "A-F" "a-f"
}
okta_domain=$(jq -r .okta_domain okta.json)

echo "Generating JWT"
jwt=$(python3 generate_jwt.py)
echo -e "\e[31mJWT=$jwt\e[0m\n"

echo "Generating DPoP"
dpop=$(python3 generate_dpop.py htm POST htu "$okta_domain/oauth2/v1/token")
echo -e "\e[31mDPoP=$dpop\e[0m\n"

echo -e "Getting access token at endpoint $okta_domain/oauth2/v1/token"
echo -e "\e[32mcurl -i --location --request POST \"$okta_domain/oauth2/v1/token\" --header \"Accept: application/json\" --header \"Content-Type: application/x-www-form-urlencoded\" --header \"DPoP: $dpop\" --data-urlencode \"grant_type=client_credentials\" --data-urlencode \"scope=okta.apps.read\" --data-urlencode \"client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer\" --data-urlencode \"client_assertion=$jwt\"\e[0m"
response=$(curl -i --location --request POST "$okta_domain/oauth2/v1/token" --header "Accept: application/json" --header "Content-Type: application/x-www-form-urlencoded" --header "DPoP: $dpop" --data-urlencode "grant_type=client_credentials" --data-urlencode "scope=okta.apps.read" --data-urlencode "client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer" --data-urlencode "client_assertion=$jwt")

echo -e "\nResponse:\n$response\n"

dpop_nonce=$(echo "$response" | grep "dpop-nonce" | awk '{print $2}' | tr -d '\r')

echo -e "Response status:$(echo "$response" | head -n 1)"
echo -e "\e[31mDPoP nonce:$dpop_nonce\e[0m\n"

echo "Generating new DPoP"
dpop2=$(python3 generate_dpop.py htm POST htu "$okta_domain/oauth2/v1/token" nonce "$dpop_nonce" jti $(uuid))
echo -e "\e[31mNew DPoP:$dpop2\e[0m\n"

echo "Generating new JWT"
jwt2=$(python3 generate_jwt.py)
echo -e "\e[31mNew JWT:$jwt2\e[0m\n"

echo -e "\e[32mcurl -i --location --request POST \"$okta_domain/oauth2/v1/token\" --header \"Accept: application/json\" --header \"Content-Type: application/x-www-form-urlencoded\" --header \"DPoP: $dpop2\" --data-urlencode \"grant_type=client_credentials\" --data-urlencode \"scope=okta.apps.read\" --data-urlencode \"client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer\" --data-urlencode \"client_assertion=$jwt2\"\e[0m"
response=$(curl --location --request POST "$okta_domain/oauth2/v1/token" --header "Accept: application/json" --header "Content-Type: application/x-www-form-urlencoded" --header "DPoP: $dpop2" --data-urlencode "grant_type=client_credentials" --data-urlencode "scope=okta.apps.read" --data-urlencode "client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer" --data-urlencode "client_assertion=$jwt2")

echo -e "\nResponse:\n$response\n"

dpop_bound_at=$(echo -n "$response" | jq -r ".access_token")
echo -e "\e[31mDPoP bound access token:$dpop_bound_at\n"

ath=$(echo -n "$dpop_bound_at" | sha256sum | awk '{print $1}' | xxd -r -p | basenc --base64url | tr -d '=')
echo -e "ath:$ath\e[0m\n"

echo "Generating new DPoP proof JWT"
dpop_proof_jwt=$(python3 generate_dpop.py htm GET htu "$okta_domain/api/v1/apps/" ath "$ath" jti $(uuid))
echo -e "\e[31mDPoP proof JWT:$dpop_proof_jwt\e[0m\n"

echo -e "\e[32mcurl --request GET --url \"$okta_domain/api/v1/apps/\" --header \"Accept: application/json\" --header \"Authorization: DPoP $dpop_bound_at\" --header \"DPoP: $dpop_proof_jwt\" --header \"Content-Type: application/x-www-form-urlencoded\" --data \"redirect_uri=$okta_domain/app/\"\e[0m"
api_response=$(curl --request GET --url "$okta_domain/api/v1/apps/" --header "Accept: application/json" --header "Authorization: DPoP $dpop_bound_at" --header "DPoP: $dpop_proof_jwt" --header "Content-Type: application/x-www-form-urlencoded" --data "redirect_uri=$okta_domain/app/")

echo -e "\nAPI response:\n$api_response"
