#!/bin/bash
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'
header() {
    clear

    cat <<'EQF'
mmmmm                         mm                               mmmm   mmmm  
##"""##                       ##                             ##""""#  ""##    
##    ##   m####m    m#####m  ## m##"    m####m    ##m####  ##"         ##     
##    ##  ##"  "##  ##"    "  ##m##     ##mmmm##   ##"      ##          ##    
##    ##  ##    ##  ##        ##"##m    ##""""""   ##       ##m         ##     
##mmm##   "##mm##"  "##mmmm#  ##  "#m   "##mmmm#   ##        ##mmmm#    ##mmm  
"""""       """"      """""   ""   """    """""    ""          """"      """"                                                                                                                                                         
EQF
}

success() {
    echo -e "${GREEN}✔${NC} $1"
}

error() {
    echo -e "${RED}✘${NC} $1"
}

header
echo "==============================================================================="

#salvarea argumentelor in variabile si verificare preliminara

if [ $# -ne 2 ]; then
    error "Insufficient number of arguments"
    exit 2
fi

repo=$1
ref=$2
echo "Repository: $repo"
echo "Reference: $ref"

#verificarea referintei commitului in repo-ul dat

commit=$(git -C "$repo" rev-parse --verify --quiet "$ref^{commit}") || {
    error "Invalid reference $ref"
    exit 2
}
success "Commit verified"

#creerea directorului pentru fisiere temporare impreuna,fisierul docker si a containterului

tmp=$(mktemp -d)
image="containerci-${commit:0:12}"
container="containerci-run-${commit:0:12}"

#functia apelata la iesirea din script ce elimina fisierele create

cleanup() {
    docker rm -f "$container" >/dev/null 2>&1
    docker rmi -f "$image" >/dev/null 2>&1
    rm -rf "$tmp"
}

trap cleanup EXIT
trap 'exit 130' INT TERM

#extragerea repositoriului in directorul temporar

git -C "$repo" archive "$commit" | tar -x -C "$tmp" || {
    error "Repository extraction failed" 
    exit 2
}

success "Repository extractred"

#
