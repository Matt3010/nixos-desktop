{ pkgs, lib, imp, ... }:

let
  # apri <comando>: il programma lo fa partire Hyprland, così resta aperto
  # anche se si riavvia chi l'ha lanciato (barra, notifiche...)
  apri = pkgs.writeShellScriptBin "apri" ''
    exec hyprctl dispatch "hl.dsp.exec_cmd(\"$*\")" >/dev/null
  '';

  # adatta-flottante <indirizzo>: se la finestra appena aperta è flottante e
  # non sta nello spazio libero del suo monitor (sotto la barra), la
  # rimpicciolisce all'80% se serve e la centra. Lanciato da 30-avvio.lua
  # con l'indirizzo della finestra nuova (non quella attiva: una finestra
  # che si apre senza prendere il focus non toccherebbe le altre).
  adattaFlottante = pkgs.writeShellApplication {
    name = "adatta-flottante";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      [ -n "''${1:-}" ] || { echo "uso: adatta-flottante <indirizzo>" >&2; exit 1; }
      f=$(hyprctl clients -j | jq -c --arg a "$1" '.[] | select(.address == $a)')
      [ -n "$f" ] || exit 0
      [ "$(jq -r '.floating // false' <<<"$f")" = true ] || exit 0
      [ "$(jq -r '.fullscreen // 0' <<<"$f")" = 0 ] || exit 0
      read -r a x y w h mon < <(jq -r '"\(.address) \(.at[0]) \(.at[1]) \(.size[0]) \(.size[1]) \(.monitor)"' <<<"$f")
      # reserved: sinistra, sopra, destra, sotto (la barra)
      read -r mx my mw mh rl rt rr rb < <(hyprctl monitors -j | jq -r --argjson id "$mon" \
        '.[] | select(.id == $id) | "\(.x) \(.y) \(.width) \(.height) \(.reserved[0]) \(.reserved[1]) \(.reserved[2]) \(.reserved[3])"')
      # spazio libero: il monitor meno la barra e la barra del titolo (24 px)
      lx=$((mx + rl)); ly=$((my + rt + 24)); lw=$((mw - rl - rr)); lh=$((mh - rt - rb - 24))
      if [ "$x" -ge "$lx" ] && [ "$y" -ge "$ly" ] \
        && [ $((x + w)) -le $((lx + lw)) ] && [ $((y + h)) -le $((ly + lh)) ]; then
        exit 0
      fi
      [ "$w" -le $((lw * 9 / 10)) ] || w=$((lw * 8 / 10))
      [ "$h" -le $((lh * 9 / 10)) ] || h=$((lh * 8 / 10))
      hyprctl dispatch "hl.dsp.window.resize({ x = $w, y = $h, window = \"address:$a\" })" >/dev/null
      hyprctl dispatch "hl.dsp.window.center({ window = \"address:$a\" })" >/dev/null
    '';
  };

  # posiziona <dove>: come Rectangle sul Mac. Rende libera la finestra
  # attiva e la mette in una parte del monitor, con gli stessi bordi e
  # spazi delle finestre affiancate (impostazioni.nix, aspetto).
  #   sinistra destra alto basso         metà
  #   alterna                            affiancata → libera (due terzi, al
  #                                      centro), libera → affiancata
  # Senza indirizzo vale per la finestra attiva.
  # Sinistra o destra due volte di fila: passa al monitor accanto.
  # Scorciatoie in 70-scorciatoie.lua (CTRL + ALT + ...).
  posiziona = pkgs.writeShellApplication {
    name = "posiziona";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      dove="''${1:-}"
      # la finestra attiva, o quella indicata: posiziona <dove> <indirizzo>
      if [ -n "''${2:-}" ]; then
        f=$(hyprctl clients -j | jq -c --arg a "$2" '.[] | select(.address == $a)')
      else
        f=$(hyprctl activewindow -j)
      fi
      a=$(jq -r '.address // ""' <<<"$f")
      [ -n "$a" ] || exit 0
      # schermo intero (SUPER + F): niente; ingrandita (pallino verde): torna normale
      case "$(jq -r '.fullscreen // 0' <<<"$f")" in
        0) ;;
        1) hyprctl dispatch "hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"unset\", window = \"address:$a\" })" >/dev/null ;;
        *) exit 0 ;;
      esac
      # alterna (ALT + SHIFT + 1): libera → affiancata, affiancata → libera
      if [ "$dove" = alterna ]; then
        if [ "$(jq -r '.floating' <<<"$f")" = true ]; then
          hyprctl dispatch "hl.dsp.window.float({ action = \"disable\", window = \"address:$a\" })" >/dev/null
          exit 0
        fi
        dove=libera
      fi
      case "$dove" in
        sinistra|destra|alto|basso|libera) ;;
        *) echo "uso: posiziona sinistra|destra|alto|basso|alterna [indirizzo]" >&2; exit 1 ;;
      esac
      # era già libera? Solo allora "già lì" vale: una finestra affiancata
      # ha esattamente la misura della metà, e passerebbe subito di monitor
      libera=$(jq -r '.floating' <<<"$f")
      if [ "$libera" != true ]; then
        hyprctl dispatch "hl.dsp.window.float({ action = \"enable\", window = \"address:$a\" })" >/dev/null
      fi
      read -r ax ay aw mon < <(jq -r '"\(.at[0]) \(.at[1]) \(.size[0]) \(.monitor)"' <<<"$f")

      out=${toString imp.aspetto.spazioDalBordo}   # dal bordo dello schermo
      g=$(( 2 * ${toString imp.aspetto.spazioTraFinestre} ))  # tra due finestre
      b=${toString imp.aspetto.bordo}   # bordo della finestra
      t=24   # barra del titolo (50-barre-titolo.lua)

      # spazio libero di un monitor (senza la barra in alto): L T W H
      spazio() {
        hyprctl monitors -j | jq -r --argjson id "$1" --argjson o "$out" \
          '.[] | select(.id == $id) | "\(.x + .reserved[0] + $o) \(.y + .reserved[1] + $o) \(.width - .reserved[0] - .reserved[2] - 2*$o) \(.height - .reserved[1] - .reserved[3] - 2*$o)"'
      }
      read -r L T W H < <(spazio "$mon")
      mw=$(( (W - g) / 2 )); mh=$(( (H - g) / 2 ))

      # parte del monitor (barra del titolo compresa): x y w h
      parte() {
        case "$1" in
          sinistra)       echo "$L $T $mw $H" ;;
          destra)         echo "$((L + mw + g)) $T $((W - mw - g)) $H" ;;
          alto)           echo "$L $T $W $mh" ;;
          basso)          echo "$L $((T + mh + g)) $W $((H - mh - g))" ;;
          libera)         echo "$((L + W / 6)) $((T + H / 6)) $((W * 2 / 3)) $((H * 2 / 3))" ;;
          *) echo "uso: posiziona sinistra|destra|alto|basso|alterna" >&2; exit 1 ;;
        esac
      }
      read -r x y w h < <(parte "$dove")

      # già lì (sinistra o destra): passa al monitor accanto, dalla parte
      # che lo tocca, come Rectangle
      if [ "$dove" = sinistra ] || [ "$dove" = destra ]; then
        if [ "$libera" = true ] && [ $((ax - b)) -eq "$x" ] && [ $((ay - t - b)) -eq "$y" ] && [ $((aw + 2*b)) -eq "$w" ]; then
          read -r mx < <(hyprctl monitors -j | jq -r --argjson id "$mon" '.[] | select(.id == $id) | .x')
          if [ "$dove" = sinistra ]; then
            altro=$(hyprctl monitors -j | jq -r --argjson x "$mx" '[.[] | select(.x + .width <= $x)] | max_by(.x) | .id // empty')
            nuovo=destra
          else
            altro=$(hyprctl monitors -j | jq -r --argjson x "$mx" '[.[] | select(.x > $x)] | min_by(.x) | .id // empty')
            nuovo=sinistra
          fi
          if [ -n "$altro" ]; then
            # prima la si porta nel workspace visibile dell'altro monitor:
            # spostarla soltanto la lascerebbe nel workspace di prima
            nome=$(hyprctl monitors -j | jq -r --argjson id "$altro" '.[] | select(.id == $id) | .name')
            hyprctl dispatch "hl.dsp.window.move({ monitor = \"$nome\", window = \"address:$a\" })" >/dev/null
            read -r L T W H < <(spazio "$altro")
            mw=$(( (W - g) / 2 )); mh=$(( (H - g) / 2 ))
            read -r x y w h < <(parte "$nuovo")
          fi
        fi
      fi

      hyprctl dispatch "hl.dsp.window.resize({ x = $((w - 2*b)), y = $((h - t - 2*b)), window = \"address:$a\" })" >/dev/null
      hyprctl dispatch "hl.dsp.window.move({ x = $((x + b)), y = $((y + t + b)), window = \"address:$a\" })" >/dev/null
    '';
  };
