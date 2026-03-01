# =============================================================================
# Makefile - Compila libgpiojni.so e la classe Java Gpio
#
# Struttura attesa del progetto:
#   .
#   ├── include/
#   │   └── gpio.h
#   ├── src/
#   │   ├── gpio.c
#   │   └── gpio_jni.c
#   ├── Gpio.java
#   └── Makefile
#
# Utilizzo:
#   make          → compila tutto (libreria + classe Java)
#   make lib      → compila solo libgpiojni.so
#   make java     → compila solo Gpio.java
#   make clean    → rimuove i file generati
#   make run      → esegue GpioExample (se presente)
# =============================================================================

# --- Configurazione ----------------------------------------------------------

# Rilevamento automatico di JAVA_HOME (funziona su Raspberry Pi OS con OpenJDK)
JAVA_HOME ?= $(shell java -XshowSettings:all -version 2>&1 \
               | grep 'java.home' | awk '{print $$3}')

# Compilatori
CC      = gcc
JAVAC   = javac
JAVA    = java

# Sorgenti C
C_SRC   = src/gpio.c src/gpio_jni.c

# Header JNI
JNI_INCLUDES = -I$(JAVA_HOME)/include -I$(JAVA_HOME)/include/linux

# Include del progetto
PROJ_INCLUDES = -Iinclude

# Librerie collegate
LIBS = -lgpiod -lpthread

# Output
LIB_OUT = libgpiojni.so

# Flag del compilatore C
CFLAGS  = -shared -fPIC -O2 -Wall $(JNI_INCLUDES) $(PROJ_INCLUDES)

# --- Target principali -------------------------------------------------------

.PHONY: all lib java clean run

all: lib java

## Compila la libreria nativa JNI
lib: $(LIB_OUT)

$(LIB_OUT): $(C_SRC) include/gpio.h
	$(CC) $(CFLAGS) -o $@ $(C_SRC) $(LIBS)
	@echo ">>> Libreria nativa compilata: $(LIB_OUT)"

## Compila la classe Java
java: Gpio.class

Gpio.class: Gpio.java
	$(JAVAC) Gpio.java
	@echo ">>> Classe Java compilata: Gpio.class"

## Pulizia
clean:
	rm -f $(LIB_OUT) *.class
	@echo ">>> Pulizia completata"

## Esecuzione di esempio (richiede GpioExample.java compilato)
run: all
	$(JAVA) -Djava.library.path=. GpioExample

# --- Note --------------------------------------------------------------------
# Se JAVA_HOME non viene rilevato automaticamente, impostalo manualmente:
#   make JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64
#
# Per verificare il percorso corretto sul tuo Raspberry Pi:
#   update-alternatives --list java
# =============================================================================