#!/usr/bin/env bash
# VORTEXSHARK - info topik & cek website (sumber publik). Developer: HAZZ
# Ganti dengan akunmu sendiri:
TIKTOK="@darkness_team_official"; IG=""; FB=""
R=$'\e[1;31m'; G=$'\e[1;32m'; Y=$'\e[1;33m'; C=$'\e[1;36m'; W=$'\e[1;37m'; N=$'\e[0m'
CONF="$HOME/.sharkv2"; mkdir -p "$CONF"; HIST="$CONF/history"; touch "$HIST"
MAX=$(cat "$CONF/max" 2>/dev/null || echo 10)
BATAS=$(cat "$CONF/batas" 2>/dev/null || echo 30)
BHS=$(cat "$CONF/bahasa" 2>/dev/null || echo id)
tx() { if [[ $BHS == en ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
command -v curl >/dev/null && command -v jq >/dev/null || pkg install -y curl jq
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"; stty echo 2>/dev/null; printf "\e[?25h%s\n" "$N"' EXIT
trap 'exit' INT TERM
garis() { printf '%s==================================%s\n' "$W" "$N"; }
pause() { echo; read -rp "${Y}$(tx 'Enter untuk kembali...' 'Press Enter to go back...')$N"; }
get() { curl -sfG --compressed --connect-timeout 5 --max-time 9 --retry 1 --retry-delay 1 -A "VortexShark/1.0" "$@"; }

mapfile -t ART <<'ART'
      ⠈⠻⣶⣶⡤⣄⣀
        ⠹⣿⣿⣷⣮⣝⢦⣀
         ⢻⣿⣿⣿⣿⣷⣌⠳⣄
        ⣠⣾⣿⣿⣿⣿⣿⣿⣷⣾⣿⣿⣷⣶⣤⣀
      ⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣄⡀
    ⢀⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣟⡿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣦⡀
    ⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⠉⠛⠷⣍⡻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣄
   ⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣄  ⠈⠻⢮⡛⠿⢻⣿⣿⣿⡿⠛⢹⣿⣿⣷⣄
  ⢀⣼⣿⣿⣿⣿⣼⣯⣿⠟⠛⠛⠻⢿⣧⣤⣤⣤⣴⣿⣷⣿⣿⣿⣭⣀⣠⣿⣿⣿⣿⠏
 ⣰⣿⣿⣿⣿⣿⣿⣿⣿⣿ ⠉⣿⡿⣶⣬⣉⡛⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁
⢰⣿⣿⠿⠍⢩⣿⣿⣿⣿⣿⡀⡀⠉ ⡿⠋⣿⡿⢳⣶⣬⣍⣙⣛⠛⠛⣛⡋⠉
⠋⠁   ⠈⢿⣿⣿⣿⣿⣷⡹⣶⡇⢀⡄⠙⠁⢸⠟⠁⣿⠏⣿⡟⢹⡿⠁
       ⠻⣿⣿⣏⠻⣿⣌⡳⢿⣇⣴⡇⢠⡄⢀⠁⢀⠉ ⠈
        ⠈⠻⣿⣦⠈⠙⠿⣦⣍⣛⠷⢿⣧⣿⣧⣿⡴⣣⠇
          ⠈⠻⢷⣄  ⠉⠛⠻⠷⢶⣶⣶⡶⠞⠋
             ⠉⠳⢄
ART
# gambar hiu dengan gradasi 256 warna; $1 = posisi kilau
hiu() {
  local i x l
  for i in "${!ART[@]}"; do
    l=${ART[i]}; x=$(($1-i))
    if ((x >= 0)); then
      # kilau kecil: merah muda tipis di tepi, sedikit lebih terang di tengah
      printf '\e[38;5;196m%s\e[38;5;203m%s\e[38;5;217m%s\e[38;5;203m%s\e[38;5;196m%s\e[0m\e[K\n' "${l:0:x}" "${l:x:1}" "${l:x+1:1}" "${l:x+2:1}" "${l:x+3}"
    else printf '\e[38;5;196m%s\e[0m\e[K\n' "$l"; fi
  done
}
logo() {
clear; hiu -99
printf '%23s\n' "VORTEXSHARK"
printf '%s%21s\n TikTok %s%s\n\n' "$W" "Dev HAZZ" "$TIKTOK" "$N"
}

# fakta inti dari Wikidata
fakta() {
  local id data ids nama
  id=$(get "https://www.wikidata.org/w/api.php" -d action=wbsearchentities -d format=json -d language="$BHS" -d uselang="$BHS" -d limit=1 --data-urlencode "search=$1" | jq -r '.search[0].id // empty')
  [[ -z $id ]] && return
  data=$(get "https://www.wikidata.org/w/api.php" -d action=wbgetentities -d format=json -d ids="$id" -d props="claims|descriptions|labels" -d languages="id|en" |
    jq -r --arg id "$id" --arg l "$BHS" '.entities[$id] as $e
      | "J\t\($e.labels[$l].value // $e.labels.en.value // "-")",
        "D\t\($e.descriptions[$l].value // $e.descriptions.en.value // "-")",
        ( [["P31","Jenis","Type"],["P279","Termasuk","Subclass of"],["P171","Induk taksonomi","Parent taxon"],["P225","Nama ilmiah","Scientific name"],["P35","Kepala negara","Head of state"],["P6","Kepala pemerintahan","Head of government"],["P36","Ibu kota","Capital"],["P30","Benua","Continent"],["P37","Bahasa resmi","Official language"],["P38","Mata uang","Currency"],["P122","Bentuk pemerintahan","Government"],["P1082","Jumlah penduduk","Population"],["P571","Berdiri sejak","Founded"],["P112","Pendiri","Founder"],["P159","Kantor pusat","Headquarters"]][]
          | . as [$p,$li,$le] | (if $l == "en" then $le else $li end) as $label
          | [$e.claims[$p][]? | select(.rank != "deprecated")] as $all
          | ([$all[] | select(.rank == "preferred")]) as $pref
          | (if ($pref|length) > 0 then $pref else [$all[] | select(.qualifiers.P582 == null)] end)[:3][]
          | .mainsnak.datavalue.value as $v
          | if ($v|type) == "string" then "V\t\($label)\t\($v)"
            elif ($v|type) != "object" then empty
            elif $v.id then "Q\t\($label)\t\($v.id)"
            elif $v.amount then "V\t\($label)\t\($v.amount | ltrimstr("+"))"
            elif $v.time then "V\t\($label)\t\($v.time[1:11])"
            else empty end )')
  ids=$(awk -F'\t' '$1=="Q"{print $3}' <<<"$data" | sort -u | head -n 40 | paste -sd'|')
  nama='{}'
  [[ -n $ids ]] && nama=$(get "https://www.wikidata.org/w/api.php" -d action=wbgetentities -d format=json -d ids="$ids" -d props=labels -d languages="id|en" |
    jq -c --arg l "$BHS" '.entities | with_entries(.value = (.value.labels[$l].value // .value.labels.en.value // .key))')
  [[ -n $nama ]] || nama="{}"
  jq -rR --argjson n "$nama" 'split("\t") | if .[0]=="J" then "  ◆ \(.[1])" elif .[0]=="D" then "  \(.[1])\n" elif .[0]=="Q" then "  ▸ \(.[1]) : \($n[.[2]] // .[2])" else "  ▸ \(.[1]) : \(.[2])" end' <<<"$data"
}

# penjelasan per bagian dari artikel Wikipedia Indonesia
# judul artikel: cocokkan nama persis dulu, baru cari yang terdekat
judul_wiki() {
  local j
  j=$(get "https://$1.wikipedia.org/w/api.php" -d action=query -d format=json -d redirects=1 --data-urlencode "titles=$2" |
    jq -r '.query.pages | to_entries[] | select(.key != "-1") | .value.title')
  [[ -n $j ]] || j=$(get "https://$1.wikipedia.org/w/api.php" -d action=query -d list=search -d format=json -d srlimit=1 --data-urlencode "srsearch=$2" |
    jq -r '.query.search[0].title // empty')
  echo "$j"
}
jelas() {
  local judul
  judul=$(judul_wiki "$BHS" "$1")
  [[ -z $judul ]] && return
  echo "Artikel: $judul"
  get "https://$BHS.wikipedia.org/w/api.php" -d action=query -d prop=extracts -d explaintext=1 -d format=json -d redirects=1 --data-urlencode "titles=$judul" |
    jq -r '.query.pages[].extract // empty' |
    awk 'BEGIN{h="Info";ok=1}
      /^== /{h=$0; gsub(/=/,"",h); sub(/^ +/,"",h); sub(/ +$/,"",h); ok=(h !~ /Referensi|Pranala|Lihat|Catatan|Daftar|Bacaan|Galeri|References|External|See also|Notes|Further|Bibliography|Citations|Sources|Gallery/); baru=1; next}
      /^===/{next}
      ok && NF { if (++jml > 120) { print "\n(Terlalu panjang, dipotong di sini)"; exit }
        if (h!=last) print "\n■ " h; print; last=h }'
}

berita() { get "https://news.google.com/rss/search" -d hl=id -d gl=ID -d ceid=ID:id --data-urlencode "q=$1" |
  sed 's/<item>/\n/g' | tail -n +2 | head -n "$MAX" |
  sed -n 's/.*<title>\(.*\)<\/title><link>.*<pubDate>[^,]*, \([0-9]* [A-Za-z]* [0-9]*\).*/[+] \1 (\2)/p' |
  sed "s/&amp;/\&/g; s/&quot;/\"/g; s/&#39;/'/g"; }
forum() { get "https://hn.algolia.com/api/v1/search" -d tags=story -d hitsPerPage="$MAX" --data-urlencode "query=$1" |
  jq -r '.hits[] | "[+] \(.title)"'; }
github() { get "https://api.github.com/search/repositories" -d per_page="$MAX" --data-urlencode "q=$1" |
  jq -r '.items[] | "[+] \(.full_name) (★\(.stargazers_count // 0), \(.language // "-"))\n    \(.description // "tanpa deskripsi")"'; }
buku() { get "https://openlibrary.org/search.json" -d limit="$MAX" -d fields=title,first_publish_year,author_name --data-urlencode "q=$1" |
  jq -r '.docs[] | "[+] \(.title) (\(.first_publish_year // "?"))\n    Penulis: \(.author_name[0]? // "-")"'; }

inggris() {
  local judul lain
  lain=$(tx en id)
  judul=$(judul_wiki "$lain" "$1")
  [[ -z $judul ]] && return
  get "https://$lain.wikipedia.org/w/api.php" -d action=query -d prop=extracts -d exintro=1 -d explaintext=1 -d format=json -d redirects=1 --data-urlencode "titles=$judul" |
    jq -r '.query.pages[] | "Artikel: \(.title)\n\(.extract // "")"'; }
dunia() { get "https://news.google.com/rss/search" -d hl=en-US -d gl=US -d ceid=US:en --data-urlencode "q=$1" |
  sed 's/<item>/\n/g' | tail -n +2 | head -n "$MAX" | sed -n 's/.*<title>\(.*\)<\/title><link>.*<pubDate>[^,]*, \([0-9]* [A-Za-z]* [0-9]*\).*/[+] \1 (\2)/p' |
  sed "s/&amp;/\&/g; s/&quot;/\"/g; s/&#39;/'/g"; }
jurnal() { get "https://api.crossref.org/works" -d rows="$MAX" -d select=title,issued,author,DOI --data-urlencode "query=$1" |
  jq -r '.message.items[] | "[+] \(.title[0] // "-") (\(.issued["date-parts"][0][0] // "?"))\n    Penulis: \(.author[0]?.family // "-") | DOI: \(.DOI // "-")"'; }
tanya() { get "https://api.stackexchange.com/2.3/search/advanced" -d site=stackoverflow -d order=desc -d sort=relevance -d pagesize="$MAX" --data-urlencode "q=$1" |
  jq -r '.items[] | "[+] \(.title | gsub("&quot;";"\"") | gsub("&#39;";"`") | gsub("&amp;";"&"))\n    Skor \(.score) | Jawaban \(.answer_count)"'; }

# hasil lain dengan nama mirip, supaya tidak salah orang/topik
mirip() {
  get "https://www.wikidata.org/w/api.php" -d action=wbsearchentities -d format=json -d language="$BHS" -d uselang="$BHS" -d limit=7 --data-urlencode "search=$1" |
    jq -r '.search[] | "[+] \(.label // .id): \(.description // "-")"'; }
# data pendaftaran domain (registrar dan tanggal)
daftar_domain() {
  curl -sL --max-time 10 "https://rdap.org/domain/$1" |
    jq -r '(.events[]? | "[+] \(.eventAction): \(.eventDate[0:10])"),
      (.entities[]? | select(.roles | index("registrar")) | "[+] Registrar: \(.vcardArray[1][]? | select(.[0]=="fn") | .[3])"),
      (.nameservers[]? | "[+] Nameserver: \(.ldhName)")'; }

akar() {
  local judul
  judul=$(get "https://$BHS.wikipedia.org/w/api.php" -d action=query -d list=search -d format=json -d srlimit=1 --data-urlencode "srsearch=$1" | jq -r '.query.search[0].title // empty')
  [[ -z $judul ]] && return
  get "https://$BHS.wikipedia.org/w/api.php" -d action=query -d generator=search -d gsrlimit=8 -d prop=extracts -d exintro=1 -d explaintext=1 -d exsentences=3 -d exlimit=max -d format=json --data-urlencode "gsrsearch=morelike:$judul" |
    jq -r '.query.pages | to_entries | sort_by(.value.index)[] | .value | "■ \(.title)\n\(.extract // "-")\n"'; }

# arti kata dari Wiktionary Indonesia
kamus() {
  get "https://$BHS.wiktionary.org/w/api.php" -d action=query -d prop=extracts -d explaintext=1 -d redirects=1 -d format=json --data-urlencode "titles=${1,,}" |
    jq -r '.query.pages[].extract // empty' | grep -v '^[[:space:]]*$' | head -n 30 | sed 's/^=* *\(.*[^= ]\) *=\+$/■ \1/'; }
panduan() { if [[ $BHS == en ]]; then dunia "how to $1"; else berita "cara $1"; fi; }
# artikel publik tentang sisi yang jarang dibahas
tersembunyi() { if [[ $BHS == en ]]; then dunia "$1 hidden facts history"; else berita "fakta unik sejarah $1"; fi; }
# arsip publik Internet Archive
arsip() { get -g "https://archive.org/advancedsearch.php" -d "fl[]=title" -d "fl[]=year" -d rows="$MAX" -d output=json --data-urlencode "q=title:($1)" |
  jq -r '.response.docs[] | "[+] \(.title | if type=="array" then .[0] else . end) (\(.year // "?"))"'; }

# cek website: hanya membaca respons halaman, tidak menyerang
scanweb() {
  local d=$1 out h
  out=$(curl -sL --max-time 10 --max-filesize 3000000 -D "$TMP/hdr" -o "$TMP/body" -w '%{http_code}|%{time_total}|%{remote_ip}|%{url_effective}' "https://$d")
  IFS='|' read -r kode waktu ip url <<<"$out"
  if [[ $kode == 000 || -z $kode ]]; then echo "[-] Website tidak bisa dihubungi lewat HTTPS"; return; fi
  echo "[+] Status     : $kode"
  echo "[+] Waktu      : $waktu detik"
  echo "[+] IP server  : $ip"
  echo "[+] Alamat     : $url"
  echo "[+] Judul      : $(tr '\n' ' ' <"$TMP/body" | grep -oi '<title[^>]*>[^<]*' | head -n 1 | sed 's/<[^>]*>//')"
  echo "[+] Server     : $(grep -i '^server:' "$TMP/hdr" | tail -n 1 | cut -d' ' -f2- | tr -d '\r')"
  for h in A AAAA NS TXT; do
    get "https://dns.google/resolve" -d type="$h" --data-urlencode "name=$d" | jq -r --arg t "$h" '.Answer[]? | "[+] \($t) : \(.data)"'
  done
  get "https://dns.google/resolve" -d type=MX --data-urlencode "name=$d" | jq -r '.Answer[]? | "[+] Mail (MX)  : \(.data)"'
  echo; echo "Perlindungan keamanan:"
  for h in strict-transport-security content-security-policy x-frame-options x-content-type-options; do
    if grep -qi "^$h:" "$TMP/hdr"; then echo "[+] $h: ada"; else echo "[-] $h: tidak ada"; fi
  done
}

sumber=(); fn=()
animasi() {
  local t=0 i j n total=${#fn[@]} p=0 target mulai=$SECONDS isi sisa acak teks k
  local chars='01ABCDEF#$%&<>/=+*' sp='|/-\'
  local M=$'\e[1;38;5;196m' D=$'\e[38;5;88m' O=$'\e[1;38;5;208m' A=$'\e[38;5;240m'
  printf '\e[?25l'; clear; stty -echo 2>/dev/null
  while :; do
    n=0; for ((i=0;i<total;i++)); do [[ -e $TMP/$i.ok ]] && n=$((n+1)); done
    if ((SECONDS - mulai >= ${BATAS:-30} && n < total)); then
      kill $(jobs -p) 2>/dev/null
      for ((i=0;i<total;i++)); do [[ -e $TMP/$i.ok ]] || : >"$TMP/$i.ok"; done
      continue
    fi
    target=$((n*100/total)); ((p < target)) && p=$((p+3)); ((p > target)) && p=$target
    if ((p < 35)); then teks="BREACHING SOURCES"; elif ((p < 70)); then teks="EXTRACTING DATA"
    elif ((p < 100)); then teks="COMPILING REPORT"; else teks="MISSION COMPLETE"; fi
    printf '\e[H%s▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄\e[K\n' "$M"
    printf '     V O R T E X S H A R K\e[K\n'
    printf '▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀\e[0m\e[K\n'
    for j in 1 2 3; do
      acak=""; for ((i=0;i<32;i++)); do acak+=${chars:RANDOM%${#chars}:1}; done
      k=$((RANDOM%24))
      printf '%s%s%s%s%s%s\e[0m\e[K\n' "$D" "${acak:0:k}" "$M" "${acak:k:8}" "$D" "${acak:k+8}"
    done
    printf -v isi '%*s' $((p*26/100)) ''; isi=${isi// /█}
    printf -v sisa '%*s' $((26-p*26/100)) ''; sisa=${sisa// /░}
    printf '\n%s%s%s▓▒%s%s\e[0m\e[K\n' "$M" "$isi" "$O" "$A" "$sisa"
    printf '\e[1;37m %s %-18s %3d%%\e[0m\e[K\n\n' "${sp:t%4:1}" "$teks" "$p"
    for ((i=0;i<total;i++)); do
      if [[ -e $TMP/$i.ok ]]; then printf ' \e[1;32m■\e[0m %-15.15s' "${sumber[i]}"
      else printf ' %s□ %-15.15s\e[0m' "$A" "${sumber[i]}"; fi
      ((i%2 || i == total-1)) && printf '\e[K\n'
    done
    printf '\e[J'
    ((n == total && p >= 100)) && break
    t=$((t+1)); sleep 0.08
  done
  sleep 0.5; stty echo 2>/dev/null; printf '\e[?25h'
}

# kotak di sekeliling tiap bagian laporan (Bash murni, tanpa awk/fold)
kotak() {
  local judul=$1 w=$2 file=$3 cols lebar rata teks baris k kata ada=0
  local -a a
  cols=$(stty size 2>/dev/null); cols=${cols#* }
  lebar=$((${cols:-40}-4)); ((lebar > 60)) && lebar=60; ((lebar < 20)) && lebar=36
  printf -v rata '%*s' $((lebar+2)) ''; rata=${rata// /═}
  teks="◆ $judul"
  printf '\n%s╔%s╗\n║ %s%s%*s%s ║\n╠%s╣%s\n' "$w" "$rata" "$W" "$teks" $((lebar-${#teks})) '' "$w" "$rata" "$N"
  isi_baris() { printf '%s║%s %s%s%*s %s║%s\n' "$w" "$N" "$k" "$1" $((lebar-${#1})) '' "$w" "$N"; ada=1; }
  while IFS= read -r teks || [[ -n $teks ]]; do
    case $teks in "[+]"*) k=$G;; "[-]"*) k=$R;; "■"*) k=$Y;; *"▸"*|*"◆"*) k=$C;; *) k=$N;; esac
    if ((${#teks} <= lebar)); then isi_baris "$teks"; continue; fi
    read -r -a a <<<"$teks"; baris=""
    for kata in "${a[@]}"; do
      while ((${#kata} > lebar)); do
        [[ -n $baris ]] && { isi_baris "$baris"; baris=""; }
        isi_baris "${kata:0:lebar}"; kata=${kata:lebar}
      done
      if [[ -z $baris ]]; then baris=$kata
      elif ((${#baris}+1+${#kata} <= lebar)); then baris+=" $kata"
      else isi_baris "$baris"; baris=$kata; fi
    done
    [[ -n $baris ]] && isi_baris "$baris"
  done < <(tr -d '\033\r' <"$file" 2>/dev/null | tr '\t' ' ')
  ((ada)) || { k=$R; isi_baris "[-] $(tx 'Tidak ada hasil' 'No results')"; }
  printf '%s╚%s╝%s\n' "$w" "$rata" "$N"
}

cari() {
  local q=$1 i web="" topik arg
  echo "$q" >>"$HIST"; rm -f "$TMP"/*
  topik=$q
  [[ $q =~ ^(https?://)?([A-Za-z0-9-]+\.)+[A-Za-z]{2,}(/.*)?$ ]] && { web=${q#*://}; web=${web%%/*}; topik=${web#www.}; topik=${topik%%.*}; }
  if [[ $BHS == en ]]; then
    sumber=("NAME MATCHES" "KEY FACTS" "EXPLANATION" "ID VERSION" "ROOTS & BRANCHES" "INDONESIA NEWS" "WORLD NEWS" "HIDDEN FACTS" "SCIENCE JOURNALS" "PUBLIC ARCHIVES" "DEFINITION" "HOW-TO & TIPS" "PROJECTS" "BOOKS")
  else
    sumber=("COCOKKAN NAMA" "FAKTA INTI" "PENJELASAN" "VERSI INGGRIS" "AKAR & CABANG" "BERITA INDONESIA" "BERITA DUNIA" "SISI TERSEMBUNYI" "JURNAL ILMIAH" "ARSIP PUBLIK" "ARTI KATA" "CARA & TIPS" "PROYEK" "BUKU")
  fi
  fn=(mirip fakta jelas inggris akar berita dunia tersembunyi jurnal arsip kamus panduan github buku)
  if [[ -n $web ]]; then
    sumber=("$(tx 'SCAN WEBSITE' 'WEBSITE SCAN')" "$(tx 'DATA DOMAIN' 'DOMAIN DATA')" "${sumber[@]}"); fn=(scanweb daftar_domain "${fn[@]}")
  fi
  for i in "${!fn[@]}"; do
    { arg=$topik
      [[ ${fn[i]} == scanweb || ${fn[i]} == daftar_domain ]] && arg=$web
      ${fn[i]} "$arg" >"$TMP/$i"; [[ -s $TMP/$i ]] || { sleep 1; ${fn[i]} "$arg" >"$TMP/$i"; }; : >"$TMP/$i.ok"; } 2>/dev/null &
  done
  { animasi; wait; } 2>/dev/null
  while read -rsn1 -t 0.05; do :; done
  logo
  echo " Target : ${G}$q$N"
  echo " CPU    : $(uname -m)"
  echo " System : ${R}$(uname -o 2>/dev/null)$N"
  echo " Waktu  : $(date '+%d-%m-%Y %H:%M')"
  garis
  local warna kosong=""
  for i in "${!fn[@]}"; do
    case ${fn[i]} in
      mirip|fakta) warna=$C;; jelas|inggris|akar) warna=$Y;;
      berita|dunia|tersembunyi) warna=$R;; scanweb|daftar_domain) warna=$G;; *) warna=$W;;
    esac
    if [[ -s $TMP/$i ]]; then kotak "${sumber[i]}" "$warna" "$TMP/$i"
    else kosong+="${kosong:+, }${sumber[i]}"; fi
  done
  echo; garis
  if [[ -z $web ]]; then
    local tag=${topik//[^[:alnum:]_]/}
    if [[ -n $tag ]]; then
      printf '\n%s== %s ==%s\n' "$C" "$(tx 'TAGAR MEDSOS' 'SOCIAL HASHTAGS')" "$N"
      printf '%s\n' "TikTok:" "https://www.tiktok.com/tag/${tag,,}" "Instagram:" "https://www.instagram.com/explore/tags/${tag,,}/" "Facebook:" "https://www.facebook.com/hashtag/${tag,,}"
    fi
  fi
  [[ -n $kosong ]] && printf '\n%s%s: %s%s\n' "$Y" "$(tx 'Tidak ditemukan di' 'Nothing found in')" "$kosong" "$N"
  { echo "Hasil: $q"; for i in "${!fn[@]}"; do printf '\n== %s ==\n' "${sumber[i]}"; cat "$TMP/$i"; done; } >"$HOME/shark-hasil.txt" 2>/dev/null
  echo "$(tx 'Laporan tersimpan' 'Report saved'): ~/shark-hasil.txt"; tx 'Geser ke atas untuk baca dari awal.' 'Scroll up to read from the top.'; echo
  pause
}

line() { printf '%s+--------------------------------+%s\n' "$C" "$N"; }
row() { printf '%s|%s %s%-30s %s|%s\n' "$C" "$N" "$1" "$2" "$C" "$N"; }
items=("Search" "Recent Searches" "Settings" "Update Database" "Quit")
SEL=0
menu() {
  local key k i lama=-1 rc rows kilau=0
  printf '\e[?25l'
  while true; do
    if ((SEL != lama)); then
      ((lama >= 0)) && printf '\e[10A\r'
      line; row "$W" "           MAIN MENU"; line
      row "$Y" " $(tx 'TAB atau 1-5, lalu Enter' 'TAB or 1-5, then Enter')"
      for i in "${!items[@]}"; do
        if ((i == SEL)); then row "$G" "> $((i+1)). ${items[i]}"; else row "$W" "  $((i+1)). ${items[i]}"; fi
      done
      line; lama=$SEL
    fi
    IFS= read -rsn1 -t 0.08 key; rc=$?
    if ((rc > 128)); then
      # kilau hanya jika layar cukup tinggi
      rows=$(stty size 2>/dev/null); rows=${rows% *}
      if ((${rows:-0} >= ${#ART[@]} + 15)); then
        kilau=$(((kilau+1)%90)); printf '\e7\e[H'; hiu $kilau; printf '\e8'
      fi
      continue
    elif ((rc)); then exit; fi
    case $key in
      [1-5]) SEL=$((key-1));;
      $'\t') SEL=$(((SEL+1)%5));;
      $'\e') k=""; read -rsn2 -t 1 k
        case $k in '[A'|OA) SEL=$(((SEL+4)%5));; '[B'|OB) SEL=$(((SEL+1)%5));; esac;;
      '') printf '\e[?25h'; return;;
    esac
  done
}

# menu Settings: semua setelan tersimpan di $CONF
setelan() {
  local p m
  while true; do
    logo
    line; row "$W" "           SETTINGS"; line
    row "$W" "1. $(tx 'Hasil per sumber' 'Results per source') : $MAX"
    row "$W" "2. $(tx 'Batas loading' 'Loading limit') : ${BATAS}s"
    row "$W" "3. $(tx 'Bahasa : Indonesia' 'Language : English')"
    row "$W" "4. $(tx 'Hapus riwayat' 'Clear history')"
    row "$W" "5. $(tx 'Kembalikan ke awal' 'Reset settings')"
    row "$Y" "0. $(tx 'Kembali' 'Back')"
    line
    read -rp "${C}> $N" p || exit
    case $p in
      1) read -rp "$(tx 'Jumlah' 'Amount') (1-20): " m
         [[ $m =~ ^([1-9]|1[0-9]|20)$ ]] && MAX=$m && echo "$m" >"$CONF/max";;
      2) read -rp "$(tx 'Detik' 'Seconds') (10-90): " m
         [[ $m =~ ^[1-8][0-9]$|^90$ ]] && BATAS=$m && echo "$m" >"$CONF/batas";;
      3) echo "1. Indonesia"; echo "2. English"
         read -rp "$(tx 'Pilih' 'Choose'): " m
         case $m in 1) BHS=id;; 2) BHS=en;; *) continue;; esac
         echo "$BHS" >"$CONF/bahasa";;
      4) : >"$HIST"; echo "${G}OK$N"; sleep 1;;
      5) rm -f "$CONF/max" "$CONF/batas" "$CONF/bahasa"; MAX=10; BATAS=30; BHS=id; echo "${G}OK$N"; sleep 1;;
      0|'') return;;
    esac
  done
}

[[ $* == go || ${*,,} == v2 ]] && set --
if (($#)); then cari "$*"; fi
while true; do
  logo; menu
  case $SEL in
    0) read -rp "${G}search : $N" q; [[ -n $q ]] && cari "$q";;
    1) logo; mapfile -t h < <(tail -n 9 "$HIST")
       if ((${#h[@]} == 0)); then tx 'Riwayat kosong.' 'History is empty.'; echo; pause; continue; fi
       for i in "${!h[@]}"; do echo "$((i+1)). ${h[i]}"; done
       read -rp "$(tx 'Nomor untuk cari lagi (Enter = kembali)' 'Number to search again (Enter = back)'): " n
       [[ $n =~ ^[1-9]$ ]] && ((n <= ${#h[@]})) && cari "${h[n-1]}";;
    2) setelan;;
    3) pkg install -y curl jq; pause;;
    4) clear; exit;;
  esac
done
