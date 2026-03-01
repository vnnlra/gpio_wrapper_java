#!/bin/bash
# =============================================================================
# compile.sh - Compila (ed esegue) un esempio Java che usa la classe Gpio.
#
# Uso:
#   ./compile.sh NomeClasse          # compila NomeClasse.java
#   ./compile.sh NomeClasse run      # compila ed esegue
#
# Esempio:
#   ./compile.sh GpioExample
#   ./compile.sh GpioExample run
# =============================================================================

# --- Colori per output leggibile ---------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# --- Controlla che sia stato passato almeno il nome della classe -------------
if [ -z "$1" ]; then
    echo -e "${YELLOW}Uso:${NC}"
    echo "  ./compile.sh NomeClasse"
    echo "  ./compile.sh NomeClasse run"
    echo ""
    echo -e "${YELLOW}Esempio:${NC}"
    echo "  ./compile.sh GpioExample"
    echo "  ./compile.sh GpioExample run"
    exit 1
fi

CLASS="$1"
ACTION="$2"
SOURCE="${CLASS}.java"

# --- Controlla che il sorgente esista ----------------------------------------
if [ ! -f "$SOURCE" ]; then
    echo -e "${RED}Errore:${NC} file '$SOURCE' non trovato."
    echo "Assicurati di trovarti nella cartella del progetto e che il file esista."
    exit 1
fi

# --- Controlla che Gpio.class esista (dipendenza) ----------------------------
if [ ! -f "Gpio.class" ]; then
    echo -e "${YELLOW}Gpio.class non trovata. Compilo prima Gpio.java...${NC}"
    if [ ! -f "Gpio.java" ]; then
        echo -e "${RED}Errore:${NC} Gpio.java non trovata. Controlla la struttura del progetto."
        exit 1
    fi
    javac Gpio.java
    if [ $? -ne 0 ]; then
        echo -e "${RED}Errore durante la compilazione di Gpio.java${NC}"
        exit 1
    fi
    echo -e "${GREEN}Gpio.java compilata con successo.${NC}"
fi

# --- Controlla che la libreria nativa esista ---------------------------------
if [ ! -f "libgpiojni.so" ]; then
    echo -e "${YELLOW}libgpiojni.so non trovata. Eseguo 'make lib'...${NC}"
    make lib
    if [ $? -ne 0 ]; then
        echo -e "${RED}Errore durante la compilazione della libreria nativa.${NC}"
        exit 1
    fi
fi

# --- Compilazione ------------------------------------------------------------
echo -e "${YELLOW}Compilazione di ${SOURCE}...${NC}"
javac "$SOURCE"

if [ $? -ne 0 ]; then
    echo -e "${RED}Errore durante la compilazione di ${SOURCE}.${NC}"
    exit 1
fi

echo -e "${GREEN}${CLASS} compilata con successo.${NC}"

# --- Esecuzione (opzionale) --------------------------------------------------
if [ "$ACTION" = "run" ]; then
    echo -e "${YELLOW}Avvio di ${CLASS}...${NC}"
    echo "--------------------------------------"
    java -Djava.library.path=. "$CLASS"
fi