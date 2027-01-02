#!/bin/bash
#PART 1
START_TIME=$SECONDS

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'
header() {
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

show_time() {
    echo -e "Done: $1"
}

show_bar() {
    echo "==============================================================================="
}

failure() {
    show_bar
    echo "Failure"
    END_TIME=$(($SECONDS-$1))
    show_time "$END_TIME"
    show_bar
}

good_ending() {
    show_bar
    echo "Succes"
    END_TIME=$(($SECONDS-$1))
    show_time "$END_TIME"
    show_bar
}

show_bar
header
show_bar

#salvarea argumentelor in variabile si verificare preliminara

if [ $# -ne 2 ]; then
    error "Insufficient number of arguments"
    failure "$START_TIME"
    exit 2
fi

repo=$1
ref=$2
echo "Repository: $repo"
echo "Reference: $ref"

#verificarea referintei commitului in repo-ul dat

commit=$(git -C "$repo" rev-parse --verify --quiet "$ref^{commit}") || {
    error "Invalid reference $ref"
    failure "$START_TIME"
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
    failure "$START_TIME"
    exit 2
}

success "Repository extractred"

#PART 2

docker build -q -t "$image" "$tmp" >/dev/null 2>&1 || {
    error "Image build failed" >&2;
    failure "$START_TIME"
    exit 1
}

success "Docker Image built"

docker run -d --name "$container" -v "$tmp":/src:ro "$image" sh -c "cp -a /src/. /work && sleep 676767" >/dev/null || {
    error "Docker container failed to run"
    failure "$START_TIME"
    exit 2
}

success "Docker Container ran successfully"

docker exec -w /work "$container" make > build.log 2>&1

check=$?

if [ "$check" -ne 0 ];then
    error "Build failed"
    failure "$START_TIME"
    exit 1
fi

success "Build was successful"

docker exec -w /work "$container" make test > test.log 2>&1

check=$?

if [ "$check" -ne 0 ]; then
    error "Tests failed"
    failure "$START_TIME"
    exit 1
fi

success "Tests passed"

good_ending "$START_TIME"

exit 0