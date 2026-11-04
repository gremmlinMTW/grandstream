#!/bin/bash

# Variablen definieren
TELEFON_IP="192.168.178.32"
GEHEIMNIS="spitfire"

# 1. Zwischenablage auslesen (Wayland / X11)
if [ "$XDG_SESSION_TYPE" = "wayland" ] && command -v wl-paste &> /dev/null; then
    RAW_TEL=$(wl-paste)
else
    RAW_TEL=$(xclip -selection clipboard -o 2>/dev/null || xclip -o 2>/dev/null)
fi

# 2. Exakte Emulation deines alten Skripts (ohne blockierende Sub-Quotes)
tel=$(echo $RAW_TEL | cut -d ":" -f 2)
tel=$(echo $tel | sed 's/[^0-9+]*//g')
tel=$(echo $tel | sed 's/ //g')
tel=$(echo $tel | sed 's/+49\(0\)/0/g')
tel=$(echo $tel | sed 's/+49(\(0\))/0/g')
tel=$(echo $tel | sed 's/+49/0/g')

# Sicherheitsprüfung und Absenden
if [ ! -z "$tel" ]; then
    echo "calling $tel with grandstream via URL:"
    
    # Log-Eintrag schreiben
    echo "/usr/bin/curl 'http://$TELEFON_IP/cgi-bin/api-make_call?phonenumber=$tel&account=0&login=admin&password=admin'" >> /home/roland/dialGS.log
    date >> /home/roland/dialGS.log
    
    # Den HTTP-Befehl abfeuern
    /usr/bin/curl -s "http://$TELEFON_IP/cgi-bin/api-make_call?phonenumber=$tel&account=0&login=admin&password=$GEHEIMNIS"
fi