in

{
  home.packages = [ apri adattaFlottante posiziona pkgs.playerctl pkgs.hyprpicker ];

  wayland.windowManager.hyprland = {
    enable = true;
    # Usa Hyprland e il portal installati da NixOS (desktop/hyprland/sistema.nix)
    package = null;
    portalPackage = null;

    # Da Hyprland 0.57 la configurazione si scrive in Lua
    configType = "lua";

    # Barre del titolo con i pulsanti (configurate in 50-barre-titolo.lua)
    plugins = [ pkgs.hyprlandPlugins.hyprbars ];

    # Un file Lua per sezione, caricati in ordine di numero
    # (finiscono in ~/.config/hypr/ accanto a hyprland.lua)
    extraLuaFiles = {
      # Valori da impostazioni.nix e colori.nix, usati dagli altri file
      # come imp.colori.accento, imp.aspetto.bordo, ecc.
      # (tutti i colori della palette, tranne quelli del terminale)
      "00-impostazioni" = "imp = " + lib.generators.toLua { } {
        inherit (imp) tastiera aspetto monitor;
        font = imp.font.mono;
        dimensioneFont = imp.font.dimensione;
        colori = lib.mapAttrs (_: v: "rgb(${v})") (removeAttrs imp.colori [ "terminale" ]);
      };
      "10-monitor" = ./10-monitor.lua;
      "30-avvio" = ./30-avvio.lua;
      "40-aspetto" = ./40-aspetto.lua;
      "50-barre-titolo" = ./50-barre-titolo.lua;
      "60-regole" = ./60-regole.lua;
      "70-scorciatoie" = ./70-scorciatoie.lua;
    };
  };
}
