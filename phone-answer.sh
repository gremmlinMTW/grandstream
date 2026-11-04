#!/bin/bash

# Variablen definieren
TELEFON_IP="192.168.178.32"
GEHEIMNIS="spitfire"

# Pfad und Parameter trennen
PFAD="cgi-bin/api-phone_operation"
AUTH="passcode=$GEHEIMNIS"

# Befehl: Eingehenden Anruf annehmen (acceptcall)
/usr/bin/curl -s "http://$TELEFON_IP/$PFAD?cmd=acceptcall&$AUTH"

