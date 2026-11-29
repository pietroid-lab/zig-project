/*
 * Contrato compartilhado entre cliente e módulo.
 * TODO: definir os comandos _IOWR e validar layout/ABI em C e Zig.
 */
#ifndef ZIGCALC_IOCTL_H
#define ZIGCALC_IOCTL_H

#include <linux/ioctl.h>
#include <linux/types.h>

struct zigcalc_request {
    __s32 a;
    __s32 b;
    __s32 resultado;
};

/* TODO: definir um comando _IOWR por operação (soma/sub/mult/div). */

#endif /* ZIGCALC_IOCTL_H */
