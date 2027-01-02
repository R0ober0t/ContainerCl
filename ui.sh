#!/bin/bash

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
    echo "Success"
    END_TIME=$(($SECONDS-$1))
    show_time "$END_TIME"
    show_bar
}