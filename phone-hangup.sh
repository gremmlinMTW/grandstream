#!/bin/bash

# Variablen definieren
TELEFON_IP="192.168.178.32"
GEHEIMNIS="spitfire"

# Pfad und Parameter trennen
PFAD="cgi-bin/api-phone_operation"
AUTH="passcode=$GEHEIMNIS"

# 1. Befehl: Laufendes Gespräch beenden (endcall)
/usr/bin/curl -s "http://$TELEFON_IP/$PFAD?cmd=endcall&$AUTH"

# 2. Befehl: Eigener Rufaufbau abbrechen / umentscheiden (cancelcall)
/usr/bin/curl -s "http://$TELEFON_IP/$PFAD?cmd=cancelcall&$AUTH"

# 3. Befehl: Eingehenden fremden Anruf abweisen (rejectcall)
/usr/bin/curl -s "http://$TELEFON_IP/$PFAD?cmd=rejectcall&$AUTH"

