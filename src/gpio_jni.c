/*
 * gpio_jni.c - Bridge JNI tra la classe Java Gpio e la libreria C gpio (libgpiod v2).
 *
 * Compilazione (vedi Makefile):
 *   gcc -shared -fPIC -o libgpiojni.so gpio_jni.c gpio.c \
 *       -I${JAVA_HOME}/include -I${JAVA_HOME}/include/linux \
 *       -I./include -lgpiod -lpthread
 *
 * I nomi delle funzioni seguono la convenzione JNI:
 *   Java_<NomeClasse>_<nomeMetodo>
 */

#include <jni.h>
#include "gpio.h"  // la tua libreria

/* --------------------------------------------------------------------------
 * Output digitale
 * -------------------------------------------------------------------------- */

JNIEXPORT jint JNICALL
Java_Gpio_initOut(JNIEnv *env, jclass cls, jint line, jint initialValue) {
    return (jint)gpio_init_out((unsigned int)line, (int)initialValue);
}

JNIEXPORT jint JNICALL
Java_Gpio_write(JNIEnv *env, jclass cls, jint line, jint value) {
    return (jint)gpio_write((unsigned int)line, (int)value);
}

/* --------------------------------------------------------------------------
 * Input digitale
 * -------------------------------------------------------------------------- */

JNIEXPORT jint JNICALL
Java_Gpio_initIn(JNIEnv *env, jclass cls, jint line) {
    return (jint)gpio_init_in((unsigned int)line);
}

JNIEXPORT jint JNICALL
Java_Gpio_read(JNIEnv *env, jclass cls, jint line) {
    return (jint)gpio_read((unsigned int)line);
}

/* --------------------------------------------------------------------------
 * PWM software
 * -------------------------------------------------------------------------- */

JNIEXPORT jint JNICALL
Java_Gpio_initPwm(JNIEnv *env, jclass cls, jint line, jint initialValue, jint range) {
    return (jint)gpio_init_pwm((unsigned int)line, (int)initialValue, (int)range);
}

JNIEXPORT jint JNICALL
Java_Gpio_writePwm(JNIEnv *env, jclass cls, jint line, jint value) {
    return (jint)gpio_write_pwm((unsigned int)line, (int)value);
}

JNIEXPORT jint JNICALL
Java_Gpio_stopPwm(JNIEnv *env, jclass cls, jint line) {
    return (jint)gpio_stop_pwm((unsigned int)line);
}

/* --------------------------------------------------------------------------
 * Chiusura globale
 * -------------------------------------------------------------------------- */

JNIEXPORT void JNICALL
Java_Gpio_closeAll(JNIEnv *env, jclass cls) {
    gpio_close();
}