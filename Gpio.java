/**
 * Gpio - Wrapper Java per la libreria C gpio (libgpiod v2).
 *
 * Espone tramite JNI le stesse funzioni disponibili in gpio.h:
 *   - Output digitale  : initOut, write, close
 *   - Input digitale   : initIn, read
 *   - PWM software     : initPwm, writePwm, stopPwm
 *   - Chiusura globale : closeAll
 *
 * Prima di usare questa classe è necessario compilare la libreria nativa
 * (libgpiojni.so) e assicurarsi che sia nel java.library.path.
 * Vedi il Makefile allegato.
 *
 * Uso tipico:
 * <pre>
 *   Gpio.initOut(17, 0);       // pin 17 come output, inizialmente LOW
 *   Gpio.write(17, 1);         // porta HIGH
 *
 *   Gpio.initIn(27);           // pin 27 come input
 *   int val = Gpio.read(27);   // leggi il valore
 *
 *   Gpio.initPwm(18, 0, 100);  // pin 18 PWM, duty 0/100
 *   Gpio.writePwm(18, 75);     // luminosità al 75%
 *   Gpio.stopPwm(18);
 *
 *   Gpio.closeAll();           // rilascia tutte le risorse
 * </pre>
 */
public final class Gpio {

    // -------------------------------------------------------------------------
    // Caricamento della libreria nativa
    // -------------------------------------------------------------------------

    static {
        // La libreria nativa deve essere compilata come libgpiojni.so
        // e raggiungibile tramite -Djava.library.path=<percorso>
        System.loadLibrary("gpiojni");
    }

    // Classe di sola utilità: costruttore privato
    private Gpio() {}

    // -------------------------------------------------------------------------
    // GPIO Output digitale
    // -------------------------------------------------------------------------

    /**
     * Configura un pin GPIO come output.
     *
     * @param line          numero del pin GPIO (BCM)
     * @param initialValue  valore iniziale: 0 = LOW, 1 = HIGH
     * @return 0 in caso di successo, -1 in caso di errore
     */
    public static native int initOut(int line, int initialValue);

    /**
     * Scrive un valore digitale su un pin configurato come output.
     *
     * @param line  numero del pin GPIO (BCM)
     * @param value 0 = LOW, 1 = HIGH
     * @return 0 in caso di successo, -1 in caso di errore
     */
    public static native int write(int line, int value);

    // -------------------------------------------------------------------------
    // GPIO Input digitale
    // -------------------------------------------------------------------------

    /**
     * Configura un pin GPIO come input.
     *
     * @param line numero del pin GPIO (BCM)
     * @return 0 in caso di successo, -1 in caso di errore
     */
    public static native int initIn(int line);

    /**
     * Legge il valore digitale di un pin configurato come input.
     *
     * @param line numero del pin GPIO (BCM)
     * @return 0 (LOW) o 1 (HIGH), oppure -1 in caso di errore
     */
    public static native int read(int line);

    // -------------------------------------------------------------------------
    // PWM software per controllo luminosità LED
    // -------------------------------------------------------------------------

    /**
     * Inizializza un pin GPIO con PWM software.
     *
     * Il duty cycle è espresso come {@code value / range}.
     * Frequenza ~100 Hz, adatta per LED (non per servo).
     *
     * @param line          numero del pin GPIO (BCM)
     * @param initialValue  valore iniziale di duty (0..range)
     * @param range         valore massimo del duty cycle (tipicamente 100)
     * @return 0 in caso di successo, -1 in caso di errore
     */
    public static native int initPwm(int line, int initialValue, int range);

    /**
     * Aggiorna il duty cycle di un pin PWM già inizializzato.
     *
     * @param line  numero del pin GPIO (BCM)
     * @param value nuovo valore di duty (0..range)
     * @return 0 in caso di successo, -1 in caso di errore
     */
    public static native int writePwm(int line, int value);

    /**
     * Ferma il PWM su un pin e lo riporta a LOW.
     *
     * @param line numero del pin GPIO (BCM)
     * @return 0 in caso di successo, -1 in caso di errore
     */
    public static native int stopPwm(int line);

    // -------------------------------------------------------------------------
    // Chiusura globale
    // -------------------------------------------------------------------------

    /**
     * Ferma tutti i PWM attivi e rilascia tutte le risorse GPIO.
     * Deve essere chiamato alla fine del programma.
     */
    public static native void closeAll();

    // -------------------------------------------------------------------------
    // Costanti di comodo
    // -------------------------------------------------------------------------

    /** Valore logico LOW (0). */
    public static final int LOW  = 0;

    /** Valore logico HIGH (1). */
    public static final int HIGH = 1;

    /** Range PWM di default (100 step = percentuale diretta). */
    public static final int PWM_RANGE_DEFAULT = 100;
}