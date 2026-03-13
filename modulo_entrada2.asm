# ---------------------------------------------------------------------
# Módulo de entrada y conversión de números en MARS
# Versión con función de captura que elimina el newline
# ---------------------------------------------------------------------

.data
prompt:     .asciiz "Ingrese un número (con signo opcional y prefijo de base): "
result_msg: .asciiz "El valor en decimal es: "
error_msg:  .asciiz "Error: carácter no válido en la entrada.\n"
buffer:     .space 100

.text
.globl main

main:
    # Mostrar prompt
    li $v0, 4
    la $a0, prompt
    syscall

    # --- Llamar a la función de captura ---
    la $a0, buffer
    li $a1, 100
    jal leer_linea

    # Llamar a la función de conversión
    la $a0, buffer
    jal string_to_int

    # Verificar error (v1=1 indica error)
    bnez $v1, error

    # Guardar el resultado en $s0
    move $s0, $v0

    # Mostrar mensaje de resultado
    li $v0, 4
    la $a0, result_msg
    syscall

    # Imprimir el entero
    li $v0, 1
    move $a0, $s0
    syscall

    # Terminar
    li $v0, 10
    syscall

error:
    li $v0, 4
    la $a0, error_msg
    syscall
    li $v0, 10
    syscall

# ---------------------------------------------------------------------
# leer_linea
# Captura una línea desde teclado y elimina el '\n' final.
# Entrada: $a0 = dirección del buffer, $a1 = tamaño máximo
# Salida:  N/A (modifica el buffer)
# Registros: usa solo $t0, $t1 (temporales), no modifica $s
# ---------------------------------------------------------------------
leer_linea:
    # Realizar syscall 8 para leer cadena
    li $v0, 8
    syscall

    # Buscar el carácter '\n' (ASCII 10) en el buffer
    move $t0, $a0          # puntero al inicio del buffer
buscar_nl:
    lb $t1, 0($t0)         # leer carácter actual
    beqz $t1, fin_leer     # si es null, terminar (caso raro)
    beq $t1, 10, reemplazar # si es newline, reemplazar
    addi $t0, $t0, 1       # avanzar puntero
    j buscar_nl

reemplazar:
    sb $zero, 0($t0)       # poner null en lugar de newline

fin_leer:
    jr $ra

# ---------------------------------------------------------------------
# string_to_int (sin cambios, pero se verifica que preserva $s)
# ---------------------------------------------------------------------
string_to_int:
    addi $sp, $sp, -12
    sw $s0, 8($sp)
    sw $s1, 4($sp)
    sw $s2, 0($sp)

    move $s0, $a0
    li $s1, 1
    li $s2, 10

    # Validación de signo
    lb $t0, 0($s0)
    beq $t0, '+', signo_positivo
    beq $t0, '-', signo_negativo
    j sin_signo

signo_positivo:
    li $s1, 1
    addi $s0, $s0, 1
    j deteccion_base

signo_negativo:
    li $s1, -1
    addi $s0, $s0, 1
    j deteccion_base

sin_signo:

deteccion_base:
    lb $t0, 0($s0)
    bne $t0, '0', no_prefijo

    lb $t1, 1($s0)
    beq $t1, 'x', prefijo_hex
    beq $t1, 'X', prefijo_hex
    beq $t1, 'b', prefijo_bin
    beq $t1, 'B', prefijo_bin
    j prefijo_octal

prefijo_hex:
    li $s2, 16
    addi $s0, $s0, 2
    j fin_deteccion

prefijo_bin:
    li $s2, 2
    addi $s0, $s0, 2
    j fin_deteccion

prefijo_octal:
    li $s2, 8
    addi $s0, $s0, 1
    j fin_deteccion

no_prefijo:
    j fin_deteccion

fin_deteccion:
    li $v0, 0
    li $t8, 0

convert_loop:
    lb $t0, 0($s0)
    beqz $t0, fin_convert
    beq $t0, 10, fin_convert   # por si acaso queda newline

    # Dígito 0-9?
    li $t1, '0'
    li $t2, '9'
    blt $t0, $t1, probar_letra
    bgt $t0, $t2, probar_letra
    sub $t3, $t0, '0'
    j validar_digito

probar_letra:
    # Mayúsculas A-F
    li $t1, 'A'
    li $t2, 'F'
    blt $t0, $t1, probar_minus
    bgt $t0, $t2, probar_minus
    sub $t3, $t0, 'A'
    addi $t3, $t3, 10
    j validar_digito

probar_minus:
    li $t1, 'a'
    li $t2, 'f'
    blt $t0, $t1, no_digito
    bgt $t0, $t2, no_digito
    sub $t3, $t0, 'a'
    addi $t3, $t3, 10
    j validar_digito

no_digito:
    li $t8, 1
    j fin_convert

validar_digito:
    bge $t3, $s2, no_digito
    mul $v0, $v0, $s2
    add $v0, $v0, $t3
    addi $s0, $s0, 1
    j convert_loop

fin_convert:
    bnez $t8, error_conv
    mul $v0, $v0, $s1
    li $v1, 0
    lw $s0, 8($sp)
    lw $s1, 4($sp)
    lw $s2, 0($sp)
    addi $sp, $sp, 12
    jr $ra

error_conv:
    li $v1, 1
    lw $s0, 8($sp)
    lw $s1, 4($sp)
    lw $s2, 0($sp)
    addi $sp, $sp, 12
    jr $ra
#1233445