# Per ogni monitor (hyprctl -j monitors) scrive "USR1 <nome>" (fermati
# piano) se nel suo workspace visibile c'è almeno una finestra affiancata o
# a schermo intero ($c = hyprctl -j clients), altrimenti "USR2 <nome>"
# (riparti piano). Usato da comando.nix; provato da .github/controllo.sh.
# $c arriva da --slurpfile (un elenco dentro un elenco) o da --argjson
($c | if length == 1 and (.[0] | type) == "array" then .[0] else . end) as $c
| .[] | . as $m
| [ $c[] | select(.mapped and (.hidden | not)
      and ((.floating | not) or .fullscreen > 0)
      and (.workspace.address == $m.activeWorkspace.address
           or (.workspace.address == $m.specialWorkspace.address
               and $m.specialWorkspace.address != ""))) ]
| (if length > 0 then "USR1" else "USR2" end) + " " + $m.name
