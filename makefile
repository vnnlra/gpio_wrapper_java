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
#   make            → compila tutto (libreria + classe Java)
#   make lib        → compila solo libgpiojni.so
#   make java       → compila solo Gpio.java
#   make install    → compila e installa la libreria nel sistema
#   make uninstall  → rimuove la libreria dal sistema
#   make clean      → rimuove i file generati
#   make run        → esegue GpioExample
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

# Percorso di installazione di sistema (ARM64 per Raspberry Pi)
LIB_INSTALL_DIR = /usr/lib/aarch64-linux-gnu

# Flag del compilatore C
CFLAGS  = -shared -fPIC -O2 -Wall $(JNI_INCLUDES) $(PROJ_INCLUDES)

# --- Target principali -------------------------------------------------------

.PHONY: all lib java install uninstall clean run

all: lib java

## Compila la libreria nativa JNI
lib: $(LIB_OUT)

$(LIB_OUT): $(C_SRC) include/gpio.h
	$(CC) $(CFLAGS) -o $@ $(C_SRC) $(LIBS)
	@echo ">>> Libreria nativa compilata: $(LIB_OUT)"

## Compila le classi Java
java: Gpio.class GpioExample.class

Gpio.class: Gpio.java
	$(JAVAC) Gpio.java
	@echo ">>> Classe Java compilata: Gpio.class"

GpioExample.class: GpioExample.java Gpio.class
	$(JAVAC) GpioExample.java
	@echo ">>> Classe Java compilata: GpioExample.class"

## Installa la libreria nativa nel path di sistema
## Dopo install, 'java NomeClasse' funziona senza -Djava.library.path
install: lib
	sudo cp $(LIB_OUT) $(LIB_INSTALL_DIR)/
	sudo ldconfig
	@echo ">>> $(LIB_OUT) installata in $(LIB_INSTALL_DIR)"
	@echo ">>> Ora puoi usare 'java NomeClasse' senza flag aggiuntivi"

## Rimuove la libreria dal path di sistema
uninstall:
	sudo rm -f $(LIB_INSTALL_DIR)/$(LIB_OUT)
	sudo ldconfig
	@echo ">>> $(LIB_OUT) rimossa da $(LIB_INSTALL_DIR)"

## Pulizia dei file compilati locali
clean:
	rm -f $(LIB_OUT) Gpio.class GpioExample.class
	@echo ">>> Pulizia completata"

## Esecuzione di esempio
run: all
	$(JAVA) GpioExample

# --- Note --------------------------------------------------------------------
# Se JAVA_HOME non viene rilevato automaticamente, impostalo manualmente:
#   make JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64
#
# Per verificare il percorso corretto sul tuo Raspberry Pi:
#   update-alternatives --list java
#
# Se usi un Raspberry Pi a 32 bit (armhf), cambia LIB_INSTALL_DIR con:
#   LIB_INSTALL_DIR = /usr/lib/arm-linux-gnueabihf
# =============================================================================